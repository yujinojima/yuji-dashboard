#!/usr/bin/env bash
# =============================================================================
# walk_forward.sh - Walk-forward tournament for freqtrade strategies (v1)
# =============================================================================
#
# WHAT
#   Rolling out-of-sample (OOS) backtests across strategies x windows.
#   Extracts metrics, writes CSV, prints PASS/FAIL table against the
#   Apr-30 kill/pivot gate.
#
# WHY ONLY OOS (NO TRAIN WINDOW IN V1)
#   Yuji* strategies are rule-based - no ML fit. Sliding a TEST_DAYS window
#   forward by STEP_DAYS gives pure OOS samples. When hyperopt/FreqAI is
#   added, re-enable TRAIN_DAYS (reserved below).
#
# USAGE
#   bash walk_forward.sh                                    # full tournament
#   STRATEGIES=YujiFluidStrategy TEST_DAYS=30 STEP_DAYS=60 bash walk_forward.sh
#
# SMOKE TEST (run FIRST, ~5 min):
#   STRATEGIES=YujiFluidStrategy START_DATE=20260101 END_DATE=20260401 \
#   TEST_DAYS=30 STEP_DAYS=60 bash walk_forward.sh
#
# OUTPUTS
#   CSV:     ai-core/tradepractice/tools/walk_forward_results.csv
#   Log:     ai-core/tradepractice/tools/walk_forward.log
#   Console: aggregated table + PASS/FAIL verdict per strategy
#
# GATE (all three):
#   - mean OOS Sharpe        > 1.0
#   - mean CAGR              > 5%
#   - mean trades per window >= 30
#
# EXEC MODEL
#   Freqtrade runs in a long-lived docker container named "freqtrade".
#   We exec into it per window. Host path maps:
#       host /home/yuji/Desktop/YujiProject/freqtrade/user_data
#         -> container /freqtrade/user_data
# =============================================================================

set -eu
# NOTE: pipefail deliberately off — ls|head, unzip|jq, echo|jq all legitimately
# SIGPIPE when the downstream finishes reading. We validate outputs explicitly.

STRATEGIES="${STRATEGIES:-YujiFluidStrategy,YujiStrategy,YujiSmartMoneyStrategy,YujiRegimeStrategy,YujiMTFMomentumAlignmentStrategy}"
CONFIG_CONTAINER="${CONFIG_CONTAINER:-/freqtrade/user_data/config.json}"
START_DATE="${START_DATE:-20241001}"
END_DATE="${END_DATE:-20260420}"
TRAIN_DAYS="${TRAIN_DAYS:-180}"   # reserved - unused in v1
TEST_DAYS="${TEST_DAYS:-90}"
STEP_DAYS="${STEP_DAYS:-30}"
CONTAINER="${CONTAINER:-freqtrade-champion}"

OUT_DIR="/home/yuji/Desktop/YujiProject/ai-core/tradepractice/tools"
CSV="$OUT_DIR/walk_forward_results.csv"
LOG="$OUT_DIR/walk_forward.log"
BT_HOST="/home/yuji/Desktop/YujiProject/freqtrade/user_data/backtest_results"

command -v docker >/dev/null || { echo "ERROR: docker not on PATH"; exit 1; }
command -v jq     >/dev/null || { echo "ERROR: jq not on PATH"; exit 1; }
docker ps --format '{{.Names}}' | grep -q "^${CONTAINER}$" || {
  echo "ERROR: container '${CONTAINER}' not running"; exit 1; }
mkdir -p "$OUT_DIR"

echo "strategy,window_start,window_end,profit_total,cagr,sharpe,calmar,max_drawdown_abs,trades,winrate,status" > "$CSV"
: > "$LOG"

add_days() { date -u -d "$1 +$2 days" +%Y%m%d; }

run_window() {
  local strat="$1" ts="$2" te="$3"
  echo "[$(date +%H:%M:%S)] ${strat} ${ts}-${te}" | tee -a "$LOG"
  if ! docker exec "$CONTAINER" freqtrade backtesting \
        --config "$CONFIG_CONTAINER" --strategy "$strat" \
        --timerange "${ts}-${te}" --cache none >>"$LOG" 2>&1; then
    echo "${strat},${ts},${te},,,,,,,,ERR" >> "$CSV"; return
  fi
  local zip_file; zip_file="$(ls -t "$BT_HOST"/backtest-result-*.zip 2>/dev/null | head -n1)"
  [[ -z "$zip_file" ]] && { echo "${strat},${ts},${te},,,,,,,,NOZIP" >> "$CSV"; return; }
  local json_name; json_name="$(basename "$zip_file" .zip).json"
  local stats; stats="$(unzip -p "$zip_file" "$json_name" | jq -c ".strategy.\"${strat}\"")"
  [[ "$stats" == "null" || -z "$stats" ]] && { echo "${strat},${ts},${te},,,,,,,,NOSTATS" >> "$CSV"; return; }
  echo "$stats" | jq -r --arg s "$strat" --arg ts "$ts" --arg te "$te" \
    '[$s,$ts,$te,.profit_total,.cagr,.sharpe,.calmar,.max_drawdown_abs,.total_trades,.winrate,"OK"]|@csv' \
    >> "$CSV"
}

echo "Walk-forward: TEST=${TEST_DAYS}d STEP=${STEP_DAYS}d range=${START_DATE}..${END_DATE}"
IFS=',' read -ra STRAT_ARR <<< "$STRATEGIES"
for strat in "${STRAT_ARR[@]}"; do
  echo "=== $strat ==="
  ts="$START_DATE"
  while :; do
    te="$(add_days "$ts" "$TEST_DAYS")"
    [[ "$te" > "$END_DATE" ]] && break
    run_window "$strat" "$ts" "$te"
    ts="$(add_days "$ts" "$STEP_DAYS")"
  done
done

echo
echo "===================== SUMMARY ====================="
printf "%-40s %8s %8s %8s %8s %8s  %s\n" \
  "strategy" "windows" "sharpe_mu" "sharpe_sd" "cagr_mu" "trades_mu" "verdict"
echo "---------------------------------------------------------------------------------------"
for strat in "${STRAT_ARR[@]}"; do
  awk -F',' -v s="$strat" '
    { gsub(/"/,"",$1); gsub(/"/,"",$11) }
    $1==s && $11=="OK" {
      n++; sh+=$6; sh2+=$6*$6; cg+=$5; tr+=$9
    }
    END {
      if(n==0){ printf "%-40s %8d %8s %8s %8s %8s  %s\n",s,0,"-","-","-","-","NO-DATA"; exit }
      mean_sh=sh/n; var=sh2/n-mean_sh*mean_sh; sd=(var>0?sqrt(var):0)
      mean_cg=cg/n; mean_tr=tr/n
      verdict=(mean_sh>1.0 && mean_cg>0.05 && mean_tr>=30)?"PASS":"FAIL"
      printf "%-40s %8d %8.3f %8.3f %8.3f %8.1f  %s\n",s,n,mean_sh,sd,mean_cg,mean_tr,verdict
    }' "$CSV"
done
echo "==================================================="
echo "CSV: $CSV"
echo "Log: $LOG"
