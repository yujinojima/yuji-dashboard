#!/bin/bash
# smart-conductor.sh — budget-aware wrapper around conductor.sh
# Runs N cycles, tuning MODEL_* per-cycle based on remaining budget.
# High headroom → opus on regime-stamp + select (highest-stakes decisions).
# Low headroom → sonnet everywhere.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../config.sh"
source "$SCRIPT_DIR/../lib/budget.sh"
source "$SCRIPT_DIR/../lib/step-lib.sh"

init_budget
SCOPE="smart-conductor"

step_log "$SCOPE" "info" "start MAX_CYCLES=$MAX_CYCLES"
show_budget

for (( cycle=1; cycle <= MAX_CYCLES; cycle++ )); do
  pct="$(get_budget_percent)"
  # Simple tier logic: <50% used → opus on the stakes; else sonnet.
  if [ "$pct" -lt 50 ]; then
    export MODEL_REGIME="opus"
    export MODEL_CONDUCTOR="opus"
    tier="premium"
  else
    export MODEL_REGIME="sonnet"
    export MODEL_CONDUCTOR="sonnet"
    tier="economy"
  fi

  step_log "$SCOPE" "info" "cycle $cycle/$MAX_CYCLES tier=$tier budget_pct=$pct"
  CYCLE_ID="$(date -u +%Y%m%dT%H%M%SZ)-c$cycle" \
  bash "$SCRIPT_DIR/conductor.sh" || step_log "$SCOPE" "warn" "cycle $cycle returned non-zero"

  # Budget guard — break if we've blown through the session cap.
  if [ "$(get_budget_percent)" -ge 95 ]; then
    step_log "$SCOPE" "warn" "budget ≥95% — halting further cycles"
    break
  fi

  [ "$cycle" -lt "$MAX_CYCLES" ] && sleep "$POLL_INTERVAL"
done

step_log "$SCOPE" "info" "end cycles_run=$cycle"
show_budget
