# Pivot gate baseline vs annotation-only — Stage 3

- Play: `ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md`
- Stage: 3 — Run baseline and annotation-only comparison
- Status: complete
- Scope: research-only local Freqtrade backtests for `YujiPivotBreakoutStrategy` / `4h` / Binance `BTC/USDT`, `ETH/USDT`, `SOL/USDT`

## Safety boundary

Only the allowed throwaway backtest runner was used:

```bash
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting
```

No paper/live trading was started. No active bot configs were swapped. No exchange/API keys were used. No network backfills/downloads were run.

Local annotation artifacts were staged as local file copies for container visibility:

```text
freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv
freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv
```

Sources:

```text
ai-core/plays/outputs/market-state/market-state-binance-4h.csv
ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv
```

## Commands

Baseline command shape per window:

```bash
YUJI_PIVOT_GATE_MODE=off \
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutStrategy \
  --timeframe 4h \
  --timerange <WINDOW> \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades \
  --backtest-directory /freqtrade/user_data/backtest_results/pivot-gate-stage3
```

Annotation-only command shape per window:

```bash
YUJI_PIVOT_GATE_MODE=annotation_only \
YUJI_PIVOT_GATE_BACKTEST_ONLY=1 \
YUJI_PIVOT_GATE_STATE_CSV=/freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv \
YUJI_PIVOT_GATE_PROXY_CSV=/freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv \
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutBacktestGateStrategy \
  --timeframe 4h \
  --timerange <WINDOW> \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades \
  --backtest-directory /freqtrade/user_data/backtest_results/pivot-gate-stage3
```

Selected windows:

```text
20220213-20220630
20220630-20221227
20221227-20230625
20230625-20231222
20231222-20240619
20240619-20241216
20241216-20250614
20250614-20251211
```

## Freqtrade-native metrics by window

| Window | Variant | Trades | Win % | Profit USDT | Profit % | PF | Max DD % | Sharpe |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 20220213-20220630 | baseline | 8 | 100.0 | 7.093 | 0.709 | n/a (no losses) | 0.000 | 1.996 |
| 20220213-20220630 | annotation_only | 8 | 100.0 | 7.093 | 0.709 | n/a (no losses) | 0.000 | 1.996 |
| 20220630-20221227 | baseline | 11 | 63.6 | -4.116 | -0.412 | 0.638 | 0.782 | -0.230 |
| 20220630-20221227 | annotation_only | 11 | 63.6 | -4.116 | -0.412 | 0.638 | 0.782 | -0.230 |
| 20221227-20230625 | baseline | 28 | 64.3 | 6.175 | 0.617 | 1.320 | 0.960 | 0.360 |
| 20221227-20230625 | annotation_only | 28 | 64.3 | 6.175 | 0.617 | 1.320 | 0.960 | 0.360 |
| 20230625-20231222 | baseline | 31 | 74.2 | 7.144 | 0.714 | 1.389 | 0.568 | 0.444 |
| 20230625-20231222 | annotation_only | 31 | 74.2 | 7.144 | 0.714 | 1.389 | 0.568 | 0.444 |
| 20231222-20240619 | baseline | 28 | 75.0 | 12.459 | 1.246 | 1.755 | 0.727 | 0.763 |
| 20231222-20240619 | annotation_only | 28 | 75.0 | 12.459 | 1.246 | 1.755 | 0.727 | 0.763 |
| 20240619-20241216 | baseline | 25 | 64.0 | 5.841 | 0.584 | 1.342 | 0.685 | 0.341 |
| 20240619-20241216 | annotation_only | 25 | 64.0 | 5.841 | 0.584 | 1.342 | 0.685 | 0.341 |
| 20241216-20250614 | baseline | 17 | 70.6 | 2.448 | 0.245 | 1.173 | 0.699 | 0.124 |
| 20241216-20250614 | annotation_only | 17 | 70.6 | 2.448 | 0.245 | 1.173 | 0.699 | 0.124 |
| 20250614-20251211 | baseline | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 |
| 20250614-20251211 | annotation_only | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 |

## Aggregate comparison across selected windows

These aggregates are computed from the Freqtrade-native exported trades for the eight selected windows. Profit USDT is summed across reset-wallet window runs; PF is recomputed from exported trade gross profit/loss.

| Variant | Trades | Wins | Draws | Losses | Win % | Profit USDT | PF | Max window DD % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| baseline | 168 | 118 | 0 | 50 | 70.24 | 41.800 | 1.381 | 0.960 |
| annotation_only | 168 | 118 | 0 | 50 | 70.24 | 41.800 | 1.381 | 0.960 |

## Parity check

Result: **pass**.

For every selected window, baseline and annotation-only exported trade signatures were identical:

```text
(pair, open_date, close_date, open_rate, close_rate, exit_reason, profit_ratio)
```

Per-window parity:

| Window | Baseline trades | Annotation trades | Trade signatures identical |
|---|---:|---:|---|
| 20220213-20220630 | 8 | 8 | yes |
| 20220630-20221227 | 11 | 11 | yes |
| 20221227-20230625 | 28 | 28 | yes |
| 20230625-20231222 | 31 | 31 | yes |
| 20231222-20240619 | 28 | 28 | yes |
| 20240619-20241216 | 25 | 25 | yes |
| 20241216-20250614 | 17 | 17 | yes |
| 20250614-20251211 | 20 | 20 | yes |

Interpretation:

- Annotation-only did **not** materially change entries, exits, profits, drawdown, or trade count.
- This clears the Stage 3 parity gate for moving to gated variants in a later stage.
- The Freqtrade-native exported `enter_tag` values remained blank in annotation-only exports, even though metrics/trades were unchanged. Do not rely on native `enter_tag` exports alone for Stage 4 attribution unless this is improved or attribution is computed from exported trade timestamps joined back to local gate artifacts.

## Additional full-range sanity run

A full local-range sanity run was also executed before the split-window runs:

```text
2022-02-13 08:00:00 -> 2026-04-21 04:00:00
```

Both variants matched exactly:

| Variant | Trades | Wins | Losses | Win % | Profit USDT | Total profit % | PF | Max DD % | Sharpe | Sortino |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| baseline | 171 | 120 | 51 | 70.2 | 43.270 | 4.33 | 1.389 | 1.20 | 0.306 | 0.679 |
| annotation_only | 171 | 120 | 51 | 70.2 | 43.270 | 4.33 | 1.389 | 1.20 | 0.306 | 0.679 |

The split-window set remains the Stage 3 acceptance evidence because it matches the allocator replay window set.

## Artifacts

Freqtrade-native split-window exports:

```text
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-25-51.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-25-54.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-25-57.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-00.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-03.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-07.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-10.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-13.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-17.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-20.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-23.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-26.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-30.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-33.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-36.zip
freqtrade/user_data/backtest_results/pivot-gate-stage3/backtest-result-2026-05-20_12-26-39.zip
```

Logs:

```text
freqtrade/user_data/backtest_results/pivot-gate-stage3/logs/
```

## Acceptance mapping

- Baseline metrics reported from Freqtrade-native outputs: yes.
- Annotation-only metrics reported from Freqtrade-native outputs: yes.
- Annotation-only did not materially change entries/results: yes, exact trade-signature parity across all selected windows.
- No paper/live/active bot changes: yes.
