# Play — state-aware-allocator-replay

**Started:** 2026-05-20
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Replay the research-only state-aware allocator across historical exported Freqtrade trades to test whether allocator decisions would have improved backtest outcomes before any backtest/paper/live gating.

## Why

The allocator prototype can produce current-state allow/block/down-weight/hold recommendations. The next evidence step is counterfactual replay:

```text
historical trade entry
→ historical market state at entry
→ allocator decision at that time
→ actual trade outcome
→ compare allowed vs blocked/down-weighted groups
```

This answers the key question:

> Would the allocator have filtered losers without removing too many winners?

## Best-case upside

If replay shows that hostile-state blocks/down-weights consistently reduce drawdown or improve profit factor while preserving strong winners, we earn the right to test a backtest-only gate. This would move YujiStrategy closer to a regime-aware selector that routes the right prim into the right market state.

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Freqtrade remains the validator; state labels are context/scouting features.
- `data/primitive_scores.csv` / locked `final_score` remains the promotion/ranking layer.
- Research-only. No paper/live trading.
- No exchange calls, no network downloads, no live container restarts, no config swaps, no pushes without explicit Yuji approval.
- Never print secrets, `.env`, exchange keys, wallet keys, or live trading credentials.
- Each Codex stage ends with one Conventional Commit unless marked N/A.

## Validation Gate

This play succeeds only if all are true:

- A replay tool can join exported historical trades to historical market-state labels at/near trade open.
- Replay emits per-trade allocator decision fields.
- Replay summary compares baseline vs allocator-allowed vs allocator-blocked/down-weighted groups.
- It clearly reports whether allocator replay improved or harmed profit, profit factor, win rate, drawdown proxy, trade count, and winner retention.
- It stays research-only and does not change Freqtrade strategy behavior.

## Stages

### Stage 1 — Replay data inventory and schema
- **Owner:** Codex
- **Action:** Inventory available local exported trade files and market-state label files; define replay output schema.
- **Output:** `ai-core/plays/notes/2026-05-20-allocator-replay-inventory.md`
- **Acceptance:** Identifies usable trade exports for PivotBreakout 4h and Swarm 1h if available; documents timestamp/pair/timeframe alignment method and blockers.
- **Commit:** `chore(allocator): inventory replay inputs`

### Stage 2 — Historical allocator replay tool
- **Owner:** Codex
- **Action:** Build a research-only CLI that loads exported trades, historical state labels, strategy map, performance matrix, and score CSV, then emits per-trade allocator replay decisions.
- **Output:** `ai-core/tradepractice/tools/state_aware_allocator_replay.py`
- **Acceptance:** Offline only; no trading actions; handles timestamp alignment; outputs JSON/CSV; includes would-have-blocked/down-weighted/allowed fields and actual trade outcome.
- **Commit:** `feat(allocator): add historical replay tool`

### Stage 3 — Replay PivotBreakout 4h evidence
- **Owner:** Codex
- **Action:** Run replay for available `YujiPivotBreakoutStrategy` 4h exported trades.
- **Output:** `ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv`, `ai-core/plays/notes/2026-05-20-replay-pivot-breakout-4h.md`
- **Acceptance:** Compares baseline vs allowed vs blocked/down-weighted outcomes; explicitly states whether replay supports future backtest-only gating.
- **Commit:** `test(allocator): replay pivot breakout state gate`

### Stage 4 — Replay Swarm 1h evidence
- **Owner:** Codex
- **Action:** Run replay for available `YujiSwarmStrategy` 1h exported trades.
- **Output:** `ai-core/plays/outputs/allocator/replay-swarm-1h.csv`, `ai-core/plays/notes/2026-05-20-replay-swarm-1h.md`
- **Acceptance:** Compares baseline vs allowed vs blocked/down-weighted outcomes; flags low-n and single-window limitations.
- **Commit:** `test(allocator): replay swarm state gate`

### Stage 5 — Claude/OpenClaw replay checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Review replay outputs and decide whether to build a backtest-only gate, collect more evidence, or revise allocator rules.
- **Output:** `ai-core/plays/notes/2026-05-20-allocator-replay-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, next move, and explicit approval boundary.
- **Commit:** N/A unless documentation changes.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 4 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-20
