#!/usr/bin/env bash
# Local PivotBreakout paper/TradingView observation workflow.
# Research-only: does not start Freqtrade, place trades, use keys, or fetch network data.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
LOG_TOOL="$ROOT/ai-core/tradepractice/tools/pivot_paper_observation_log.py"
REPORT_TOOL="$ROOT/ai-core/tradepractice/tools/pivot_paper_observation_report.py"
OUT_DIR="$ROOT/ai-core/plays/outputs/paper"
SAMPLE_DIR="$OUT_DIR/samples"
JSONL="$OUT_DIR/pivot-paper-manual-observations.jsonl"
SIGNALS_CSV="$OUT_DIR/pivot-paper-signals.csv"
REPORT_MD="$OUT_DIR/pivot-paper-observation-review.md"
SUMMARY_CSV="$OUT_DIR/pivot-paper-quality-tier-summary.csv"

usage() {
  cat <<'EOF'
Usage:
  pivot_paper_observation_workflow.sh template [output.json]
  pivot_paper_observation_workflow.sh sample
  pivot_paper_observation_workflow.sh append input.json
  pivot_paper_observation_workflow.sh report
  pivot_paper_observation_workflow.sh status

Research-only helper for PivotBreakout manual/TradingView observations.
It never starts paper/live trading, never uses exchange keys, and never fetches network data.

Commands:
  template   Write a blank observation JSON template.
  sample     Create and append three sample BTC/ETH/SOL observations, then report.
  append     Validate and append a manual observation JSON to local JSONL/CSV logs.
  report     Regenerate markdown + CSV tier summary from current local observations.
  status     Show current local observation files and row counts.
EOF
}

count_lines() {
  local path="$1"
  if [ -f "$path" ]; then
    wc -l < "$path" | tr -d ' '
  else
    echo 0
  fi
}

cmd_template() {
  mkdir -p "$SAMPLE_DIR"
  local out="${1:-$SAMPLE_DIR/manual-observation-template.json}"
  python3 "$LOG_TOOL" --print-template > "$out"
  echo "wrote template: $out"
}

write_sample_json() {
  local out="$1" pair="$2" tier="$3" signal="$4" confirmed="$5" filtered="$6" conflicted="$7" decision="$8" notes="$9"
  cat > "$out" <<EOF
{
  "observed_at_utc": "2026-05-22T00:00:00Z",
  "operator": "bot-lab-sample",
  "pair": "$pair",
  "timeframe": "4h",
  "tradingview_url_or_chart_id": "sample-local-only",
  "candle_open_time_utc": "2026-05-21T20:00:00Z",
  "candle_close_time_utc": "2026-05-22T00:00:00Z",
  "pivot_breakout_signal_present": $signal,
  "signal_source": "manual_tradingview_observation_sample",
  "breakout_level": null,
  "current_price": null,
  "candle_closed": true,
  "allocator_decision": "$decision",
  "local_proxy_confirmation_count": 1,
  "local_proxy_filter_count": 0,
  "local_proxy_reason_codes": ["sample_local_context"],
  "local_proxy_filter_codes": [],
  "local_proxy_confirmed": $confirmed,
  "local_proxy_filtered": $filtered,
  "local_proxy_conflicted": $conflicted,
  "quality_tier": "$tier",
  "quality_tier_reason_codes": ["sample_workflow_seed"],
  "manual_notes": "$notes",
  "research_only": true,
  "paper_or_live_approved": false
}
EOF
}

cmd_sample() {
  mkdir -p "$SAMPLE_DIR"
  write_sample_json "$SAMPLE_DIR/btc-a-sample.json" "BTC/USDT" "A" true true false false "allow" "Sample only: strong observation candidate; not execution approval."
  write_sample_json "$SAMPLE_DIR/eth-c-sample.json" "ETH/USDT" "C" false false false true "hold" "Sample only: conflicted/manual watch; not execution approval."
  write_sample_json "$SAMPLE_DIR/sol-d-sample.json" "SOL/USDT" "D" true false true false "block" "Sample only: danger tier observation; not automated blocking instruction."

  python3 "$LOG_TOOL" --input "$SAMPLE_DIR/btc-a-sample.json"
  python3 "$LOG_TOOL" --input "$SAMPLE_DIR/eth-c-sample.json"
  python3 "$LOG_TOOL" --input "$SAMPLE_DIR/sol-d-sample.json"
  python3 "$REPORT_TOOL" --print | sed -n '1,45p'
  echo "sample workflow complete"
}

cmd_append() {
  local input="${1:-}"
  if [ -z "$input" ]; then
    echo "ERROR: append requires input.json" >&2
    exit 2
  fi
  python3 "$LOG_TOOL" --input "$input"
  python3 "$REPORT_TOOL"
}

cmd_report() {
  python3 "$REPORT_TOOL" --print
}

cmd_status() {
  echo "root: $ROOT"
  echo "jsonl: $JSONL ($(count_lines "$JSONL") rows)"
  echo "signals_csv: $SIGNALS_CSV ($(count_lines "$SIGNALS_CSV") lines incl header)"
  echo "report_md: $REPORT_MD"
  echo "summary_csv: $SUMMARY_CSV"
  [ -f "$REPORT_MD" ] && sed -n '1,32p' "$REPORT_MD"
}

case "${1:-}" in
  template) shift; cmd_template "$@" ;;
  sample) shift; cmd_sample "$@" ;;
  append) shift; cmd_append "$@" ;;
  report) shift; cmd_report "$@" ;;
  status) shift; cmd_status "$@" ;;
  -h|--help|help|"") usage ;;
  *) echo "ERROR: unknown command: $1" >&2; usage; exit 2 ;;
esac
