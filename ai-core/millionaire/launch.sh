#!/bin/bash
# launch.sh — Project Millionaire foreground runner
# Orchestrates: scout-loop → conductor
# For the autonomous background variant, see smart-launch.sh (TODO)

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

CYCLE_ID="$(date -u +%Y%m%dT%H%M%SZ)"
export CYCLE_ID

mkdir -p "$STATE_DIR" "$(dirname "$LOG_FILE")"

echo "==> Project Millionaire — cycle $CYCLE_ID"
echo "==> [1] scout-loop"
bash "$SCRIPT_DIR/scout-loop.sh"

# Don't re-run scout-loop inside conductor — launch.sh already did step [1].
export SKIP_SCOUT=1

echo "==> [2-7] conductor"
if [ -x "$SCRIPT_DIR/agents/smart-conductor.sh" ]; then
  bash "$SCRIPT_DIR/agents/smart-conductor.sh"
elif [ -x "$SCRIPT_DIR/agents/conductor.sh" ]; then
  bash "$SCRIPT_DIR/agents/conductor.sh"
else
  echo "ERR: no conductor script found" >&2
  exit 1
fi

echo "==> cycle $CYCLE_ID done"
echo "    log:       $LOG_FILE"
echo "    decisions: $DECISIONS_FILE"
