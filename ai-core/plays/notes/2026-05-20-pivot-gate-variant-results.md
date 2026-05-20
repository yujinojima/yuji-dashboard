# Pivot gate variant results — Stage 4 fixed rerun

- Play: `ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md`
- Stage: 4 — Run gated variants
- Status: complete after no-op fix rerun
- Scope: research-only local Freqtrade backtests for `YujiPivotBreakoutStrategy` / `4h` / Binance `BTC/USDT`, `ETH/USDT`, `SOL/USDT`

## Safety boundary

Only the allowed throwaway backtest runner was used:

```bash
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting
```

For non-off wrapper modes, environment variables were passed into the one-shot container with `docker compose run -e ...`; no compose file, active bot config, live service, dry-run bot, exchange key, API, backfill, network download, or trading/container lifecycle change was used.

Local-only staged artifacts used by the wrapper:

```text
freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv
freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv
```

Sources:

```text
ai-core/plays/outputs/market-state/market-state-binance-4h.csv
ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv
```

## No-op root cause and fix

Two no-op paths were checked.

1. **Confirmed root cause — env vars were not reaching the Freqtrade container.**
   - `YUJI_PIVOT_GATE_MODE=annotation_only docker compose run --rm --entrypoint env freqtrade-champion` produced no `YUJI_PIVOT_GATE_*` variables inside the container.
   - `docker compose run --rm -e YUJI_PIVOT_GATE_MODE --entrypoint env freqtrade-champion` did pass the variable.
   - The original Stage 3/4 command shape placed env vars before `docker compose run`, so the wrapper defaulted to `off` inside the container.

2. **Defensive implementation fix — artifact merge precedence is now explicit.**
   - `freqtrade/user_data/strategies/YujiPivotBacktestGateStrategy.py` now drops stale/default `pivot_gate_*` columns before merging local artifacts.
   - It uses unsuffixed artifact columns as source of truth and raises if a merge creates suffixed gate columns that could mask joined values.
   - Default mode remains `off`; non-off modes still require `YUJI_PIVOT_GATE_BACKTEST_ONLY=1` and refuse live/dry-run modes.

## Smoke proof

A small smoke rerun on `20220630-20221227` proved non-off mode was active:

```bash
docker compose run --rm \
  -e YUJI_PIVOT_GATE_MODE=state_block_only \
  -e YUJI_PIVOT_GATE_BACKTEST_ONLY=1 \
  -e YUJI_PIVOT_GATE_STATE_CSV=/freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv \
  -e YUJI_PIVOT_GATE_PROXY_CSV=/freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv \
  --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutBacktestGateStrategy \
  --timeframe 4h \
  --timerange 20220630-20221227 \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades
```

Smoke result: baseline had `11` trades; `state_block_only` had `10` trades and exported non-empty `enter_tag` gate annotations. At least one entry was actually blocked.

## Stage 3 parity rerun

Because implementation changed, baseline and annotation-only were rerun across the same eight windows. Result: **pass** — annotation-only remains exact trade-signature parity with baseline.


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

## Stage 4 command methodology

Baseline/annotation and both gated variants used the same eight windows:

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

Non-off command shape used `docker compose run -e` pass-through, e.g.:

```bash
docker compose run --rm \
  -e YUJI_PIVOT_GATE_MODE=<annotation_only|state_block_only|state_block_plus_proxy_danger> \
  -e YUJI_PIVOT_GATE_BACKTEST_ONLY=1 \
  -e YUJI_PIVOT_GATE_STATE_CSV=/freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv \
  -e YUJI_PIVOT_GATE_PROXY_CSV=/freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv \
  --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutBacktestGateStrategy \
  --timeframe 4h \
  --timerange <WINDOW> \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades
```

## Freqtrade-native variant metrics

