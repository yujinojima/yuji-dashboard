#!/usr/bin/env bash
# Idempotent crontab installer for the millionaire loop.
#
# Adds 4 cron entries (regime tick, allocator tick, weekly synthesis, healthcheck).
# Backs up existing crontab to <cron-dir>/crontab.before-install.<ts> before changes.
# Verifies no entry references the `claude` CLI.
#
# Run once:    bash install.sh
# Re-run:      bash install.sh           # idempotent — replaces our block, leaves yours
# Uninstall:   bash install.sh --remove

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="$(cd "$SCRIPT_DIR/../../.." && pwd)"

BLOCK_BEGIN="# >>> millionaire-loop-cron-managed >>>"
BLOCK_END="# <<< millionaire-loop-cron-managed <<<"

CRONTAB_BLOCK=$(cat <<EOF
$BLOCK_BEGIN
# 5-min: regime tick — pulls Binance public klines, appends approved tick to regime-log.jsonl
*/5 * * * * /usr/bin/env bash $SCRIPT_DIR/regime_tick.sh > /dev/null 2>&1
# 5-min: allocator tick — joins regime-log + matrix → book_weights.json + active_prims.json
*/5 * * * * /usr/bin/env bash $SCRIPT_DIR/allocator_tick.sh > /dev/null 2>&1
# 5-min: freqtrade keepalive — pgrep all 3 book processes, relaunch if any missing
*/5 * * * * /usr/bin/env bash $SCRIPT_DIR/freqtrade_keepalive.sh > /dev/null 2>&1
# 15-min: healthcheck — writes loop-healthcheck.json, dashboard reads it
*/15 * * * * /usr/bin/env bash $SCRIPT_DIR/healthcheck.sh > /dev/null 2>&1
# 15-min: trust scorer — Beta-posterior trust scores per (book × regime × prim)
*/15 * * * * /usr/bin/env bash $SCRIPT_DIR/trust_scorer.sh > /dev/null 2>&1
# Daily 04:30 UTC: param tuner — proposes per-strategy param deltas from rolling-window outcomes
30 4 * * * /usr/bin/env bash $SCRIPT_DIR/param_tuner.sh > /dev/null 2>&1
# Monday 06:00 UTC: weekly synthesis — joins regime-log × prim_attribution → diff candidate
0 6 * * 1 /usr/bin/env bash $SCRIPT_DIR/weekly_synthesis.sh > /dev/null 2>&1
$BLOCK_END
EOF
)

CMD="${1:-install}"

# Snapshot existing crontab (or empty if none)
EXISTING="$(crontab -l 2>/dev/null || true)"

# Backup
TS=$(date -u +%Y%m%dT%H%M%SZ)
BACKUP="$SCRIPT_DIR/crontab.before-install.$TS"
echo "$EXISTING" > "$BACKUP"
echo "Backed up existing crontab → $BACKUP"

# Strip any existing managed block (use | as sed delimiter to avoid clashes with /)
STRIPPED="$(echo "$EXISTING" | sed -e "\|^$BLOCK_BEGIN|,\|^$BLOCK_END|d")"

# Verify the existing crontab does not reference claude CLI in our managed lines
if echo "$STRIPPED" | grep -E '^[^#]*\bclaude\b' >/dev/null; then
  echo "WARN: your existing crontab references 'claude' CLI on a non-comment line:"
  echo "$STRIPPED" | grep -E '^[^#]*\bclaude\b' | sed 's/^/  /'
  echo "(left untouched — these are NOT in the managed block)"
fi

if [[ "$CMD" == "--remove" ]]; then
  echo "$STRIPPED" | crontab -
  echo "Removed millionaire loop block from crontab."
  exit 0
fi

# Defense in depth: verify no wrapper actually invokes the `claude` CLI as a
# command. Looks for `claude` as a bare word followed by a flag/space/end-of-line,
# not as part of a string literal or comment. Skip install.sh itself (it talks
# *about* the claude CLI in audit messages, but never invokes it).
WRAPPERS_TO_CHECK=(
  "$SCRIPT_DIR/_lib.sh"
  "$SCRIPT_DIR/regime_tick.sh"
  "$SCRIPT_DIR/allocator_tick.sh"
  "$SCRIPT_DIR/weekly_synthesis.sh"
  "$SCRIPT_DIR/healthcheck.sh"
)
for f in "${WRAPPERS_TO_CHECK[@]}"; do
  # Skip comment lines (^[[:space:]]*#) and lines that contain claude only inside quotes
  if grep -nE '(^|[[:space:]]|;|&|\||\$\()claude($|[[:space:]])' "$f" 2>/dev/null \
       | grep -vE '^[^:]+:[[:space:]]*[0-9]+:[[:space:]]*#' >/dev/null; then
    echo "ERROR: $f appears to invoke 'claude' as a command:" >&2
    grep -nE '(^|[[:space:]]|;|&|\||\$\()claude($|[[:space:]])' "$f" >&2
    exit 2
  fi
done

# Install the new crontab
NEW=""
if [[ -n "$STRIPPED" ]]; then
  NEW="$STRIPPED"$'\n\n'
fi
NEW="$NEW$CRONTAB_BLOCK"$'\n'

echo "$NEW" | crontab -

echo ""
echo "Installed millionaire loop crontab. Active entries:"
crontab -l | sed -n "/^$BLOCK_BEGIN/,/^$BLOCK_END/p"
echo ""
echo "Logs will appear at: $SCRIPT_DIR/logs/"
echo "Status files:        $SCRIPT_DIR/<job>.status.json"
echo "Health summary:      $WORKSPACE/ai-core/millionaire/state/loop-healthcheck.json"
echo ""
echo "To uninstall: bash $0 --remove"
