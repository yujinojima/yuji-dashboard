#!/bin/bash
# conductor.sh — thin 7-step dispatcher for Project Millionaire
# Flow:  scout-loop → [2] distill → [3] regime-stamp → [4] select → [5] implement → [6] validate → [7] deploy
# Failure loop: validator "fail" verdict is written to rejected/; the next cycle's [4] select.sh
# will skip the failed prim (via presence in rejected/) and pick the next-best ICE candidate.
# Step-script failures (claude errors, I/O) stop the cycle but leave inbox state intact for next tick.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config.sh"
source "$SCRIPT_DIR/../lib/step-lib.sh"

STEPS_DIR="$SCRIPT_DIR/steps"
CYCLE_ID="${CYCLE_ID:-$(date -u +%Y%m%dT%H%M%SZ)}"
export CYCLE_ID

SCOPE="conductor"
step_log "$SCOPE" "info" "cycle $CYCLE_ID start (DRY=${DRY:-0})"

# ── Global reaper sweep ──
# Each step reaps its own inbox at start, but we do a broad sweep here too.
for dir in "$SCOUT_RAW" "$DISTILLER_PENDING" "$REGIME_PENDING" "$CONDUCTOR_APPROVED" "$CONDUCTOR_REJECTED" "$VALIDATOR_PENDING" "$(dirname "$IMPLEMENTER_SELECTION")"; do
  step_reap "$dir"
done

# ── Dispatch ──
run_step() {
  local name="$1" script="$2"
  if [ ! -x "$script" ]; then
    step_log "$SCOPE" "error" "$name missing or not executable: $script"
    return 2
  fi
  step_log "$SCOPE" "info" "-> $name"
  local start end rc
  start=$(date +%s)
  set +e
  bash "$script"
  rc=$?
  set -e
  end=$(date +%s)
  step_log "$SCOPE" "info" "<- $name rc=$rc elapsed_s=$((end - start))"
  return $rc
}

# Step [1] is already a standalone loop — invoke it optionally.
if [ "${SKIP_SCOUT:-0}" != "1" ]; then
  run_step "[1] scout-loop" "$MILLIONAIRE_DIR/scout-loop.sh" || step_log "$SCOPE" "warn" "scout-loop non-zero (continuing)"
fi

# Steps 2..7 in order. Continue on soft failures (non-fatal rc≠0) so partial progress persists.
for pair in \
  "[2] distill:$STEPS_DIR/distill.sh" \
  "[3] regime-stamp:$STEPS_DIR/regime-stamp.sh" \
  "[4] select:$STEPS_DIR/select.sh" \
  "[5] implement:$STEPS_DIR/implement.sh" \
  "[6] validate:$STEPS_DIR/validate.sh" \
  "[7] deploy:$STEPS_DIR/deploy.sh"; do
  name="${pair%%:*}"
  script="${pair#*:}"
  if ! run_step "$name" "$script"; then
    step_log "$SCOPE" "warn" "$name returned non-zero; next cycle will retry"
    # Do NOT break — downstream steps may still have work to do from prior cycles.
  fi
done

# ── Cycle summary ──
decisions_today=0
if [ -f "$DECISIONS_FILE" ]; then
  decisions_today="$(grep -c "$(date -u +%Y-%m-%d)" "$DECISIONS_FILE" 2>/dev/null || true)"
  decisions_today="${decisions_today:-0}"
fi
approved_pool="$(find "$CONDUCTOR_APPROVED" -maxdepth 1 -name '*.json' -type f 2>/dev/null | wc -l)"
rejected_pool="$(find "$CONDUCTOR_REJECTED" -maxdepth 1 -name '*.json' -type f 2>/dev/null | wc -l)"
validator_queue="$(find "$VALIDATOR_PENDING" -maxdepth 1 -name '*.json' -type f 2>/dev/null | wc -l)"

step_log "$SCOPE" "info" "cycle $CYCLE_ID end" \
  "$(jq -n \
      --arg c "$CYCLE_ID" \
      --argjson d "$decisions_today" \
      --argjson a "$approved_pool" \
      --argjson r "$rejected_pool" \
      --argjson v "$validator_queue" \
      '{cycle:$c,decisions_today:$d,approved_pool:$a,rejected_pool:$r,validator_queue:$v}')"

{
  echo "=== cycle $CYCLE_ID summary ==="
  echo "  decisions today:  $decisions_today"
  echo "  approved pool:    $approved_pool"
  echo "  rejected pool:    $rejected_pool"
  echo "  validator queue:  $validator_queue"
  echo "  log:              $LOG_FILE"
  echo "  decisions:        $DECISIONS_FILE"
} >&2