| Window | Variant | Trades | Win % | Profit USDT | Profit % | PF | Max DD % | Sharpe | Δ trades | Δ profit USDT |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20220213-20220630 | baseline | 8 | 100.0 | 7.093 | 0.709 | 0.000 | 0.000 | 1.996 | +0 | +0.000 |
| 20220213-20220630 | annotation_only | 8 | 100.0 | 7.093 | 0.709 | 0.000 | 0.000 | 1.996 | +0 | +0.000 |
| 20220213-20220630 | state_block_only | 5 | 100.0 | 4.146 | 0.415 | 0.000 | 0.000 | 1.265 | -3 | -2.948 |
| 20220213-20220630 | state_block_plus_proxy_danger | 5 | 100.0 | 4.146 | 0.415 | 0.000 | 0.000 | 1.265 | -3 | -2.948 |
| 20220630-20221227 | baseline | 11 | 63.6 | -4.116 | -0.412 | 0.638 | 0.782 | -0.230 | +0 | +0.000 |
| 20220630-20221227 | annotation_only | 11 | 63.6 | -4.116 | -0.412 | 0.638 | 0.782 | -0.230 | +0 | +0.000 |
| 20220630-20221227 | state_block_only | 10 | 60.0 | -4.716 | -0.472 | 0.585 | 0.842 | -0.255 | -1 | -0.601 |
| 20220630-20221227 | state_block_plus_proxy_danger | 9 | 66.7 | -1.874 | -0.187 | 0.780 | 0.558 | -0.105 | -2 | +2.242 |
| 20221227-20230625 | baseline | 28 | 64.3 | 6.175 | 0.617 | 1.320 | 0.960 | 0.360 | +0 | +0.000 |
| 20221227-20230625 | annotation_only | 28 | 64.3 | 6.175 | 0.617 | 1.320 | 0.960 | 0.360 | +0 | +0.000 |
| 20221227-20230625 | state_block_only | 23 | 60.9 | 4.489 | 0.449 | 1.276 | 0.747 | 0.260 | -5 | -1.685 |
| 20221227-20230625 | state_block_plus_proxy_danger | 23 | 60.9 | 4.489 | 0.449 | 1.276 | 0.747 | 0.260 | -5 | -1.685 |
| 20230625-20231222 | baseline | 31 | 74.2 | 7.144 | 0.714 | 1.389 | 0.568 | 0.444 | +0 | +0.000 |
| 20230625-20231222 | annotation_only | 31 | 74.2 | 7.144 | 0.714 | 1.389 | 0.568 | 0.444 | +0 | +0.000 |
| 20230625-20231222 | state_block_only | 29 | 75.9 | 4.827 | 0.483 | 1.290 | 0.568 | 0.325 | -2 | -2.317 |
| 20230625-20231222 | state_block_plus_proxy_danger | 29 | 75.9 | 4.827 | 0.483 | 1.290 | 0.568 | 0.325 | -2 | -2.317 |
| 20231222-20240619 | baseline | 28 | 75.0 | 12.459 | 1.246 | 1.755 | 0.727 | 0.763 | +0 | +0.000 |
| 20231222-20240619 | annotation_only | 28 | 75.0 | 12.459 | 1.246 | 1.755 | 0.727 | 0.763 | +0 | +0.000 |
| 20231222-20240619 | state_block_only | 19 | 78.9 | 10.330 | 1.033 | 2.137 | 0.452 | 0.698 | -9 | -2.129 |
| 20231222-20240619 | state_block_plus_proxy_danger | 19 | 78.9 | 10.330 | 1.033 | 2.137 | 0.452 | 0.698 | -9 | -2.129 |
| 20240619-20241216 | baseline | 25 | 64.0 | 5.841 | 0.584 | 1.342 | 0.685 | 0.341 | +0 | +0.000 |
| 20240619-20241216 | annotation_only | 25 | 64.0 | 5.841 | 0.584 | 1.342 | 0.685 | 0.341 | +0 | +0.000 |
| 20240619-20241216 | state_block_only | 24 | 66.7 | 6.744 | 0.674 | 1.417 | 0.595 | 0.389 | -1 | +0.903 |
| 20240619-20241216 | state_block_plus_proxy_danger | 24 | 66.7 | 6.744 | 0.674 | 1.417 | 0.595 | 0.389 | -1 | +0.903 |
| 20241216-20250614 | baseline | 17 | 70.6 | 2.448 | 0.245 | 1.173 | 0.699 | 0.124 | +0 | +0.000 |
| 20241216-20250614 | annotation_only | 17 | 70.6 | 2.448 | 0.245 | 1.173 | 0.699 | 0.124 | +0 | +0.000 |
| 20241216-20250614 | state_block_only | 15 | 66.7 | 0.098 | 0.010 | 1.007 | 0.699 | 0.005 | -2 | -2.351 |
| 20241216-20250614 | state_block_plus_proxy_danger | 15 | 66.7 | 0.098 | 0.010 | 1.007 | 0.699 | 0.005 | -2 | -2.351 |
| 20250614-20251211 | baseline | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 | +0 | +0.000 |
| 20250614-20251211 | annotation_only | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 | +0 | +0.000 |
| 20250614-20251211 | state_block_only | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 | +0 | +0.000 |
| 20250614-20251211 | state_block_plus_proxy_danger | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 | +0 | +0.000 |

