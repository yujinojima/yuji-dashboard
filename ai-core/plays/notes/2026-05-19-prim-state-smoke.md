# Prim × market-state smoke — 2026-05-19

- Play: `ai-core/plays/2026-05-19-market-state-prim-allocation.md`
- Stage: 4 only
- Status: completed as validation-path evidence, **not** a promotion gate.
- Safety: local Binance OHLCV + local Freqtrade backtest only; no network downloads, no secrets printed, no live container reconfiguration.

## Smoke selected

Used the Stage 3 recommended first smoke:

- Strategy: `YujiPivotBreakoutStrategy`
- Candidate prim/proxy: `structural-pivot-breakout` / breakout continuation
- Config: `freqtrade/user_data/config-binance-usdt.json`
- Exchange/data: local Binance `BTC/USDT`, `ETH/USDT`, `SOL/USDT`
- Timeframe: `4h`
- Timerange: `20231222-20240619`
- Market-state labels: `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`

Backtest command run:

```bash
docker compose -f freqtrade/docker-compose.yml run --rm --entrypoint freqtrade freqtrade-champion \
  backtesting \
  --userdir /freqtrade/user_data \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutStrategy \
  --timerange 20231222-20240619 \
  --export trades \
  --cache none
```

Grouping command run:

```bash
python3 ai-core/tradepractice/tools/market_state_backtest_smoke.py \
  --backtest-zip freqtrade/user_data/backtest_results/backtest-result-2026-05-19_08-13-49.zip \
  --state-csv ai-core/plays/outputs/market-state/market-state-binance-4h.csv \
  --strategy YujiPivotBreakoutStrategy \
  --candidate-prim structural-pivot-breakout \
  --timeframe 4h \
  --timerange 20231222-20240619 \
  --out-dir ai-core/plays/outputs/market-state-smoke
```

## Artifacts

- Helper script: `ai-core/tradepractice/tools/market_state_backtest_smoke.py`
- Backtest artifact: `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_08-13-49.zip`
- Grouped CSV: `ai-core/plays/outputs/market-state-smoke/YujiPivotBreakoutStrategy-20231222-20240619-by-market-state.csv`
- Grouped markdown: `ai-core/plays/outputs/market-state-smoke/YujiPivotBreakoutStrategy-20231222-20240619-by-market-state.md`

## Overall Freqtrade result

| Metric | Value |
|---|---:|
| Trades | 28 |
| Total profit % | 1.2459 |
| Profit total abs | 12.458834 USDT |
| CAGR % | 2.5426 |
| Sharpe | 0.7629 |
| Profit factor | 1.7550 |
| Absolute drawdown | 7.415675 USDT |
| Account underwater | 0.73% |
| Trades/month | 4.7347 |

Pair-level result from Freqtrade:

| Pair | Trades | Total profit % | Win % |
|---|---:|---:|---:|
| SOL/USDT | 8 | 0.83 | 87.5 |
| BTC/USDT | 9 | 0.70 | 77.8 |
| ETH/USDT | 11 | -0.28 | 63.6 |
| TOTAL | 28 | 1.25 | 75.0 |

## Grouped by market-state label

The grouped fields are suitable for later prim × state analysis. Grouped `profit_total_pct` in the CSV is the sum of trade `profit_ratio` values inside each bucket, not a replacement for portfolio-level Freqtrade `profit_total` / `final_score`.

### `trend_vs_range`

| Label | Trades | Trade return sum % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| trend_up | 25 | 25.9816 | 13.3604 | 1.5090 | 1.9309 | 4.2274 | 76.00 |
| range | 3 | -0.9903 | 5.1918 | -0.1626 | 0.8093 | 0.5073 | 66.67 |

### `volatility_compression_expansion`

| Label | Trades | Trade return sum % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| normal_vol | 11 | 21.7211 | 4.8766 | 2.6521 | 5.4541 | 1.8601 | 90.91 |
| compression | 11 | 3.0665 | 10.3436 | 0.2600 | 1.1819 | 1.8601 | 63.64 |
| expansion | 5 | -0.9960 | 5.6887 | -0.0953 | 0.9124 | 0.8455 | 60.00 |
| high_vol | 1 | 1.1998 | 0.0000 | 0.0000 | inf | 0.1691 | 100.00 |

### `relative_strength_vs_btc_eth`

| Label | Trades | Trade return sum % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| outperform | 9 | 10.2798 | 7.5447 | 1.1858 | 2.3396 | 1.5219 | 77.78 |
| strong_underperform | 5 | 6.0232 | 5.6805 | 0.7575 | 2.0603 | 0.8455 | 80.00 |
| underperform | 5 | 3.2221 | 5.7965 | 0.3285 | 1.3509 | 0.8455 | 60.00 |
| strong_outperform | 5 | 0.8511 | 5.6887 | 0.1266 | 1.1496 | 0.8455 | 80.00 |
| inline | 4 | 4.6151 | 0.0000 | 0.6250 | 1.9464 | 0.6764 | 75.00 |

### `reclaim_breakdown`

| Label | Trades | Trade return sum % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| none | 23 | 18.0702 | 16.2265 | 1.0212 | 1.5901 | 3.8892 | 73.91 |
| range_high_breakout | 2 | 4.7027 | 0.0000 | 2.8877 | inf | 0.3382 | 100.00 |
| ema50_breakdown | 2 | 1.0184 | 2.4818 | 0.2408 | 1.4104 | 0.3382 | 50.00 |
| ema50_reclaim | 1 | 1.2000 | 0.0000 | 0.0000 | inf | 0.1691 | 100.00 |

### `liquidity_sweep_fakeout_proxy`

| Label | Trades | Trade return sum % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |
|---|---:|---:|---:|---:|---:|---:|---:|
| upside_sweep_reject | 11 | -12.9172 | 16.2265 | -1.0295 | 0.4983 | 1.8601 | 54.55 |
| none | 9 | 14.7185 | 4.8766 | 1.5608 | 3.0002 | 1.5219 | 77.78 |
| upside_breakout | 8 | 23.1900 | 0.0000 | 8.1893 | inf | 1.3528 | 100.00 |

## Interpretation

- The smoke supports the Stage 3 hypothesis enough to continue testing: `YujiPivotBreakoutStrategy` generated nonzero local Binance 4h trades and could be grouped cleanly by deterministic state labels.
- The strongest buckets in this sample were `trend_up`, `normal_vol`, and `upside_breakout`; the weakest obvious bucket was `upside_sweep_reject`.
- This is a small single-window smoke. It is evidence that the grouping path works, not evidence for promotion.

## Limitations

- State labels are assigned at trade open candle only.
- Grouped Sharpe is a trade-level approximation; Freqtrade only reports portfolio-level Sharpe for the whole run.
- Grouped max drawdown is computed on each bucket's trade sequence, not full portfolio equity.
- MFE/MAE are approximated in the CSV from exported trade `max_rate`/`min_rate`; path-level `premature_exit_pct` and `missed_continuation_pct` are marked `not_available` and remain separate from scoring.
- No new `final_score` or promotion rule was created.

## Recommended next move

Have Claude/OpenClaw review this Stage 4 smoke. If accepted, Stage 5 can design the YujiStrategy allocator checkpoint using the existing weighted score layer plus these state labels as context features.
