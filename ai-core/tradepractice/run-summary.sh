#!/bin/bash
# run-summary.sh — emit a tradepractice run summary between two UTC timestamps.
#
# Usage:  run-summary.sh <since ISO-8601> <until ISO-8601>
#
# Reports:
#   - cycles completed
#   - mode distribution (from cycle_modes.log)
#   - prims updated / created (Obsidian Prims/)
#   - prims falsified (Experiments/)
#   - stop conditions triggered (log.jsonl + Daily/)
set -euo pipefail

SINCE="${1:?usage: run-summary.sh <since> <until>}"
UNTIL="${2:?usage: run-summary.sh <since> <until>}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"
VAULT="/home/yuji/Documents/Obsidian Vault/Trading Library"
CYCLE_LOG="/home/yuji/Desktop/Yuji Project/ai-core/state/cycle_modes.log"
ACTIVITY_LOG="$SCRIPT_DIR/state/log.jsonl"

# Convert ISO to epoch for comparison.
since_epoch="$(date -d "$SINCE" +%s 2>/dev/null || echo 0)"
until_epoch="$(date -d "$UNTIL" +%s 2>/dev/null || date +%s)"

printf '\n=== TRADEPRACTICE RUN SUMMARY ===\n'
printf 'Window: %s  ..  %s (%.0f min)\n' \
  "$SINCE" "$UNTIL" "$(awk "BEGIN{print ($until_epoch - $since_epoch)/60}")"

# ── Cycles completed (analyst + implementer task_completed pairs) ──
if [ -f "$ACTIVITY_LOG" ]; then
  analyst_done=$(awk -v s="$since_epoch" -v u="$until_epoch" '
    /"agent":"analyst"/ && /"action":"task_completed"/ {
      match($0, /"ts":"[^"]+"/)
      ts = substr($0, RSTART+6, RLENGTH-7)
      cmd = "date -d \"" ts "\" +%s 2>/dev/null"
      cmd | getline epoch; close(cmd)
      if (epoch >= s && epoch <= u) n++
    } END { print n+0 }' "$ACTIVITY_LOG")
  implementer_done=$(awk -v s="$since_epoch" -v u="$until_epoch" '
    /"agent":"implementer"/ && /"action":"task_completed"/ {
      match($0, /"ts":"[^"]+"/)
      ts = substr($0, RSTART+6, RLENGTH-7)
      cmd = "date -d \"" ts "\" +%s 2>/dev/null"
      cmd | getline epoch; close(cmd)
      if (epoch >= s && epoch <= u) n++
    } END { print n+0 }' "$ACTIVITY_LOG")
  printf 'Cycles:        analyst=%s  implementer=%s\n' "$analyst_done" "$implementer_done"
else
  printf 'Cycles:        (no log.jsonl)\n'
fi

# ── Mode distribution from cycle_modes.log ──
printf '\nMode distribution (cycle_modes.log entries in window):\n'
if [ -f "$CYCLE_LOG" ]; then
  awk -v s="$since_epoch" -v u="$until_epoch" -F' \\| ' '
    {
      ts = $1
      cmd = "date -d \"" ts "\" +%s 2>/dev/null"
      cmd | getline epoch; close(cmd)
      if (epoch >= s && epoch <= u) modes[$3]++
    }
    END {
      if (length(modes) == 0) { print "  (no cycle modes logged in window — possible charter-compliance failure)" }
      for (m in modes) printf "  %-14s %d\n", m, modes[m]
    }' "$CYCLE_LOG"
else
  printf '  (cycle_modes.log missing)\n'
fi

# ── Prim file changes in the window ──
printf '\nPrim file activity (Trading Library/Prims/):\n'
if [ -d "$VAULT/Prims" ]; then
  find "$VAULT/Prims" -type f -name '*.md' -newermt "$SINCE" ! -newermt "$UNTIL" 2>/dev/null \
    | sort \
    | awk -v vault="$VAULT/Prims/" '{ sub(vault, ""); print "  - " $0 }'
  count=$(find "$VAULT/Prims" -type f -name '*.md' -newermt "$SINCE" ! -newermt "$UNTIL" 2>/dev/null | wc -l)
  printf '  total touched: %d\n' "$count"
else
  printf '  (no Prims/ folder)\n'
fi

# ── Experiments folder activity (includes falsified markers) ──
printf '\nExperiments activity:\n'
if [ -d "$VAULT/Experiments" ]; then
  touched=$(find "$VAULT/Experiments" -type f -name '*.md' -newermt "$SINCE" ! -newermt "$UNTIL" 2>/dev/null | wc -l)
  printf '  files touched: %d\n' "$touched"
  falsify_hits=0
  while IFS= read -r f; do
    # `grep -c` outputs the count THEN exits 1 if zero — under `set -e` that
    # kills the script. `|| echo 0` would append a second "0" to stdout.
    # Cleanest: capture, then bash-ify the failure.
    c=$(grep -c -iE "^## .*falsify|status.*(falsified|failed)|what failed" "$f" 2>/dev/null) || c=0
    falsify_hits=$((falsify_hits + c))
  done < <(find "$VAULT/Experiments" -type f -name '*.md' -newermt "$SINCE" ! -newermt "$UNTIL" 2>/dev/null)
  printf '  falsification markers: %d\n' "$falsify_hits"
else
  printf '  (no Experiments/ folder)\n'
fi

# ── Daily log (stop conditions) ──
today=$(date -d "$SINCE" +%Y-%m-%d 2>/dev/null || date +%Y-%m-%d)
DAILY="$VAULT/Daily/$today.md"
printf '\nStop conditions in Daily/%s.md:\n' "$today"
if [ -f "$DAILY" ]; then
  grep -iE "^## stop|stop condition|stop reason" "$DAILY" 2>/dev/null | sed 's/^/  /' || printf '  (none)\n'
else
  printf '  (no Daily entry)\n'
fi

# ── Stop events in activity log ──
if [ -f "$ACTIVITY_LOG" ]; then
  stops=$(awk -v s="$since_epoch" -v u="$until_epoch" '
    /"action":"(skip|timeout)"/ {
      match($0, /"ts":"[^"]+"/)
      ts = substr($0, RSTART+6, RLENGTH-7)
      cmd = "date -d \"" ts "\" +%s 2>/dev/null"
      cmd | getline epoch; close(cmd)
      if (epoch >= s && epoch <= u) n++
    } END { print n+0 }' "$ACTIVITY_LOG")
  printf '  timeouts/skips from conductor: %s\n' "$stops"
fi

printf '\n=== END SUMMARY ===\n\n'
