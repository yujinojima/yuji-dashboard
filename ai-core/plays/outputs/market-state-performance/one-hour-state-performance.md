# One-hour state-performance grouped smoke — Stage 3

Preferred strategy `YujiSwarmStrategy` was run over the common local Binance BTC/ETH/SOL 1h window and grouped by deterministic 1h market-state labels. No fallback was needed because the preferred strategy produced closed trades.

## Run guardrails

- Data/source: local Binance OHLCV + local Freqtrade exported trades only.
- Backtest runner: throwaway `docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting`; no live container reconfiguration.
- Config: `freqtrade/user_data/config-binance-usdt.json`.
- Strategy: `YujiSwarmStrategy`.
- Candidate prim/proxy: `ema-pullback-dynamic-support+mtf-momentum-alignment`.
- Timerange: `20250101-20260409`.
- Backtest zip: `freqtrade/user_data/backtest_results/backtest-result-2026-05-20_02-45-31.zip`.
- State CSV: `ai-core/plays/outputs/market-state/market-state-binance-1h.csv`.
- Output CSV: `ai-core/plays/outputs/market-state-performance/one-hour-state-performance.csv`.
- Promotion decision: `none_research_only` for every row.

## Overall exported-trade summary

| Metric | Value |
|---|---:|
| Trades | 37 |
| Profit % | 9.1198 |
| Profit abs | 4.554385 |
| Profit factor | 1.2992 |
| Sharpe approx | 0.7087 |
| Bucket DD % | 10.8658 |
| Win % | 72.97 |

## ALL pairs by state dimension

### trend_vs_range

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| trend_up | 28 | 18.7770 | 0.6706 | 10.8658 | 1.9407 | 2.2928 | 1.8407 | 82.14 | false |
| range | 9 | -9.6572 | -1.0730 | 9.2523 | -1.3487 | 0.3948 | 0.5917 | 44.44 | true |

### volatility_compression_expansion

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| normal_vol | 21 | 17.1696 | 0.8176 | 3.1938 | 2.3868 | 3.1106 | 1.3805 | 85.71 | false |
| expansion | 13 | -12.3464 | -0.9497 | 11.8012 | -1.3500 | 0.4475 | 0.8546 | 46.15 | false |
| high_vol | 2 | 3.2966 | 1.6483 | 0.0000 | 6.6307 | inf | 0.1315 | 100.00 | true |
| compression | 1 | 1.0000 | 1.0000 | 0.0000 | 0.0000 | inf | 0.0657 | 100.00 | true |

### relative_strength_vs_btc_eth

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| outperform | 16 | 7.1916 | 0.4495 | 7.9281 | 0.9100 | 1.6345 | 1.0518 | 75.00 | false |
| underperform | 10 | -5.6982 | -0.5698 | 5.5303 | -0.8180 | 0.5538 | 0.6574 | 60.00 | false |
| inline | 6 | 3.8149 | 0.6358 | 3.1882 | 0.8810 | 2.1966 | 0.3944 | 83.33 | true |
| strong_underperform | 4 | -0.1905 | -0.0476 | 3.1906 | -0.0525 | 0.9403 | 0.2630 | 75.00 | true |
| strong_outperform | 1 | 4.0020 | 4.0020 | 0.0000 | 0.0000 | inf | 0.0657 | 100.00 | true |

### reclaim_breakdown

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| none | 32 | 10.8039 | 0.3376 | 10.8658 | 0.9272 | 1.4483 | 2.1037 | 75.00 | false |
| range_high_breakout | 3 | 4.6983 | 1.5661 | 0.0000 | 5.6472 | inf | 0.1972 | 100.00 | true |
| ema50_breakdown | 2 | -6.3824 | -3.1912 | 3.1938 | -1744.7675 | 0.0000 | 0.1315 | 0.00 | true |

### liquidity_sweep_fakeout_proxy

| Label | Trades | Profit % | Avg PnL % | DD % | Sharpe approx | Profit factor | Trades/month | Win % | Low-n |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| none | 28 | -6.8769 | -0.2456 | 14.7970 | -0.6022 | 0.7744 | 1.8407 | 64.29 | false |
| upside_sweep_reject | 5 | 7.2964 | 1.4593 | 0.0000 | 7.1801 | inf | 0.3287 | 100.00 | true |
| upside_breakout | 4 | 8.7004 | 2.1751 | 0.0000 | 3.8367 | inf | 0.2630 | 100.00 | true |

## Low-n and approximation notes

- Low-n threshold: `< 10` trades. Low-n rows in CSV: 95 / 108.
- Low-n rows are retained and flagged instead of deleted, so later stages can decide confidence/eligibility explicitly.
- `monthly_geo_return_pct`, `max_dd_pct`, `sharpe`, and `profit_factor` are bucket-level trade-sequence approximations, not Freqtrade portfolio equity metrics.
- `mfe_pct`, `mae_pct`, and `mfe_capture_pct` are approximated from exported `min_rate`/`max_rate` vs `open_rate`.
- `premature_exit_pct`, `missed_continuation_pct`, and `force_exit_refine` are explicit `not_available` markers because grouped Freqtrade exports do not contain enough path/continuation diagnostics.

## Pros, current direction, recommended next move

- Pros: Stage 3 now adds 1h evidence without changing thresholds or falling back unnecessarily; it preserves score-builder-compatible fields and explicit diagnostic gaps.
- Current direction: use this as grouped research evidence only; do not promote or live/paper trade from it.
- Recommended next move after review: Stage 4 can consolidate this 1h matrix with the Stage 2 pivot-breakout matrix into `prim-state-performance.csv`.
