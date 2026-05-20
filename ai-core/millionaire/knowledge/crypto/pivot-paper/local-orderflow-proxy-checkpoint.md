# Local orderflow proxy checkpoint — 2026-05-20

- Play: `ai-core/plays/2026-05-20-local-orderflow-proxy-features.md`
- Stage: 5 — Claude/OpenClaw checkpoint
- Status: local proxy feature play complete; results are strongly supportive as an attribution/quality layer, not yet a hard trading filter.

## What was completed

### Stage 1 — definitions

Created:

- `ai-core/plays/notes/2026-05-20-local-orderflow-proxy-definitions.md`

Defined formulas for local OHLCV-derived proxy features:

- `volume_impulse_zscore`
- `close_location_value`
- `profile_acceptance`
- `profile_rejection`
- `distance_to_poc_pct`
- `value_area_position`
- `absorption_support_proxy`
- `absorption_resistance_proxy`
- `sweep_reclaim_volume_confirmed`
- `late_volume_climax_proxy`

### Stage 2 — generator

Created:

- `ai-core/tradepractice/tools/local_orderflow_proxy_features.py`

The tool runs offline, reads local Freqtrade OHLCV, joins optional market-state context, and emits schema-aligned local/proxy feature rows.

### Stage 3 — generated Binance 4h features

Created:

- `ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv`
- `ai-core/plays/notes/2026-05-20-local-orderflow-proxy-generation.md`

Coverage:

| Pair | Feature rows | Date range |
|---|---:|---|
| BTC/USDT | 93,530 | 2022-01-01 → 2026-04-08 |
| ETH/USDT | 93,530 | 2022-01-01 → 2026-04-08 |
| SOL/USDT | 94,280 | 2022-01-01 → 2026-04-21 |

Total:

```text
281,340 feature rows
10 features per candle
local-only / no API / no trading
```

### Stage 4 — PivotBreakout replay join

Created:

- `ai-core/plays/outputs/orderflow/pivot-breakout-orderflow-proxy-replay.csv`
- `ai-core/plays/notes/2026-05-20-pivot-breakout-orderflow-proxy-replay.md`

Joined:

```text
168 / 168 PivotBreakout replay trades
```

Main comparison:

| Group | Trades | Profit % sum | Win rate | PF proxy | Drawdown proxy |
|---|---:|---:|---:|---:|---:|
| Baseline all trades | 168 | 83.63% | 70.24% | 1.38 | 24.32% |
| Allocator allowed/boosted | 61 | 110.03% | 81.97% | 4.12 | 9.03% |
| Allocator + proxy-confirmed | 24 | 63.01% | 91.67% | 7.44 | 5.69% |
| Allocator allowed/boosted but proxy not confirmed | 37 | 47.02% | 75.68% | 2.85 | 5.69% |

Additional warning group:

| Group | Trades | Profit % sum | Win rate | PF proxy | Drawdown proxy |
|---|---:|---:|---:|---:|---:|
| Proxy-filtered across all states | 11 | -16.41% | 54.55% | 0.42 | 21.04% |

## Best-case upside

This is the most encouraging architecture result so far.

The stack is now showing a coherent quality ladder:

```text
Baseline PivotBreakout 4h:
  PF proxy 1.38, win rate 70.24%, drawdown proxy 24.32%

State allocator allowed/boosted:
  PF proxy 4.12, win rate 81.97%, drawdown proxy 9.03%

State allocator + local orderflow proxy confirmation:
  PF proxy 7.44, win rate 91.67%, drawdown proxy 5.69%
```

That suggests the architecture can progressively concentrate quality:

```text
strategy edge
→ regime/state fit
→ participation/acceptance proxy confirmation
→ cleaner subset
```

This is exactly the optimistic thesis: the bot becomes a selector/filtering brain, not just a single static strategy.

## Readiness verdict

**Ready for a research-only backtest-gate experiment.**

Not ready for live/paper execution yet.

The evidence supports testing a Freqtrade-native backtest variant for PivotBreakout 4h where:

1. `block_research_candidate` states are suppressed or tagged.
2. proxy-filter danger flags are suppressed or tagged.
3. proxy-confirmed states are tagged/attributed.
4. `down_weight_research_candidate` is not hard-blocked yet.
5. compare true Freqtrade backtest metrics against baseline.

## Important interpretation

Do **not** hard-filter all non-confirmed proxy trades yet.

Reason:

- allocator + proxy-confirmed subset is very clean: 24 trades, PF 7.44.
- but allocator allowed/boosted but not proxy-confirmed is still profitable: 37 trades, PF 2.85.

So proxy confirmation should first be used as:

```text
quality tier / confidence booster / tag
```

not as:

```text
required entry condition
```

The more promising hard-filter candidate is the **proxy-filtered/danger group**, because it was strongly poor:

```text
11 trades, -16.41%, PF 0.42
```

But sample size is small, so test in true backtest before using operationally.

## Recommended next play

Open:

```text
pivot-breakout-state-orderflow-backtest-gate
```

Suggested stages:

1. Design inert strategy/gate wrapper with default mode `off`.
2. Add annotation-only mode to tag state allocator decision and local proxy flags during backtests.
3. Run baseline PivotBreakout 4h backtest windows unchanged.
4. Run block-state-only variant.
5. Run block-state + proxy-danger-only variant.
6. Compare Freqtrade-native metrics:
   - total profit
   - drawdown
   - Sharpe/Sortino if available
   - profit factor
   - win rate
   - trade count
   - monthly distribution
   - rejected winners / avoided losers

## Pros of decisions made

- We stayed local-only and avoided external data complexity.
- We preserved the scoring system and did not invent scores.
- We found a strong quality ladder from baseline → state allocator → local proxy confirmation.
- We did not overclaim true orderflow.
- We identified that proxy confirmation is a quality tier, while proxy danger flags may become a filter candidate.

## Current direction

Move from replay attribution to Freqtrade-native backtest gating for PivotBreakout 4h.

## Recommended next move

Start `pivot-breakout-state-orderflow-backtest-gate` in research-only mode.

## Approval boundary

Still not approved:

- paper trading
- live trading
- active Freqtrade bot config swaps
- starting/restarting live containers
- exchange/API use
- network backfills
- paid data subscriptions
- remote push

Paper/live can be prepared next, but launch requires explicit configuration approval.
