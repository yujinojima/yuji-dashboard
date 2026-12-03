#!/bin/bash
# Step [7] — deploy.sh
# In:  state/inbox/conductor/approved/validated-*.json
# Out: state/millionaire-decisions.jsonl (append-only)
# Human-in-the-loop — never auto-activates live capital.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config.sh"
source "$SCRIPT_DIR/../../lib/step-lib.sh"

STEP_EXPECTED_S=30
SCOPE="deploy"

step_log "$SCOPE" "info" "begin"
mkdir -p "$(dirname "$DECISIONS_FILE")"
touch "$DECISIONS_FILE"

emitted=0
shopt -s nullglob
for approved in "$CONDUCTOR_APPROVED"/validated-*.json; do
  [ -f "$approved" ] || continue
  local_id="$(basename "$approved" .json)"

  step_log "$SCOPE" "info" "emitting decision for $local_id"
  verdict_json="$(cat "$approved")"

  # Guard: never publish stubbed verdicts. The v0.1 validator explicitly emits
  # "failure_mode": "v0.1-heuristic" when real backtesting didn't run. Those
  # approvals pollute decisions.jsonl with false-positive edge. Gate added
  # 2026-04-24 per AUDIT-VALIDATOR.md.
  failure_mode="$(echo "$verdict_json" | jq -r '.failure_mode // ""' 2>/dev/null || echo "")"
  if [ "$failure_mode" = "v0.1-heuristic" ]; then
    step_log "$SCOPE" "warn" "rejecting stubbed verdict for $local_id (failure_mode=v0.1-heuristic)"
    rejected_dir="$CONDUCTOR_REJECTED"
    mkdir -p "$rejected_dir"
    mv "$approved" "$rejected_dir/stubbed-$(basename "$approved")"
    continue
  fi

  decision="$(echo "$verdict_json" | jq -c --arg id "$local_id" --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" '
    {
      decision_id: $id,
      emitted_at: $ts,
      verdict: .,
      go_live: false,
      human_approval_required: true,
      kill_switch: (.kill_switch // "UNDEFINED — operator must set before activation")
    }
  ')"

  echo "$decision" >>"$DECISIONS_FILE"

  # Archive the approved file so we don't re-emit next cycle.
  archive_dir="$STATE_DIR/inbox/conductor/archived"
  mkdir -p "$archive_dir"
  mv "$approved" "$archive_dir/"

  emitted=$((emitted + 1))
  step_log "$SCOPE" "info" "decision appended, archived $approved"

  # Status notification
  {
    echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] DECISION READY: $local_id"
    echo "  Human approval required before live activation."
    echo "  Review: jq '.' <<< \"$decision\""
  } >>"$STATUS_FILE"
done
shopt -u nullglob

step_log "$SCOPE" "info" "end emitted=$emitted"
echo "deploy: emitted=$emitted"
