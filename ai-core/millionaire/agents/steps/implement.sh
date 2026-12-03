#!/bin/bash
# Step [5] — implement.sh
# v0.1 PASS-THROUGH. No auto-integration with target projects yet; paying claude
# to fabricate code paths is negative ROI. Forward each selected prim to
# validator/pending with implementation_status = "pending-human".
# v0.2 will replace with a claude call that emits code + config.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config.sh"
source "$SCRIPT_DIR/../../lib/step-lib.sh"

STEP_EXPECTED_S=30
SCOPE="implement"

step_log "$SCOPE" "info" "begin"
step_reap "$VALIDATOR_PENDING"

if [ ! -f "$IMPLEMENTER_SELECTION" ]; then
  step_log "$SCOPE" "warn" "no selection file — skipping"
  echo "implement: no selection"
  exit 0
fi

selection="$(cat "$IMPLEMENTER_SELECTION")"
n_selected="$(echo "$selection" | jq '.selected | length' 2>/dev/null || echo 0)"

if [ "$n_selected" -eq 0 ]; then
  step_log "$SCOPE" "warn" "selection.json had no .selected entries"
  echo "implement: empty selection"
  exit 0
fi

handoffs=0
for i in $(seq 0 $((n_selected - 1))); do
  item="$(echo "$selection" | jq -c ".selected[$i]")"
  prim_id="$(echo "$item" | jq -r '.id')"
  vertical="$(echo "$item" | jq -r '.vertical')"
  out_path="$VALIDATOR_PENDING/${prim_id}.json"

  if [ -f "$out_path" ]; then
    step_log "$SCOPE" "debug" "skip $prim_id (handoff already exists)"
    continue
  fi

  handoff="$(echo "$item" | jq -c '{
    prim: .payload,
    ice: .ice, moat: .moat,
    vertical: .vertical,
    implementation_status: "pending-human",
    handoff_version: "v0.1-passthrough",
    handoff_at: (now | todate)
  }')"

  lock="$(step_begin_write "$out_path")"
  printf '%s\n' "$handoff" >"$lock"
  step_commit_write "$out_path"
  step_log "$SCOPE" "info" "handoff $vertical/$prim_id → $out_path"
  handoffs=$((handoffs + 1))
done

archive="$STATE_DIR/inbox/implementer/archive"
mkdir -p "$archive"
mv "$IMPLEMENTER_SELECTION" "$archive/selection-$(date -u +%Y%m%dT%H%M%SZ).json"

step_log "$SCOPE" "info" "end handoffs=$handoffs"
echo "implement: v0.1 passthrough handoffs=$handoffs"
