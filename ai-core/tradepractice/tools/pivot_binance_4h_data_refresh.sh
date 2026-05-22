#!/usr/bin/env bash
# Scoped PivotBreakout Binance 4h OHLCV refresh wrapper.
# Default is dry-run. --execute performs a network download-data action.
# Does not start Freqtrade trade mode, containers, paper/live trading, or use keys.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
USER_DATA_DIR="${REPO_ROOT}/freqtrade/user_data"
CONFIG="${USER_DATA_DIR}/config-binance-usdt.json"
MODE="dry-run"
TIMERANGE="20220101-"

usage() {
  cat <<'EOF'
Usage: ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh [--dry-run|--execute] [--timerange YYYYMMDD-] [--help]

Scoped data refresh for PivotBreakout research/confluence checks only.

Scope:
  Exchange: Binance
  Timeframe: 4h
  Pairs: BTC/USDT, ETH/USDT, SOL/USDT
  Config: freqtrade/user_data/config-binance-usdt.json

Safety:
  --dry-run is default and prints the exact command only.
  --execute performs a network OHLCV download and requires explicit Yuji approval.
  This does not start paper/live trading, containers, or use exchange keys.
  This must not be treated as paper/live approval.
EOF
}

shell_quote_command() {
  local quoted=()
  local arg
  for arg in "$@"; do
    quoted+=("$(printf '%q' "$arg")")
  done
  printf '%s\n' "${quoted[*]}"
}

while (($#)); do
  case "$1" in
    --dry-run)
      MODE="dry-run"
      ;;
    --execute)
      MODE="execute"
      ;;
    --timerange)
      shift
      TIMERANGE="${1:?--timerange requires value like 20220101-}"
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      printf 'ERROR: unknown argument: %s\n\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

cmd=(
  freqtrade download-data
  --userdir "${USER_DATA_DIR}"
  --config "${CONFIG}"
  --exchange binance
  --timeframes 4h
  --pairs BTC/USDT ETH/USDT SOL/USDT
  --timerange "${TIMERANGE}"
)

cat <<EOF
# PivotBreakout Binance 4h data refresh
# Mode: ${MODE}
# Scope: BTC/USDT ETH/USDT SOL/USDT, 4h, Binance, timerange ${TIMERANGE}
# Boundary: data download only; no paper/live launch; no keys; no containers.
EOF

shell_quote_command "${cmd[@]}"

if [[ "${MODE}" == "dry-run" ]]; then
  cat <<'EOF'

# Dry-run only: command printed, not executed.
# To execute, Yuji must explicitly approve the network data refresh scope, then run with --execute.
EOF
  exit 0
fi

cat <<'EOF'
# Executing approved network data refresh now.
# This still does not start trading.
EOF
"${cmd[@]}"
