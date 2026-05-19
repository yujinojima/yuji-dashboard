# Prim × market-state smoke results — Stage 4

This is validation-path evidence only. It is not a promotion gate and does not replace `primitive_scores.csv` / `final_score`.

## Run

- Strategy: `YujiPivotBreakoutStrategy`
- Candidate prim/proxy: `structural-pivot-breakout` / breakout continuation
- Timeframe: `4h`
- Timerange: `20231222-20240619`
- Config: `freqtrade/user_data/config-binance-usdt.json`
- Backtest zip: `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_08-13-49.zip`
- State CSV: `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
- Grouped CSV: `ai-core/plays/outputs/market-state-smoke/YujiPivotBreakoutStrategy-20231222-20240619-by-market-state.csv`
- Data/source: local Binance OHLCV + local Freqtrade exported trades only.

## Overall Freqtrade metrics

| Metric | Value |
|---|---:|
| Trades | 28 |
| Profit total % | 1.2459 |
| Profit total abs | 12.458834 |
| CAGR % | 2.5426 |
| Sharpe | 0.7629 |
| Profit factor | 1.7550 |
| Max drawdown abs | 7.415675 |
| Max underwater % | 0.007271 |
| Trades/month | 4.7347 |

## Grouped summaries

### trend_vs_range

| Label | Trades | Profit % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| trend_up | 25 | 25.9816 | 13.3604 | 1.5090 | 1.9309 | 4.2274 | 76.00 |
| range | 3 | -0.9903 | 5.1918 | -0.1626 | 0.8093 | 0.5073 | 66.67 |

### volatility_compression_expansion

| Label | Trades | Profit % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| normal_vol | 11 | 21.7211 | 4.8766 | 2.6521 | 5.4541 | 1.8601 | 90.91 |
| compression | 11 | 3.0665 | 10.3436 | 0.2600 | 1.1819 | 1.8601 | 63.64 |
| expansion | 5 | -0.9960 | 5.6887 | -0.0953 | 0.9124 | 0.8455 | 60.00 |
| high_vol | 1 | 1.1998 | 0.0000 | 0.0000 | inf | 0.1691 | 100.00 |

### relative_strength_vs_btc_eth

| Label | Trades | Profit % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| outperform | 9 | 10.2798 | 7.5447 | 1.1858 | 2.3396 | 1.5219 | 77.78 |
| strong_underperform | 5 | 6.0232 | 5.6805 | 0.7575 | 2.0603 | 0.8455 | 80.00 |
| underperform | 5 | 3.2221 | 5.7965 | 0.3285 | 1.3509 | 0.8455 | 60.00 |
| strong_outperform | 5 | 0.8511 | 5.6887 | 0.1266 | 1.1496 | 0.8455 | 80.00 |
| inline | 4 | 4.6151 | 0.0000 | 0.6250 | 1.9464 | 0.6764 | 75.00 |

### reclaim_breakdown

| Label | Trades | Profit % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| none | 23 | 18.0702 | 16.2265 | 1.0212 | 1.5901 | 3.8892 | 73.91 |
| range_high_breakout | 2 | 4.7027 | 0.0000 | 2.8877 | inf | 0.3382 | 100.00 |
| ema50_breakdown | 2 | 1.0184 | 2.4818 | 0.2408 | 1.4104 | 0.3382 | 50.00 |
| ema50_reclaim | 1 | 1.2000 | 0.0000 | 0.0000 | inf | 0.1691 | 100.00 |

### liquidity_sweep_fakeout_proxy

| Label | Trades | Profit % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| upside_sweep_reject | 11 | -12.9172 | 16.2265 | -1.0295 | 0.4983 | 1.8601 | 54.55 |
| none | 9 | 14.7185 | 4.8766 | 1.5608 | 3.0002 | 1.5219 | 77.78 |
| upside_breakout | 8 | 23.1900 | 0.0000 | 8.1893 | inf | 1.3528 | 100.00 |

## Limitations

- Grouped Sharpe is a trade-level approximation because Freqtrade reports portfolio-level Sharpe for the whole run, not per market-state bucket.
- Grouped max drawdown is computed on each bucket's trade sequence only; it is not the same as portfolio equity drawdown.
- MFE/MAE are approximated from exported trade `max_rate`/`min_rate` relative to `open_rate`; path-level premature-exit and missed-continuation diagnostics are marked `not_available`.
- State labels are assigned at trade open candle. This smoke does not yet analyze state changes during trade lifetime.