## Aggregate comparison

Aggregates are computed from Freqtrade-native exported trades across the eight reset-wallet windows. PF is recomputed from exported trade gross profit/loss.

| Variant | Trades | Wins | Draws | Losses | Win % | Profit USDT | PF | Max window DD % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| baseline | 168 | 118 | 0 | 50 | 70.24 | 41.800 | 1.381 | 0.960 |
| annotation_only | 168 | 118 | 0 | 50 | 70.24 | 41.800 | 1.381 | 0.960 |
| state_block_only | 145 | 101 | 0 | 44 | 69.66 | 30.673 | 1.318 | 0.842 |
| state_block_plus_proxy_danger | 144 | 101 | 0 | 43 | 70.14 | 33.515 | 1.358 | 0.747 |

## Rejected-winner / avoided-loser attribution

Attribution below is computed by diffing baseline exported trade signatures against each active gated variant after actual Freqtrade execution. Because the gate can alter later available slots under `max_open_trades`, this is realized trade-set attribution, not just static candle-label counting.

| Gate | Rejected trades | Avoided losers | Rejected winners | Avoided loss USDT | Rejected profit USDT | Net attribution USDT | Net attribution % sum |
|---|---:|---:|---:|---:|---:|---:|---:|
| state_block_only | 25 | 7 | 18 | 14.448 | 24.762 | -10.314 | -20.693 |
| state_block_plus_proxy_danger | 26 | 8 | 18 | 17.290 | 24.762 | -7.472 | -15.005 |

Interpretation:

- The fixed gate is no longer a no-op: `state_block_only` removed `23` trades vs baseline; `state_block_plus_proxy_danger` removed `24` trades vs baseline.
- Both active variants reduced max window drawdown, but also reduced aggregate profit.
- `state_block_plus_proxy_danger` was slightly better than state-only in this rerun (`33.515 USDT`, PF `1.358`) but still below baseline (`41.800 USDT`, PF `1.381`).
- The realized attribution is negative: the gate rejected more winner profit than loser loss across these eight windows.

### Attribution by window

| Window | Gate | Rejected | Rejected trade PnL USDT | Rejected trade PnL % sum | Avoided losers | Rejected winners |
|---|---|---:|---:|---:|---:|---:|
| 20220213-20220630 | state_block_only | 3 | 2.948 | 5.902 | 0 | 3 |
| 20220630-20221227 | state_block_only | 1 | 0.601 | 1.200 | 0 | 1 |
| 20221227-20230625 | state_block_only | 6 | 0.273 | 0.576 | 2 | 4 |
| 20230625-20231222 | state_block_only | 3 | 2.916 | 5.827 | 1 | 2 |
| 20231222-20240619 | state_block_only | 9 | 2.129 | 4.292 | 3 | 6 |
| 20240619-20241216 | state_block_only | 1 | -0.903 | -1.806 | 1 | 0 |
| 20241216-20250614 | state_block_only | 2 | 2.351 | 4.702 | 0 | 2 |
| 20250614-20251211 | state_block_only | 0 | 0.000 | 0.000 | 0 | 0 |
| 20220213-20220630 | state_block_plus_proxy_danger | 3 | 2.948 | 5.902 | 0 | 3 |
| 20220630-20221227 | state_block_plus_proxy_danger | 2 | -2.242 | -4.488 | 1 | 1 |
| 20221227-20230625 | state_block_plus_proxy_danger | 6 | 0.273 | 0.576 | 2 | 4 |
| 20230625-20231222 | state_block_plus_proxy_danger | 3 | 2.916 | 5.827 | 1 | 2 |
| 20231222-20240619 | state_block_plus_proxy_danger | 9 | 2.129 | 4.292 | 3 | 6 |
| 20240619-20241216 | state_block_plus_proxy_danger | 1 | -0.903 | -1.806 | 1 | 0 |
| 20241216-20250614 | state_block_plus_proxy_danger | 2 | 2.351 | 4.702 | 0 | 2 |
| 20250614-20251211 | state_block_plus_proxy_danger | 0 | 0.000 | 0.000 | 0 | 0 |

