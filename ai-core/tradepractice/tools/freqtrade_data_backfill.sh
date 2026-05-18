#!/usr/bin/env bash
set -euo pipefail

# Safe Freqtrade historical data backfill runner.
# Stage 2 of ai-core/plays/2026-05-19-historical-data-backfill.md
#
# This script is intentionally static: targets come from the Stage 1 inventory note
# and only include standalone configs with safely resolvable exchange/pair/timeframe
# metadata. It does not read or print secrets, env values, exchange keys, wallet keys,
# or full config dumps. It never starts, stops, restarts, or touches trading containers.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../.." && pwd)"
USER_DATA_DIR="${REPO_ROOT}/freqtrade/user_data"

MODE="dry-run"

usage() {
  cat <<'USAGE'
Usage: ai-core/tradepractice/tools/freqtrade_data_backfill.sh [--dry-run|--execute] [--help]

Print or execute the minimum Freqtrade download-data commands from the Stage 1
historical coverage inventory.

Options:
  --dry-run   Print commands only. This is the default.
  --execute   Run the printed commands. Required for any live download action.
  -h, --help  Show this help.

Safety notes:
  - Dry-run is the default and performs no network/data writes.
  - Execution is refused unless --execute is passed explicitly.
  - Commands use local config file paths only; this script never prints config contents,
    secrets, API keys, env values, wallet keys, or exchange keys.
  - This script never restarts or reconfigures live trading containers.
USAGE
}

shell_quote_command() {
  local quoted=()
  local arg
  for arg in "$@"; do
    quoted+=("$(printf '%q' "$arg")")
  done
  printf '%s\n' "${quoted[*]}"
}

run_or_print() {
  local label="$1"
  shift

  printf '\n# %s\n' "$label"
  shell_quote_command "$@"

  if [[ "${MODE}" == "execute" ]]; then
    "$@"
  fi
}

main() {
  while (($#)); do
    case "$1" in
      --dry-run)
        MODE="dry-run"
        ;;
      --execute)
        MODE="execute"
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        printf 'Error: unknown argument: %s\n\n' "$1" >&2
        usage >&2
        exit 2
        ;;
    esac
    shift
  done

  cat <<EOF
# Freqtrade historical data backfill plan
# Source inventory: ai-core/plays/notes/2026-05-19-data-inventory.md
# Mode: ${MODE}
#
# Minimum recommended groups:
# 1. config.json / kraken / 1h / USD pairs: refresh stale data and extend before 2026-03-10.
# 2. config-binance-usdt.json / binance / 4h / USDT pairs: refresh stale data from existing 2022+ coverage.
#
# Partial overlay configs are intentionally excluded because they do not declare
# exchange and pair whitelist in-file: config-challenger-a.json,
# config-challenger-b.json, config-champion.json, config-usd-live.json.
EOF

  if [[ "${MODE}" == "dry-run" ]]; then
    printf '# Dry-run only: no commands will be executed. Pass --execute to download data.\n'
  fi

  run_or_print \
    "config.json / kraken / 1h / BTC, ETH, SOL, XRP, ADA, AVAX, LINK, DOGE USD" \
    freqtrade download-data \
      --userdir "${USER_DATA_DIR}" \
      --config "${USER_DATA_DIR}/config.json" \
      --exchange kraken \
      --timeframes 1h \
      --pairs BTC/USD ETH/USD SOL/USD XRP/USD ADA/USD AVAX/USD LINK/USD DOGE/USD \
      --timerange 20200101-

  run_or_print \
    "config-binance-usdt.json / binance / 4h / BTC, ETH, SOL USDT" \
    freqtrade download-data \
      --userdir "${USER_DATA_DIR}" \
      --config "${USER_DATA_DIR}/config-binance-usdt.json" \
      --exchange binance \
      --timeframes 4h \
      --pairs BTC/USDT ETH/USDT SOL/USDT \
      --timerange 20220101-

  if [[ "${MODE}" == "dry-run" ]]; then
    cat <<'EOF'

# Refused live execution by default.
# Review the commands above in Stage 5 before running with --execute.
EOF
  fi
}

main "$@"
