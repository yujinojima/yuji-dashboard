# TradingView market-context coupling — 2026-05-19

- Play: `ai-core/plays/2026-05-19-historical-data-backfill.md`
- Stage: 4 — TradingView context coupling
- Mode: `dry-run`
- Data inventory: `ai-core/plays/notes/2026-05-19-data-inventory.md`
- Data freshness report: `ai-core/plays/notes/2026-05-19-data-freshness.md`
- Capture status: dry-run only; MCP not required and not called
- Captured brief: not captured in dry-run

## Role boundary

TradingView is used here as a market-state scout and hypothesis generator only. It can label trend/range, volatility, liquidity, relative-strength, volume, and reclaim/breakdown context for the configured Freqtrade pairs. Freqtrade backtests and walk-forward validation remain the final validator before any primitive promotion.

## Dataset context from Stage 3

- Canonical and duplicate/suspect data directories were equivalent by file count, size, and SHA-256 overlap in the freshness report.
- Existing Binance `4h` history for `BTC/USDT`, `ETH/USDT`, and `SOL/USDT` is usable; only stale-tail refresh is recommended before execution review.
- Kraken configured `1h` USD pairs need deeper pre-2026-03-10 history plus stale-tail refresh before high-confidence walk-forward work.

## TradingView request matrix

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
