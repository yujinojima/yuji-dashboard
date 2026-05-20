# Pivot gate variant results — Stage 4

- Play: `ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md`
- Stage: 4 — Run gated variants
- Status: run complete; **valid gating conclusion blocked by implementation no-op**
- Scope: research-only local Freqtrade backtests for `YujiPivotBreakoutStrategy` / `4h` / Binance `BTC/USDT`, `ETH/USDT`, `SOL/USDT`

## Safety boundary

Only the allowed throwaway backtest runner was used:

```bash
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting
```

No paper/live trading was started. No active bot configs were swapped. No exchange/API keys were used. No network backfills/downloads were run.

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

## Commands

Both gated variants used the same eight Stage 3 windows:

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

`state_block_only` command shape:

```bash
YUJI_PIVOT_GATE_MODE=state_block_only \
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
  --backtest-directory /freqtrade/user_data/backtest_results/pivot-gate-stage4
```

`state_block_plus_proxy_danger` command shape:

```bash
YUJI_PIVOT_GATE_MODE=state_block_plus_proxy_danger \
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
  --backtest-directory /freqtrade/user_data/backtest_results/pivot-gate-stage4
```

## Freqtrade-native variant metrics

Important: both gated variants produced exact trade-signature parity with baseline. That means the Stage 4 commands ran successfully, but the gate did not actually suppress entries in these Freqtrade runs.

| Window | Variant | Trades | Win % | Profit USDT | Profit % | PF | Max DD % | Sharpe | Δ trades | Δ profit USDT |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 20220213-20220630 | baseline | 8 | 100.0 | 7.093 | 0.709 | n/a | 0.000 | 1.996 | +0 | +0.000 |
| 20220213-20220630 | state_block_only | 8 | 100.0 | 7.093 | 0.709 | n/a | 0.000 | 1.996 | +0 | +0.000 |
| 20220213-20220630 | state_block_plus_proxy_danger | 8 | 100.0 | 7.093 | 0.709 | n/a | 0.000 | 1.996 | +0 | +0.000 |
| 20220630-20221227 | baseline | 11 | 63.6 | -4.116 | -0.412 | 0.638 | 0.782 | -0.230 | +0 | +0.000 |
| 20220630-20221227 | state_block_only | 11 | 63.6 | -4.116 | -0.412 | 0.638 | 0.782 | -0.230 | +0 | +0.000 |
| 20220630-20221227 | state_block_plus_proxy_danger | 11 | 63.6 | -4.116 | -0.412 | 0.638 | 0.782 | -0.230 | +0 | +0.000 |
| 20221227-20230625 | baseline | 28 | 64.3 | 6.175 | 0.617 | 1.320 | 0.960 | 0.360 | +0 | +0.000 |
| 20221227-20230625 | state_block_only | 28 | 64.3 | 6.175 | 0.617 | 1.320 | 0.960 | 0.360 | +0 | +0.000 |
| 20221227-20230625 | state_block_plus_proxy_danger | 28 | 64.3 | 6.175 | 0.617 | 1.320 | 0.960 | 0.360 | +0 | +0.000 |
| 20230625-20231222 | baseline | 31 | 74.2 | 7.144 | 0.714 | 1.389 | 0.568 | 0.444 | +0 | +0.000 |
| 20230625-20231222 | state_block_only | 31 | 74.2 | 7.144 | 0.714 | 1.389 | 0.568 | 0.444 | +0 | +0.000 |
| 20230625-20231222 | state_block_plus_proxy_danger | 31 | 74.2 | 7.144 | 0.714 | 1.389 | 0.568 | 0.444 | +0 | +0.000 |
| 20231222-20240619 | baseline | 28 | 75.0 | 12.459 | 1.246 | 1.755 | 0.727 | 0.763 | +0 | +0.000 |
| 20231222-20240619 | state_block_only | 28 | 75.0 | 12.459 | 1.246 | 1.755 | 0.727 | 0.763 | +0 | +0.000 |
| 20231222-20240619 | state_block_plus_proxy_danger | 28 | 75.0 | 12.459 | 1.246 | 1.755 | 0.727 | 0.763 | +0 | +0.000 |
| 20240619-20241216 | baseline | 25 | 64.0 | 5.841 | 0.584 | 1.342 | 0.685 | 0.341 | +0 | +0.000 |
| 20240619-20241216 | state_block_only | 25 | 64.0 | 5.841 | 0.584 | 1.342 | 0.685 | 0.341 | +0 | +0.000 |
| 20240619-20241216 | state_block_plus_proxy_danger | 25 | 64.0 | 5.841 | 0.584 | 1.342 | 0.685 | 0.341 | +0 | +0.000 |
| 20241216-20250614 | baseline | 17 | 70.6 | 2.448 | 0.245 | 1.173 | 0.699 | 0.124 | +0 | +0.000 |
| 20241216-20250614 | state_block_only | 17 | 70.6 | 2.448 | 0.245 | 1.173 | 0.699 | 0.124 | +0 | +0.000 |
| 20241216-20250614 | state_block_plus_proxy_danger | 17 | 70.6 | 2.448 | 0.245 | 1.173 | 0.699 | 0.124 | +0 | +0.000 |
| 20250614-20251211 | baseline | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 | +0 | +0.000 |
| 20250614-20251211 | state_block_only | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 | +0 | +0.000 |
| 20250614-20251211 | state_block_plus_proxy_danger | 20 | 65.0 | 4.755 | 0.476 | 1.370 | 0.553 | 0.313 | +0 | +0.000 |

