# Pivot breakout 4h state-performance matrix — Stage 2

Grouped `YujiPivotBreakoutStrategy` exported-trade backtests across eight local Binance 4h walk windows and joined each trade to the deterministic market-state label at trade-open candle.

## Run guardrails

- Data/source: local Binance OHLCV + local Freqtrade exported trades only.
- Backtest runner: throwaway `docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting`; no live container reconfiguration.
- Config: `freqtrade/user_data/config-binance-usdt.json`.
- State CSV: `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`.
- Output CSV: `ai-core/plays/outputs/market-state-performance/pivot-breakout-4h-state-performance.csv`.
- Promotion decision: `none_research_only` for every row; this is evidence for later allocator design, not promotion.

## Windows

| Timerange | Trades | Profit % | Profit factor | Sharpe approx | Bucket DD % | Win % |
|---|---:|---:|---:|---:|---:|---:|
| 20220101-20220630 | 8 | 14.2052 | inf | 5.0372 | 0.0000 | 100.00 |
| 20220630-20221227 | 11 | -8.2237 | 0.6385 | -0.6531 | 15.1283 | 63.64 |
| 20221227-20230625 | 28 | 12.3817 | 1.3213 | 0.6433 | 18.2592 | 64.29 |
| 20230625-20231222 | 31 | 14.3101 | 1.3898 | 0.7532 | 11.0481 | 74.19 |
| 20231222-20240619 | 28 | 24.9913 | 1.7550 | 1.3583 | 14.4292 | 75.00 |
| 20240619-20241216 | 25 | 11.7441 | 1.3421 | 0.6440 | 13.2137 | 64.00 |
| 20241216-20250614 | 17 | 4.8510 | 1.1706 | 0.2791 | 11.0525 | 70.59 |
| 20250614-20251211 | 20 | 9.3658 | 1.3616 | 0.6461 | 11.0049 | 65.00 |

## Aggregated ALL_WINDOWS / ALL pairs by state dimension

### trend_vs_range

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| trend_up | 137 | 73.9192 | 0.5396 | 19.8635 | 1.7601 | 1.4128 | 2.9871 | 70.80 | false |
| range | 31 | 9.7063 | 0.3131 | 13.0676 | 0.5177 | 1.2385 | 0.6759 | 67.74 | false |

### volatility_compression_expansion

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| normal_vol | 92 | 94.3385 | 1.0254 | 16.0254 | 3.0398 | 2.0711 | 2.0059 | 76.09 | false |
| compression | 40 | -3.9468 | -0.0987 | 21.9388 | -0.1963 | 0.9316 | 0.8721 | 65.00 | false |
| expansion | 26 | -17.4263 | -0.6702 | 30.0773 | -0.7688 | 0.7216 | 0.5669 | 53.85 | false |
| high_vol | 10 | 10.6601 | 1.0660 | 5.6851 | 0.8510 | 1.9376 | 0.2180 | 80.00 | false |

### relative_strength_vs_btc_eth

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| strong_outperform | 53 | 7.6731 | 0.1448 | 32.1980 | 0.2800 | 1.0919 | 1.1556 | 67.92 | false |
| inline | 39 | 34.4772 | 0.8840 | 8.8247 | 1.8229 | 2.0203 | 0.8503 | 79.49 | false |
| outperform | 39 | 29.8392 | 0.7651 | 11.8413 | 1.2837 | 1.6012 | 0.8503 | 66.67 | false |
| strong_underperform | 21 | 20.8067 | 0.9908 | 6.2263 | 1.4313 | 1.9691 | 0.4579 | 76.19 | false |
| underperform | 16 | -9.1706 | -0.5732 | 15.7647 | -0.6213 | 0.7081 | 0.3489 | 56.25 | false |

### reclaim_breakdown

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| none | 159 | 60.6481 | 0.3814 | 23.8474 | 1.3531 | 1.2791 | 3.4667 | 69.18 | false |
| range_high_breakout | 4 | 13.8839 | 3.4710 | 0.0000 | 2.5075 | inf | 0.0872 | 100.00 | true |
| ema50_breakdown | 4 | 7.8935 | 1.9734 | 2.4818 | 1.4376 | 4.1805 | 0.0872 | 75.00 | true |
| ema50_reclaim | 1 | 1.2000 | 1.2000 | 0.0000 | 0.0000 | inf | 0.0218 | 100.00 | true |

### liquidity_sweep_fakeout_proxy

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| none | 70 | -20.5030 | -0.2929 | 32.2607 | -0.6529 | 0.8384 | 1.5262 | 61.43 | false |
| upside_sweep_reject | 59 | 21.2938 | 0.3609 | 19.6472 | 0.8376 | 1.2977 | 1.2864 | 69.49 | false |
| upside_breakout | 39 | 82.8347 | 2.1240 | 5.6867 | 4.5186 | 4.8698 | 0.8503 | 87.18 | false |

## Low-n and approximation notes

- Low-n threshold: `< 10` trades. Low-n rows in CSV: 864 / 943.
- Low-n rows are retained and flagged instead of deleted, so later stages can decide confidence/eligibility explicitly.
- `monthly_geo_return_pct`, `max_dd_pct`, `sharpe`, and `profit_factor` are bucket-level trade-sequence approximations, not Freqtrade portfolio equity metrics.
- `mfe_pct`, `mae_pct`, and `mfe_capture_pct` are approximated from exported `min_rate`/`max_rate` vs `open_rate`.
- `premature_exit_pct`, `missed_continuation_pct`, and `force_exit_refine` are explicit `not_available` markers because grouped Freqtrade exports do not contain enough path/continuation diagnostics.

## Pros, current direction, recommended next move

- Pros: the matrix now preserves pair/window/state granularity and score-builder-compatible fields while keeping unavailable exit diagnostics separate from scoring.
- Current direction: use this as Stage 2 evidence only; do not promote or live/paper trade from it.
- Recommended next move after review: Stage 3 should run one local 1h grouped smoke, preferring `YujiSwarmStrategy` and falling back only if execution/no-trade evidence blocks it.
