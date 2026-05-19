#!/usr/bin/env bash
# Couple TradingView market-state scouting to the Freqtrade data reports.
# Stage 4 of ai-core/plays/2026-05-19-historical-data-backfill.md

set -euo pipefail

ROOT="${ROOT:-/home/yuji/Desktop/YujiProject}"
PLAY_DATE="${PLAY_DATE:-2026-05-19}"
FRESHNESS_REPORT="$ROOT/ai-core/plays/notes/2026-05-19-data-freshness.md"
INVENTORY_REPORT="$ROOT/ai-core/plays/notes/2026-05-19-data-inventory.md"
OUT_FILE="$ROOT/ai-core/plays/notes/2026-05-19-market-context.md"
MORNING_CAPTURE="$ROOT/ai-core/tradepractice/tools/capture_morning_brief.sh"
BRIEF_FILE="$ROOT/ai-core/tradepractice/briefs/${PLAY_DATE}.md"
MODE="dry-run"
BT='`'

usage() {
  cat <<'USAGE'
Usage: ai-core/tradepractice/tools/capture_market_context.sh [--dry-run|--execute] [--help]

Create a TradingView market-context request brief coupled to the Freqtrade data
freshness report.

Options:
  --dry-run   Write the market-context request plan only. Default; no MCP required.
  --execute   Attempt a live TradingView MCP capture via capture_morning_brief.sh,
              then write the same request plan with a link to the captured brief.
  -h, --help  Show this help.

Safety notes:
  - TradingView is treated as a market-state scout and hypothesis generator only.
  - Freqtrade/walk-forward remains the final validator.
  - No secrets, env values, exchange keys, wallet keys, or config dumps are printed.
  - No trading containers are started, stopped, restarted, or reconfigured.
USAGE
}

while (($#)); do
  case "$1" in
    --dry-run) MODE="dry-run" ;;
    --execute) MODE="execute" ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Error: unknown argument: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

require_file() {
  local path="$1"
  if [[ ! -f "$path" ]]; then
    printf 'Error: required file missing: %s\n' "$path" >&2
    exit 1
  fi
}

market_rows() {
  cat <<'ROWS'
| Config | Freqtrade exchange/pair | Freqtrade timeframe | TradingView symbol | TradingView timeframe | Market-state labels to scout |
|---|---|---:|---|---:|---|
| config.json | kraken BTC/USD | 1h | KRAKEN:BTCUSD | 60 | trend_vs_range; volatility_squeeze_expansion; liquidity_sweep_fakeout; reclaim_breakdown; volume_anomaly |
| config.json | kraken ETH/USD | 1h | KRAKEN:ETHUSD | 60 | trend_vs_range; relative_strength_vs_btc_eth; volatility_squeeze_expansion; reclaim_breakdown; volume_anomaly |
| config.json | kraken SOL/USD | 1h | KRAKEN:SOLUSD | 60 | trend_vs_range; relative_strength_vs_btc_eth; liquidity_sweep_fakeout; reclaim_breakdown; volume_anomaly |
| config.json | kraken XRP/USD | 1h | KRAKEN:XRPUSD | 60 | trend_vs_range; relative_strength_vs_btc_eth; volatility_squeeze_expansion; reclaim_breakdown; volume_anomaly |
| config.json | kraken ADA/USD | 1h | KRAKEN:ADAUSD | 60 | trend_vs_range; relative_strength_vs_btc_eth; volatility_squeeze_expansion; reclaim_breakdown; volume_anomaly |
| config.json | kraken AVAX/USD | 1h | KRAKEN:AVAXUSD | 60 | trend_vs_range; relative_strength_vs_btc_eth; liquidity_sweep_fakeout; reclaim_breakdown; volume_anomaly |
| config.json | kraken LINK/USD | 1h | KRAKEN:LINKUSD | 60 | trend_vs_range; relative_strength_vs_btc_eth; volatility_squeeze_expansion; reclaim_breakdown; volume_anomaly |
| config.json | kraken DOGE/USD | 1h | KRAKEN:DOGEUSD | 60 | trend_vs_range; relative_strength_vs_btc_eth; volatility_squeeze_expansion; reclaim_breakdown; volume_anomaly |
| config-binance-usdt.json | binance BTC/USDT | 4h | BINANCE:BTCUSDT | 240 | trend_vs_range; btc_correlation_regime; volatility_squeeze_expansion; liquidity_sweep_fakeout; reclaim_breakdown; volume_anomaly |
| config-binance-usdt.json | binance ETH/USDT | 4h | BINANCE:ETHUSDT | 240 | trend_vs_range; relative_strength_vs_btc_eth; volatility_squeeze_expansion; reclaim_breakdown; volume_anomaly |
| config-binance-usdt.json | binance SOL/USDT | 4h | BINANCE:SOLUSDT | 240 | trend_vs_range; relative_strength_vs_btc_eth; liquidity_sweep_fakeout; reclaim_breakdown; volume_anomaly |
ROWS
}

