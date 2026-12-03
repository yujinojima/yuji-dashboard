#!/bin/bash
# Step [6] — validate.sh
# In:  state/inbox/validator/pending/*.json
# Out: state/inbox/conductor/approved/*.json  (pass → triggers deploy signal)
#      state/inbox/conductor/rejected/*.json  (fail → conductor loops back to [4])
# Retry: 0 attempts. Validation is slow & deterministic; failures are real signal.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config.sh"
source "$SCRIPT_DIR/../../lib/step-lib.sh"

STEP_EXPECTED_S=2400
SCOPE="validate"

step_log "$SCOPE" "info" "begin"

pass=0 fail=0 errored=0
shopt -s nullglob
for pending in "$VALIDATOR_PENDING"/*.json; do
  [ -f "$pending" ] || continue
  local_id="$(basename "$pending" .json)"
  step_log "$SCOPE" "info" "validating $local_id"

  payload="$(cat "$pending")"

  # === v0.2 enrichment (2026-04-24, per AUDIT-VALIDATOR.md) =================
  # Run tools/walk_forward.sh when the payload points at a crypto freqtrade
  # strategy class. Inject measured metrics into the payload so the LLM bases
  # its verdict on real numbers rather than heuristic structure checks. If
  # anything fails (docker down, strategy unknown, no OK rows), measured_metrics
  # becomes an explicit status object so the prompt can fail closed instead of
  # passing through a v0.1-heuristic stub.
  vertical="$(echo "$payload" | jq -r '.vertical // (.prim.vertical // "unknown")' 2>/dev/null || echo unknown)"
  strategy_class="$(echo "$payload" | jq -r '.strategy_class // (.prim.strategy_class // "")' 2>/dev/null || echo "")"
  measured='{"status":"skipped","reason":"no strategy_class in payload"}'

  if [ "$vertical" = "crypto" ] && [ -n "$strategy_class" ]; then
    step_log "$SCOPE" "info" "running walk-forward for $strategy_class"
    wf_csv="$MILLIONAIRE_DIR/tools/walk_forward_results.csv"
    if STRATEGIES="$strategy_class" \
       CONTAINER="${WF_CONTAINER:-freqtrade-champion}" \
       TEST_DAYS="${WF_TEST_DAYS:-60}" \
       STEP_DAYS="${WF_STEP_DAYS:-30}" \
       START_DATE="${WF_START_DATE:-20260101}" \
       END_DATE="${WF_END_DATE:-20260420}" \
       bash "$MILLIONAIRE_DIR/tools/walk_forward.sh" >/dev/null 2>&1; then
      measured="$(awk -F, -v s="$strategy_class" '
        NR>1 && $1==s && $11~/OK/ {
          cnt++; sh+=$6; tr+=$9; dd+=$8; wr+=$10
        }
        END {
          if (cnt>0) {
            printf "{\"status\":\"measured\",\"walk_forward_sharpe\":%.3f,\"mean_trades\":%.0f,\"mean_dd\":%.2f,\"mean_winrate\":%.3f,\"windows\":%d}", sh/cnt, tr/cnt, dd/cnt, wr/cnt, cnt
          } else {
            print "{\"status\":\"no_ok_windows\",\"reason\":\"walk_forward.sh produced zero OK rows for this strategy\"}"
          }
        }' "$wf_csv" 2>/dev/null)"
    else
      measured='{"status":"error","reason":"walk_forward.sh exit non-zero — check tools/walk_forward.log"}'
    fi
  elif [ "$vertical" = "polymarket" ]; then
    measured='{"status":"skipped","reason":"polymarket historical orderbook capture not yet wired — see AUDIT-POLYMARKET-EDGE.md"}'
  fi

  payload="$(echo "$payload" | jq --argjson m "$measured" '. + {measured_metrics: $m}' 2>/dev/null || echo "$payload")"
  # === /v0.2 enrichment =====================================================

  # Ask the validator agent to emit a JSON verdict based on measured_metrics.
  output="$(call_claude "$MILLIONAIRE_DIR/prompts/validator.md" "$payload" "$MODEL_VALIDATOR" 2>/dev/null || echo '')"

  if [ -z "$output" ]; then
    step_log "$SCOPE" "error" "empty validator output for $local_id"
    errored=$((errored + 1))
    continue
  fi

  verdict="rejected"
  if [ "${DRY:-0}" = "1" ]; then
    verdict="approved"
  else
    verdict="$(echo "$output" | jq -r '.verdict // "rejected"' 2>/dev/null || echo rejected)"
  fi

  target_dir="$CONDUCTOR_APPROVED"
  [ "$verdict" = "rejected" ] && target_dir="$CONDUCTOR_REJECTED"
  out_path="$target_dir/validated-$local_id.json"

  lock="$(step_begin_write "$out_path")"
  printf '%s\n' "$output" >"$lock"
  step_commit_write "$out_path"
  rm -f "$pending"

  if [ "$verdict" = "approved" ]; then pass=$((pass + 1)); else fail=$((fail + 1)); fi
  step_log "$SCOPE" "info" "verdict $local_id → $verdict"
done
shopt -u nullglob

step_log "$SCOPE" "info" "end pass=$pass fail=$fail errored=$errored"
echo "validate: pass=$pass fail=$fail errored=$errored"

# Exit non-zero ONLY if the step itself errored.
# A validator "fail" verdict is not a step failure — the conductor handles the [6]→[4] loop.
exit $([ "$errored" -eq 0 ] && echo 0 || echo 2)
