#!/usr/bin/env bash
# PivotBreakout post-refresh local regeneration pipeline.
# Defaults to dry-run. Does not download data, start trading, use keys, or touch containers.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
MODE="dry-run"
STAMP="$(date -u +%Y-%m-%d)"

usage() {
  cat <<'EOF'
Usage: ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh [--dry-run|--execute] [--help]

Runs the local-only post-refresh regeneration sequence for PivotBreakout:
  1. data freshness report
  2. local OHLCV-derived proxy features
  3. indicator + proxy confluence report
  4. Bot Lab doctor
  5. paper-readiness gate

Safety:
  --dry-run is default and only prints commands.
  --execute runs local analysis commands only.
  This script does NOT download data, start paper/live trading, use keys,
  start/stop containers, or edit active configs.
EOF
}

quote_cmd() {
  local quoted=()
  local arg
  for arg in "$@"; do quoted+=("$(printf '%q' "$arg")"); done
  printf '%s\n' "${quoted[*]}"
}

run_or_print() {
  local label="$1"; shift
  printf '\n# %s\n' "$label"
  quote_cmd "$@"
  if [[ "$MODE" == "execute" ]]; then
    "$@"
  fi
}

while (($#)); do
  case "$1" in
    --dry-run) MODE="dry-run" ;;
    --execute) MODE="execute" ;;
    --help|-h) usage; exit 0 ;;
    *) printf 'ERROR: unknown argument: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

cd "$ROOT"

cat <<EOF
# PivotBreakout post-refresh local pipeline
# Mode: $MODE
# Boundary: local analysis only; no data download; no trading; no keys; no containers.
EOF

run_or_print \
  "1. Local data freshness report" \
  python3 ai-core/tradepractice/tools/freqtrade_data_report.py \
    --output "ai-core/plays/notes/${STAMP}-data-freshness-post-refresh.md"

run_or_print \
  "2. Regenerate local OHLCV-derived proxy features" \
  python3 ai-core/tradepractice/tools/local_orderflow_proxy_features.py \
    --input-dir freqtrade/user_data/data/binance \
    --output ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv \
    --exchange binance \
    --timeframe 4h \
    --pair BTC/USDT \
    --pair ETH/USDT \
    --pair SOL/USDT \
    --stdout-format summary

run_or_print \
  "3. Regenerate indicator + proxy confluence report" \
  python3 ai-core/tradepractice/tools/pivot_indicator_confluence_check.py \
    --stale-days 2

run_or_print \
  "4. Run Bot Lab doctor" \
  ./ai-core/millionaire/agents/bot-lab/bin/doctor.sh

run_or_print \
  "5. Run paper-readiness gate" \
  ./ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh

if [[ "$MODE" == "dry-run" ]]; then
  cat <<'EOF'

# Dry-run only: commands printed, not executed.
# Run with --execute only after an approved data refresh has completed.
EOF
fi
