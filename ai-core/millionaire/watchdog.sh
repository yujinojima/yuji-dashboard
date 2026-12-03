#!/bin/bash
# Millionaire Watchdog — cron-friendly liveness + relaunch
# Launches scout-loop + conductor cycle if no cycle has run in the last 2h,
# and defers if the user has an interactive claude session open.
#
# Crontab: */15 * * * * /bin/bash "/home/yuji/Desktop/Yuji Project/ai-core/millionaire/watchdog.sh"

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG="$SCRIPT_DIR/cron.log"
LOG_FILE="$SCRIPT_DIR/state/log.jsonl"
STALE_SECONDS="${STALE_SECONDS:-7200}"   # 2h default

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] MILLIONAIRE-WATCHDOG: $*" >> "$LOG"; }

# Interactive-claude skip removed 2026-04-23 per user standing order:
# "Part 1 + Part 2 trading bot teams run every session always" — watchdog
# no longer defers to interactive claude sessions.

# Skip if a millionaire launch is already mid-cycle (scout-loop or conductor).
if pgrep -f "ai-core/millionaire/(launch|scout-loop|agents/conductor|agents/smart-conductor)" >/dev/null 2>&1; then
  log "SKIP: millionaire already mid-cycle"
  exit 0
fi

# Check last log activity — if recent enough, no need to relaunch yet.
if [ -f "$LOG_FILE" ]; then
  last_ts="$(tail -1 "$LOG_FILE" | jq -r '.ts' 2>/dev/null || echo "")"
  if [ -n "$last_ts" ]; then
    last_epoch="$(date -d "$last_ts" +%s 2>/dev/null || echo 0)"
    now_epoch="$(date +%s)"
    age=$((now_epoch - last_epoch))
    if [ "$last_epoch" -gt 0 ] && [ "$age" -lt "$STALE_SECONDS" ]; then
      log "OK: last cycle ${age}s ago (stale threshold ${STALE_SECONDS}s)"
      exit 0
    fi
    log "STALE: last cycle ${age}s ago, relaunching"
  fi
fi

log "LAUNCH: starting millionaire cycle"
cd "$SCRIPT_DIR"
/bin/bash -l ./launch.sh >> "$LOG" 2>&1
rc=$?
if [ "$rc" -eq 0 ]; then
  log "LAUNCH: cycle complete"
else
  log "LAUNCH: failed with exit code $rc"
fi