## Monthly distribution

| Month | Baseline trades / USDT | State-only trades / USDT | State+proxy trades / USDT |
|---|---:|---:|---:|
| 2022-02 | 1 / 0.597 | 0 / 0.000 | 0 / 0.000 |
| 2022-03 | 6 / 5.897 | 4 / 3.546 | 4 / 3.546 |
| 2022-04 | 1 / 0.600 | 1 / 0.600 | 1 / 0.600 |
| 2022-07 | 2 / -1.696 | 2 / -1.696 | 2 / -1.696 |
| 2022-08 | 5 / 0.707 | 4 / 0.106 | 4 / 0.106 |
| 2022-11 | 4 / -3.126 | 4 / -3.126 | 3 / -0.284 |
| 2023-01 | 4 / 9.761 | 3 / 7.945 | 3 / 7.945 |
| 2023-02 | 7 / -0.534 | 6 / 2.311 | 6 / 2.311 |
| 2023-03 | 5 / -4.081 | 5 / -4.081 | 5 / -4.081 |
| 2023-04 | 9 / 3.422 | 7 / 1.123 | 7 / 1.123 |
| 2023-05 | 3 / -2.393 | 2 / -2.809 | 2 / -2.809 |
| 2023-06 | 1 / 0.598 | 1 / 0.598 | 1 / 0.598 |
| 2023-07 | 7 / 2.783 | 6 / -1.223 | 6 / -1.223 |
| 2023-08 | 1 / 1.751 | 1 / 1.751 | 1 / 1.751 |
| 2023-10 | 3 / -3.921 | 3 / -3.921 | 3 / -3.921 |
| 2023-11 | 11 / 2.324 | 11 / 2.324 | 11 / 2.324 |
| 2023-12 | 10 / 4.806 | 9 / 6.495 | 9 / 6.495 |
| 2024-01 | 5 / 3.158 | 4 / 1.414 | 4 / 1.414 |
| 2024-02 | 5 / 4.289 | 4 / 7.131 | 4 / 7.131 |
| 2024-03 | 8 / 11.230 | 4 / 5.179 | 4 / 5.179 |
| 2024-04 | 2 / -1.988 | 2 / -1.988 | 2 / -1.988 |
| 2024-05 | 3 / -3.115 | 2 / -1.367 | 2 / -1.367 |
| 2024-06 | 3 / -2.313 | 1 / -1.236 | 1 / -1.236 |
| 2024-07 | 4 / -2.173 | 4 / -2.173 | 4 / -2.173 |
| 2024-09 | 3 / -0.915 | 2 / -0.013 | 2 / -0.013 |
| 2024-10 | 7 / -0.690 | 7 / -0.690 | 7 / -0.690 |
| 2024-11 | 7 / 9.395 | 7 / 9.395 | 7 / 9.395 |
| 2024-12 | 5 / -2.616 | 5 / -2.616 | 5 / -2.616 |
| 2025-01 | 3 / -4.145 | 3 / -4.145 | 3 / -4.145 |
| 2025-04 | 2 / 2.354 | 1 / 0.601 | 1 / 0.601 |
| 2025-05 | 9 / 5.078 | 9 / 5.078 | 9 / 5.078 |
| 2025-06 | 3 / 0.609 | 2 / 0.011 | 2 / 0.011 |
| 2025-07 | 7 / 3.466 | 7 / 3.466 | 7 / 3.466 |
| 2025-08 | 7 / 2.389 | 7 / 2.389 | 7 / 2.389 |
| 2025-09 | 4 / -0.864 | 4 / -0.864 | 4 / -0.864 |
| 2025-10 | 1 / 1.159 | 1 / 1.159 | 1 / 1.159 |