## Aggregate comparison

Aggregates are computed from Freqtrade-native exported trades across the eight reset-wallet windows. PF is recomputed from exported trade gross profit/loss.

| Variant | Trades | Wins | Draws | Losses | Win % | Profit USDT | PF | Max window DD % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| baseline | 168 | 118 | 0 | 50 | 70.24 | 41.800 | 1.381 | 0.960 |
| state_block_only | 168 | 118 | 0 | 50 | 70.24 | 41.800 | 1.381 | 0.960 |
| state_block_plus_proxy_danger | 168 | 118 | 0 | 50 | 70.24 | 41.800 | 1.381 | 0.960 |

## Gate-result verdict

[blocked] The Stage 4 Freqtrade-native results cannot be treated as valid gated-performance evidence because both gated variants were exact no-ops against baseline.

Observed parity:

| Variant | Exact trade-signature parity vs baseline |
|---|---|
| state_block_only | yes |
| state_block_plus_proxy_danger | yes |

Likely implementation issue found during result review:

- Stage 2 creates default gate columns before merging artifact-derived columns.
- Pandas merge then suffixes incoming artifact columns instead of replacing defaults.
- The later gate logic reads the default unsuffixed columns, which remain `False` / missing defaults.
- Result: no entries are blocked, even when local artifact attribution says some entries would be candidates for rejection.

I did **not** patch code in Stage 4, because this stage was requested as a run/results stage and the required commit is a backtest-result commit. The safe next implementation task should fix the wrapper merge/column precedence and rerun Stage 3 parity + Stage 4 gates.

## Rejected-winner / avoided-loser attribution

Because exported annotation `enter_tag` values remained blank in Stage 3, attribution below is computed by joining the Stage 3 baseline exported trades back to the same local market-state/proxy CSV artifacts and applying the Stage 2 intended gate rules.

This is diagnostic attribution only. It explains what the gate *should* have rejected under the local rules; it is not realized Freqtrade gated PnL because the actual Stage 4 gate runs were no-ops.

| Intended gate | Rejected trades | Avoided losers | Rejected winners | Avoided loss USDT | Rejected profit USDT | Net attribution USDT | Avoided loss % sum | Rejected profit % sum | Net attribution % |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| state_block_only | 42 | 20 | 22 | 45.480 | 30.902 | 14.577 | 91.231 | 61.935 | 29.296 |
| state_block_plus_proxy_danger | 50 | 22 | 28 | 51.155 | 36.897 | 14.259 | 102.600 | 73.941 | 28.659 |