write_note() {
  local capture_status="$1"
  local brief_note="$2"
  mkdir -p "$(dirname "$OUT_FILE")"
  {
    cat <<EOF
# TradingView market-context coupling — ${PLAY_DATE}

- Play: ${BT}ai-core/plays/2026-05-19-historical-data-backfill.md${BT}
- Stage: 4 — TradingView context coupling
- Mode: ${BT}${MODE}${BT}
- Data inventory: ${BT}ai-core/plays/notes/2026-05-19-data-inventory.md${BT}
- Data freshness report: ${BT}ai-core/plays/notes/2026-05-19-data-freshness.md${BT}
- Capture status: ${capture_status}
- Captured brief: ${brief_note}

## Role boundary

TradingView is used here as a market-state scout and hypothesis generator only. It can label trend/range, volatility, liquidity, relative-strength, volume, and reclaim/breakdown context for the configured Freqtrade pairs. Freqtrade backtests and walk-forward validation remain the final validator before any primitive promotion.

## Dataset context from Stage 3

- Canonical and duplicate/suspect data directories were equivalent by file count, size, and SHA-256 overlap in the freshness report.
- Existing Binance ${BT}4h${BT} history for ${BT}BTC/USDT${BT}, ${BT}ETH/USDT${BT}, and ${BT}SOL/USDT${BT} is usable; only stale-tail refresh is recommended before execution review.
- Kraken configured ${BT}1h${BT} USD pairs need deeper pre-2026-03-10 history plus stale-tail refresh before high-confidence walk-forward work.

## TradingView request matrix

EOF
    market_rows
    cat <<'EOF'

## Dry-run request payload summary

If TradingView MCP is available, request market-state context for the symbols/timeframes above and record:

- trend vs range
- volatility squeeze / expansion
- liquidity sweep / fakeout
- relative strength vs BTC/ETH where applicable
- BTC dominance / correlation regime for BTC-led context
- volume anomalies
- reclaim / breakdown states

## Validation note

No TradingView/Pine result in this file is an execution signal. Any idea generated from these labels must be converted into a Freqtrade primitive and pass the project walk-forward/scoring process before challenger consideration.
EOF
  } > "$OUT_FILE"
}

require_file "$FRESHNESS_REPORT"
require_file "$INVENTORY_REPORT"

capture_status="dry-run only; MCP not required and not called"
brief_note="not captured in dry-run"

if [[ "$MODE" == "execute" ]]; then
  if [[ ! -x "$MORNING_CAPTURE" ]]; then
    printf 'Error: capture script missing or not executable: %s\n' "$MORNING_CAPTURE" >&2
    exit 1
  fi
  BRIEF_DATE="$PLAY_DATE" "$MORNING_CAPTURE"
  capture_status="live MCP capture attempted via capture_morning_brief.sh"
  if [[ -f "$BRIEF_FILE" ]]; then
    brief_note="${BT}ai-core/tradepractice/briefs/${PLAY_DATE}.md${BT}"
  else
    brief_note="capture command completed but expected brief file was not found"
  fi
fi

write_note "$capture_status" "$brief_note"

printf 'Wrote %s\n' "${OUT_FILE#$ROOT/}"
if [[ "$MODE" == "dry-run" ]]; then
  printf 'Dry-run complete: MCP was not called. Symbols/timeframes were recorded in %s\n' "${OUT_FILE#$ROOT/}"
fi