## Artifacts

Parsed summary artifacts:

```text
ai-core/plays/outputs/backtest-gate/pivot-breakout-state-orderflow/2026-05-20-fixed/manifest.csv
ai-core/plays/outputs/backtest-gate/pivot-breakout-state-orderflow/2026-05-20-fixed/window-summary.csv
ai-core/plays/outputs/backtest-gate/pivot-breakout-state-orderflow/2026-05-20-fixed/aggregate-summary.csv
ai-core/plays/outputs/backtest-gate/pivot-breakout-state-orderflow/2026-05-20-fixed/attribution.csv
```

Freqtrade-native exports used for the fixed rerun:

```text
baseline|20220213-20220630|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-16-44.zip
annotation_only|20220213-20220630|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-16-51.zip
baseline|20220630-20221227|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-16-54.zip
annotation_only|20220630-20221227|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-01.zip
baseline|20221227-20230625|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-04.zip
annotation_only|20221227-20230625|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-11.zip
baseline|20230625-20231222|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-15.zip
annotation_only|20230625-20231222|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-22.zip
baseline|20231222-20240619|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-25.zip
annotation_only|20231222-20240619|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-32.zip
baseline|20240619-20241216|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-35.zip
annotation_only|20240619-20241216|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-43.zip
baseline|20241216-20250614|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-46.zip
annotation_only|20241216-20250614|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-53.zip
baseline|20250614-20251211|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-17-56.zip
annotation_only|20250614-20251211|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-03.zip
state_block_only|20220213-20220630|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-10.zip
state_block_plus_proxy_danger|20220213-20220630|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-17.zip
state_block_only|20220630-20221227|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-24.zip
state_block_plus_proxy_danger|20220630-20221227|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-31.zip
state_block_only|20221227-20230625|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-38.zip
state_block_plus_proxy_danger|20221227-20230625|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-45.zip
state_block_only|20230625-20231222|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-52.zip
state_block_plus_proxy_danger|20230625-20231222|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-18-59.zip
state_block_only|20231222-20240619|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-19-06.zip
state_block_plus_proxy_danger|20231222-20240619|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-19-13.zip
state_block_only|20240619-20241216|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-19-20.zip
state_block_plus_proxy_danger|20240619-20241216|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-19-27.zip
state_block_only|20241216-20250614|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-19-34.zip
state_block_plus_proxy_danger|20241216-20250614|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-19-41.zip
state_block_only|20250614-20251211|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-19-48.zip
state_block_plus_proxy_danger|20250614-20251211|freqtrade/user_data/backtest_results/backtest-result-2026-05-20_13-19-55.zip
```

## Gate-result verdict

Valid fixed Stage 4 evidence is now available. The gate activated correctly and blocked entries, but the tested v0 state/orderflow gates did **not** improve aggregate Freqtrade-native performance across the eight selected windows.

- Baseline: `168` trades, `41.800 USDT`, PF `1.381`, max window DD `0.960%`.
- State-only: `145` trades, `30.673 USDT`, PF `1.318`, max window DD `0.842%`.
- State + proxy danger: `144` trades, `33.515 USDT`, PF `1.358`, max window DD `0.747%`.

The drawdown reduction is real, but it comes at too much profit/PF cost in this v0 rule set. Do not treat this as promotion evidence for paper/live trading.

## Acceptance mapping

- Identified no-op cause: yes — env vars were not propagated into `docker compose run` without `-e`.
- Checked merge/column precedence: yes — wrapper patched defensively to prevent masked artifact columns.
- Preserved safe defaults/backtest-only boundary: yes.
- Smoke proved active gate and at least one blocked entry: yes.
- Reran Stage 3 annotation parity after implementation change: yes, exact parity.
- Reran Stage 4 variants across same eight windows: yes.
- Valid gated results documented: yes.
- No Stage 5 started: yes.