Interpretation:

- Intended state-only attribution is directionally positive: rejected losers outweighed rejected winners by about `+14.58 USDT` / `+29.30 pct-sum` on the baseline trade set.
- Intended state+proxy-danger attribution is also directionally positive, but only slightly lower than state-only in net terms (`+14.26 USDT`), because additional proxy-danger rejects included both extra losers and extra winners.
- This supports fixing and rerunning the actual gate; it does **not** yet prove improved Freqtrade-native performance.

### Attribution by window

| Window | Intended gate | Rejected | Rejected trade PnL USDT | Rejected trade PnL % sum | Avoided losers | Rejected winners |
|---|---|---:|---:|---:|---:|---:|
| 20220213-20220630 | state_block_only | 3 | 2.946 | 5.903 | 0 | 3 |
| 20220630-20221227 | state_block_only | 4 | -3.128 | -6.251 | 2 | 2 |
| 20221227-20230625 | state_block_only | 6 | -3.051 | -6.082 | 4 | 2 |
| 20230625-20231222 | state_block_only | 8 | -3.250 | -6.490 | 4 | 4 |
| 20231222-20240619 | state_block_only | 8 | 3.991 | 8.011 | 3 | 5 |
| 20240619-20241216 | state_block_only | 6 | -5.559 | -11.212 | 3 | 3 |
| 20241216-20250614 | state_block_only | 4 | -7.885 | -15.862 | 3 | 1 |
| 20250614-20251211 | state_block_only | 3 | 1.358 | 2.686 | 1 | 2 |
| 20220213-20220630 | state_block_plus_proxy_danger | 3 | 2.946 | 5.903 | 0 | 3 |
| 20220630-20221227 | state_block_plus_proxy_danger | 5 | -1.978 | -3.951 | 2 | 3 |
| 20221227-20230625 | state_block_plus_proxy_danger | 6 | -3.051 | -6.082 | 4 | 2 |
| 20230625-20231222 | state_block_plus_proxy_danger | 10 | -0.760 | -1.511 | 4 | 6 |
| 20231222-20240619 | state_block_plus_proxy_danger | 12 | -0.489 | -0.958 | 5 | 7 |
| 20240619-20241216 | state_block_plus_proxy_danger | 6 | -5.559 | -11.212 | 3 | 3 |
| 20241216-20250614 | state_block_plus_proxy_danger | 4 | -7.885 | -15.862 | 3 | 1 |
| 20250614-20251211 | state_block_plus_proxy_danger | 4 | 2.517 | 5.014 | 1 | 3 |

Diagnostic joined-trade counts:

```text
state decisions on baseline trades:
  down_weight_research_candidate       65
  eligible_boost_research_candidate    56
  block_research_candidate             42
  allow_research_candidate              5

proxy flags on baseline trades:
  proxy_danger                          9
  proxy_confirmed                       33
```

Caveat: these counts come from the Stage 2 wrapper's simplified local decision logic, not the earlier allocator replay CSV. The earlier replay remains important evidence, but Stage 4's immediate blocker is that the actual wrapper did not apply its own joined flags to entries.

## Artifacts

Stage 4 Freqtrade-native exports:

```text
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-01-59.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-02.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-05.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-09.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-12.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-15.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-18.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-22.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-25.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-28.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-31.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-35.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-38.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-41.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-45.zip
freqtrade/user_data/backtest_results/pivot-gate-stage4/backtest-result-2026-05-20_13-02-48.zip
```

Logs:

```text
freqtrade/user_data/backtest_results/pivot-gate-stage4/logs/
```

## Acceptance mapping

- Compared gated variants to baseline with Freqtrade-native metrics: yes.
- Included rejected-winner / avoided-loser attribution: yes, diagnostic intended-rule attribution included.
- Preserved caveats and no-paper/live boundary: yes.
- Valid gated-performance conclusion: **blocked**, because actual gated Freqtrade runs were no-ops and exactly matched baseline.
