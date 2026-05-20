# PivotBreakout local orderflow proxy replay — Stage 4

Play: `ai-core/plays/2026-05-20-local-orderflow-proxy-features.md`  
Stage: 4 — join local proxy features to PivotBreakout replay trades  
Status: complete; research-only replay attribution.

## Safety boundary

No network/API/secrets/trading/container changes were performed. This stage only read local CSV artifacts and wrote local research outputs.

These features are **local OHLCV-derived proxies, not true orderflow**. They do not observe CVD, taker side, open interest, funding, liquidation prints, order-book depth, or real volume-at-price.

## Inputs

```text
ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv
ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv
```

## Output

```text
ai-core/plays/outputs/orderflow/pivot-breakout-orderflow-proxy-replay.csv
```

- Output rows: 168 replay trades
- Output columns: 111
- Join success: 168/168 trades
- Join missing: 0 trades
- Join key: `exchange + pair + timeframe + label_timestamp/candle_open_ts`
- Duplicate feature keys encountered: 0 in the generated feature dataset

## Proxy confirmation rule used

For this replay, a trade is marked `orderflow_proxy_confirmed = true` when:

```text
at least one bullish local proxy confirmation is present
AND zero local proxy filter/danger flags are present
```

Bullish local proxy confirmations:

- `profile_acceptance == 1`
- `sweep_reclaim_volume_confirmed == 1`
- `absorption_support_proxy == 1`
- `volume_impulse_zscore >= 1.5 AND close_location_value >= 0.5`
- `value_area_position == 1 AND close_location_value >= 0`

Local proxy filter/danger flags:

- `absorption_resistance_proxy == 1`
- bearish `profile_rejection == 1`
- risk-off `late_volume_climax_proxy == 1`
- `volume_impulse_zscore >= 1.5 AND close_location_value <= -0.5`

This is deliberately a conservative replay label, not a trading rule.

## Proxy flag coverage on 168 trades

Confirmation count distribution:

| Confirmation count | Trades |
|---:|---:|
| 0 | 118 |
| 1 | 41 |
| 3 | 9 |

Filter/danger count distribution:

| Filter count | Trades |
|---:|---:|
| 0 | 157 |
| 1 | 6 |
| 2 | 4 |
| 3 | 1 |

Confirmation reason counts:

| Reason | Trades |
|---|---:|
| `above_value_area_nonbearish_close` | 48 |
| `bullish_volume_impulse_clv` | 11 |
| `profile_acceptance` | 9 |

Filter/danger reason counts:

| Reason | Trades |
|---|---:|
| `absorption_resistance_proxy` | 2 |
| `bearish_profile_rejection` | 5 |
| `bearish_volume_impulse_clv` | 4 |
| `risk_off_late_volume_climax` | 6 |

## Metrics definitions

- `Profit % sum`: sum of replay `profit_pct`.
- `Win rate`: percent of trades with `profit_pct > 0`.
- `PF proxy`: gross positive `profit_pct` divided by absolute gross negative `profit_pct`.
- `Drawdown proxy`: max peak-to-trough drawdown of cumulative `profit_pct`, ordered by `open_date`.
- `Winner retention vs baseline`: group winners divided by all baseline winners.
- `Winner retention vs allocator allowed`: group winners divided by winners in allocator allowed/boosted trades.

These are trade-sequence proxy metrics, not Freqtrade-native backtest statistics.

## Main comparison

| Group | Trades | Profit % sum | Win rate | PF proxy | Drawdown proxy | Winners | Winner retention vs baseline | Winner retention vs allocator allowed |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Baseline all trades | 168 | 83.63% | 70.24% | 1.38 | 24.32% | 118 | 100.00% | 236.00% |
| Allocator allowed/boosted | 61 | 110.03% | 81.97% | 4.12 | 9.03% | 50 | 42.37% | 100.00% |
| Allocator + proxy-confirmed | 24 | 63.01% | 91.67% | 7.44 | 5.69% | 22 | 18.64% | 44.00% |
| Allocator allowed/boosted but proxy not confirmed | 37 | 47.02% | 75.68% | 2.85 | 5.69% | 28 | 23.73% | 56.00% |

## Secondary context groups

| Group | Trades | Profit % sum | Win rate | PF proxy | Drawdown proxy | Winners |
|---|---:|---:|---:|---:|---:|---:|
| Allocator blocked | 21 | -32.02% | 42.86% | 0.47 | 37.60% | 9 |
| Allocator down-weighted | 86 | 5.61% | 68.60% | 1.05 | 30.80% | 59 |
| Proxy-confirmed across all allocator states | 50 | 78.50% | 84.00% | 2.82 | 11.38% | 42 |
| Proxy-filtered across all allocator states | 11 | -16.41% | 54.55% | 0.42 | 21.04% | 6 |

## Interpretation

The local proxy confirmation layer improves the quality metrics inside the already-strong allocator allowed/boosted bucket:

- PF proxy improves from `4.12` to `7.44`.
- Win rate improves from `81.97%` to `91.67%`.
- Drawdown proxy improves from `9.03%` to `5.69%`.

The tradeoff is coverage:

- Trades drop from `61` allocator allowed/boosted trades to `24` allocator + proxy-confirmed trades.
- Winner retention versus allocator allowed/boosted is `44.00%`.
- The not-confirmed allowed/boosted remainder is still profitable: `37` trades, `47.02%` profit sum, `2.85` PF proxy.

So the best Stage 4 read is: local proxies look useful as a **quality/attribution layer**, but not yet as a hard entry blocker. The proxy-confirmed subset is cleaner, while the not-confirmed subset still contains meaningful winners.

A useful warning sign is that proxy-filtered trades across all allocator states were poor as a group: `-16.41%` profit sum and `0.42` PF proxy across `11` trades. That supports researching danger flags, but sample size is small.

## Caveats

- This is a replay over exported trades, not a fresh Freqtrade-native backtest.
- The proxy rules were defined after feature generation and should be treated as research attribution, not production logic.
- The sample size is small after filtering: only `24` allocator + proxy-confirmed trades.
- The generated features are 4h candle proxies; they are not true orderflow, CVD, liquidation, taker imbalance, open interest, funding, or order-book data.
- Winner retention falls materially when requiring proxy confirmation, so a hard filter could discard profitable trades.
- `data/primitive_scores.csv` / locked `final_score` remains the promotion authority; this does not create a score or approve live/paper behavior.
- No paper/live trading, exchange interaction, active config changes, or container changes are authorized by this artifact.
