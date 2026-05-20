# State-aware allocator prototype checkpoint — 2026-05-20

- Play: `ai-core/plays/2026-05-20-state-aware-allocator-prototype.md`
- Stage: 5 — Claude/OpenClaw approval checkpoint
- Status: prototype complete as research-only decision tooling; not approved for paper/live trading.

## What was completed

### Stage 1 — strategy/prim mapping

Created:

- `ai-core/plays/outputs/allocator/strategy_prim_map.json`
- `ai-core/plays/notes/2026-05-20-allocator-mapping.md`

Mapped at minimum:

- `YujiPivotBreakoutStrategy` → `structural-pivot-breakout`
- `YujiSwarmStrategy` → `ema-pullback-dynamic-support + mtf-momentum-alignment`

Missing or blank score rows are explicitly treated as `UNSCORED/TEST`; no `final_score` was invented.

### Stage 2 — research-only allocator CLI

Created:

- `ai-core/tradepractice/tools/state_aware_allocator.py`

The tool reads:

- latest/current local market-state label CSVs
- `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv`
- `data/primitive_scores.csv`
- `ai-core/plays/outputs/allocator/strategy_prim_map.json`

It emits explainable JSON/markdown decisions and performs no trading, no exchange calls, no network calls, and no container changes.

### Stage 3 — allocator recommendation report

Created:

- `ai-core/plays/outputs/allocator/state-aware-allocator-decisions.json`
- `ai-core/plays/notes/2026-05-20-state-aware-allocator-report.md`

Current/latest local Binance state recommendations:

| Decision type | Count |
|---|---:|
| boost | 0 |
| allow | 0 |
| down-weight | 2 |
| block | 2 |
| hold | 2 |

This is useful: the allocator did not blindly approve entries. It correctly stayed conservative because current/latest states were not ideal and the score layer remains `UNSCORED/TEST`.

### Stage 4 — gate wrapper design

Created:

- `ai-core/plays/notes/2026-05-20-allocator-gate-wrapper-design.md`

Recommended integration ladder:

1. Offline pre-backtest report gate — recommended next.
2. Post-backtest attribution/replay wrapper — recommended before true entry gating.
3. Backtest-only inert strategy wrapper — not yet recommended.
4. Dry-run/paper gate — not approved.
5. Live gate — explicitly out of scope.

## Best-case upside

The prototype proves the core architecture is viable:

```text
current market state
+ strategy/prim mapping
+ prim-state evidence
+ primitive score layer
→ explainable allow/block/down-weight/hold decision
```

The spectacular version is a regime-aware YujiStrategy that avoids hostile states, emphasizes historically favorable states, and logs every decision so the system improves through paper/live feedback later.

## Readiness verdict

**Ready for the next research build. Not ready for paper/live execution.**

The next build should be a historical replay / attribution wrapper, not live integration. The key question now is:

> If this allocator had been applied historically, would it have filtered losers without removing too many winners?

That is the right bridge between research-only recommendations and future backtest/dry-run gating.

## Pros of decisions made

- Kept the allocator external and inert, avoiding accidental live/paper impact.
- Preserved `data/primitive_scores.csv` / locked `final_score` as the quality authority.
- Treated state labels as context, not proof.
- Captured negative/hostile current states instead of forcing bullish recommendations.
- Produced auditable artifacts: mapping, CLI, decisions JSON, markdown report, wrapper design.

## Current direction

Move from **current-state decision reporting** to **historical allocator replay**.

Current-state reporting tells us what the allocator would say today. Historical replay tells us whether those decisions would have improved past backtests.

## Recommended next play

Open a follow-up play:

```text
state-aware-allocator-replay
```

Recommended stages:

1. Join exported Freqtrade trades to historical market-state labels by pair/timeframe/open timestamp.
2. Recompute allocator decision at each historical trade entry.
3. Produce counterfactual columns:
   - `would_have_blocked`
   - `would_have_down_weighted`
   - `boost_match_count`
   - `filter_match_count`
   - `actual_profit_pct`
4. Compare:
   - baseline all trades
   - allocator-allowed trades
   - allocator-blocked trades
   - drawdown/profit-factor impact
5. Only if replay helps across multiple windows should we consider a backtest-only gate.

## Approval boundary

Still not approved:

- live trading
- paper/dry-run trading
- Freqtrade container starts/restarts
- live strategy entry blocking
- config swaps
- exchange/network interaction
- pushing to remote

Any paper/live step requires explicit Yuji approval for exact strategy, config, stake/wallet, kill-switches, logging, and rollback.
