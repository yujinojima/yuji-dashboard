# Allocator replay checkpoint — 2026-05-20

- Play: `ai-core/plays/2026-05-20-state-aware-allocator-replay.md`
- Stage: 5 — Claude/OpenClaw checkpoint
- Status: historical replay play complete; PivotBreakout 4h supports a research-only backtest-gate experiment; Swarm 1h remains insufficient/blocked by weak input exports.

## What was completed

### Stage 1 — replay input inventory

Created:

- `ai-core/plays/notes/2026-05-20-allocator-replay-inventory.md`

Key finding:

- `YujiPivotBreakoutStrategy` 4h has usable exported Freqtrade backtest zips across eight split windows.
- `YujiSwarmStrategy` 1h has only a tiny local `*/USD` sample; the richer 37-trade Swarm export is `4h`, not `1h`.

### Stage 2 — historical replay tool

Created:

- `ai-core/tradepractice/tools/state_aware_allocator_replay.py`

The tool joins exported trades to historical market-state labels at trade open and emits research-only allocator replay decisions.

### Stage 3 — PivotBreakout 4h replay

Created:

- `ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv`
- `ai-core/plays/notes/2026-05-20-replay-pivot-breakout-4h.md`

Coverage:

- Replayed trades: 168
- Label alignment: 168/168 OK
- Timeframe: 4h
- Pairs: BTC/USDT, ETH/USDT, SOL/USDT

Outcome comparison:

| Group | Trades | Profit % sum | Win rate | PF proxy | Drawdown proxy |
|---|---:|---:|---:|---:|---:|
| Baseline all trades | 168 | 83.63% | 70.24% | 1.38 | 24.32% |
| Allocator allowed/boosted | 61 | 110.03% | 81.97% | 4.12 | 9.03% |
| Allocator blocked | 21 | -32.02% | 42.86% | 0.47 | 37.60% |
| Allocator down-weighted | 86 | 5.61% | 68.60% | 1.05 | 30.80% |
| Blocked + down-weighted | 107 | -26.41% | 63.55% | 0.86 | 49.50% |

Interpretation: this is the strongest evidence so far that the state-aware allocator can improve strategy quality for PivotBreakout. The allowed/boosted subset produced more profit than baseline with fewer trades, while blocked trades were clearly negative.

### Stage 4 — Swarm 1h replay

Created:

- `ai-core/plays/outputs/allocator/replay-swarm-1h.csv`
- `ai-core/plays/notes/2026-05-20-replay-swarm-1h.md`

Coverage:

- Replayed trades: 3
- Label alignment: 3/3 OK
- All rows required `*/USD` → `*/USDT` research-only normalization.
- All three trades opened at one timestamp.

Outcome:

- Baseline all trades: -10.33%
- All three trades were classified as `down_weight_research_candidate`.

Interpretation: directionally consistent with caution, but not statistically meaningful. Treat as a tooling/coverage pass only.

## Best-case upside from this replay

The PivotBreakout replay suggests a spectacular possibility:

```text
same strategy
same historical trades
allocator keeps the strong states
allocator isolates weak states
→ higher PF, higher win rate, lower drawdown proxy
```

That is exactly the kind of regime-aware edge we are trying to build. The bot does not need to predict every candle; it needs to avoid the environments where its primitives are historically weakest and concentrate attention where they are strongest.

## Readiness verdict

**Ready for a research-only backtest-gate experiment for PivotBreakout 4h.**

**Not ready for paper/live trading.**

**Not ready to generalize Swarm 1h gating until better 1h USDT exports exist.**

## Pros of decisions made

- Replay was historical and inert: no strategy behavior changed.
- The result directly tested whether allocator decisions aligned with actual trade outcomes.
- PivotBreakout showed a meaningful quality split between allowed/boosted and blocked/down-weighted groups.
- Swarm limitations were made explicit instead of overstated.
- Score layer remained `UNSCORED/TEST`; no `final_score` was invented.

## Current direction

Move from replay attribution to a **backtest-only gate experiment** for PivotBreakout 4h.

This should be done carefully:

1. First annotate-only inside a backtest or wrapper.
2. Then test block-only suppression for `block_research_candidate`.
3. Keep `down_weight_research_candidate` separate; do not hard-block it yet because it was slightly positive by itself.
4. Compare true Freqtrade backtest metrics against baseline, not only trade-sequence proxies.

## Recommended next play

Open:

```text
pivot-breakout-state-gate-backtest
```

Suggested stages:

1. Design inert backtest gate config/flags with default `off`.
2. Implement a research-only backtest wrapper or strategy annotation mode.
3. Run baseline PivotBreakout 4h windows unchanged.
4. Run block-only gate variant for `block_research_candidate` states.
5. Compare Freqtrade-native metrics and decide whether down-weight handling is worth testing.

## Approval boundary

Still not approved:

- paper trading
- live trading
- starting/restarting live containers
- exchange interaction
- config swaps on active bots
- remote push

Any operational test beyond local backtest research needs explicit Yuji approval.
