#!/bin/bash
# Step [3] — regime-stamp.sh
# In:  state/inbox/regime-detector/pending/*.json
# Out: state/inbox/conductor/approved/*.json (match ≥ 3)
#      state/inbox/conductor/rejected/*.json (match < 3, reason=regime-mismatch)
# Retry: 2 attempts, 5s backoff.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config.sh"
source "$SCRIPT_DIR/../../lib/step-lib.sh"

STEP_EXPECTED_S=120
SCOPE="regime-stamp"

step_log "$SCOPE" "info" "begin"
step_reap "$CONDUCTOR_APPROVED"
step_reap "$CONDUCTOR_REJECTED"

approved=0 rejected=0 failed=0
shopt -s nullglob
for pending in "$REGIME_PENDING"/*.json; do
  [ -f "$pending" ] || continue
  local_id="$(basename "$pending" .json)"

  # Avoid reprocessing
  if [ -f "$CONDUCTOR_APPROVED/$local_id.json" ] || [ -f "$CONDUCTOR_REJECTED/$local_id.json" ]; then
    step_log "$SCOPE" "debug" "skip $local_id (already routed)"
    continue
  fi

  step_log "$SCOPE" "info" "stamping $local_id"
  payload="$(cat "$pending")"

  # Direct call (no bash -c) with inline retry; matches distill.sh pattern.
  attempt=1 output=""
  while [ "$attempt" -le 2 ]; do
    output="$(call_claude "$MILLIONAIRE_DIR/prompts/regime-detector.md" "$payload" "$MODEL_REGIME" 2>>"$LOG_FILE")" && break
    step_log "$SCOPE" "warn" "attempt $attempt/2 failed for $local_id"
    sleep $((attempt * 5))
    attempt=$((attempt + 1))
    output=""
  done

  if [ -z "$output" ]; then
    step_log "$SCOPE" "error" "claude empty for $local_id"
    failed=$((failed + 1))
    continue
  fi

  # Parse verdict; accept both .verdict and legacy .route
  if [ "${DRY:-0}" = "1" ]; then
    verdict="approved"
  else
    verdict="$(echo "$output" | jq -r '.verdict // .route // "rejected"' 2>/dev/null || echo rejected)"
  fi

  target_dir="$CONDUCTOR_APPROVED"
  [ "$verdict" != "approved" ] && target_dir="$CONDUCTOR_REJECTED"
  out_path="$target_dir/$local_id.json"

  # Merge claude's routing decision INTO the original pointer so we preserve
  # the prim markdown, id, vertical, ICE scores for downstream steps.
  merged="$(jq -c -n --argjson orig "$payload" --argjson stamp "$output" '
    $orig + $stamp + {
      verdict: ($stamp.verdict // "rejected"),
      regime_stamped_at: (now | todate)
    }
  ' 2>/dev/null)"

  if [ -z "$merged" ]; then
    # Fall back to original + claude's output side-by-side
    merged="$(jq -c -n --argjson orig "$payload" --arg raw "$output" '$orig + {regime_stamp_raw: $raw, verdict: "rejected", merge_error: true}')"
    step_log "$SCOPE" "warn" "merge failed for $local_id, wrote fallback"
  fi

  lock="$(step_begin_write "$out_path")"
  printf '%s\n' "$merged" >"$lock"
  step_commit_write "$out_path"
  rm -f "$pending"

  if [ "$verdict" = "approved" ]; then approved=$((approved + 1)); else rejected=$((rejected + 1)); fi
  step_log "$SCOPE" "info" "routed $local_id → $verdict"
done
shopt -u nullglob

step_log "$SCOPE" "info" "end approved=$approved rejected=$rejected failed=$failed"
echo "regime-stamp: approved=$approved rejected=$rejected failed=$failed"
exit $([ "$failed" -eq 0 ] && echo 0 || echo 1)
