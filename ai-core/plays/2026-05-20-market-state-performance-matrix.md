# Play — market-state-performance-matrix

**Started:** 2026-05-20
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Build a reusable prim × market-state performance matrix from local Freqtrade backtests so future YujiStrategy allocator/gate design can select or weight sophisticated prims by live market-state match.

## Why

The `market-state-prim-allocation` play proved the path works with one smoke: `YujiPivotBreakoutStrategy` on Binance `4h` could be grouped by deterministic state labels. The next step is to widen this into a reusable evidence table across more windows and at least one 1h strategy, without promoting or live-testing anything yet.

## Direction

```text
market-state labels
→ grouped local-data backtests
→ state performance CSV
→ score-builder-compatible metrics
→ YujiStrategy allocator design later
```

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Freqtrade is the validator; TradingView/state labels are context/scouting features.
- `data/primitive_scores.csv` / locked `final_score` remains the promotion/ranking layer.
- This play creates evidence for scoring; it does not promote strategies.
- Use local data only. No network downloads unless Yuji explicitly approves exact commands.
- No live trading container restarts/reconfiguration without explicit approval.
- Never print secrets, `.env`, exchange keys, wallet keys, or live trading credentials.
- No push without explicit user ask.

## Validation Gate

This play succeeds only if all are true:

- Binance `1h` market-state labels are generated for the configured BTC/ETH/SOL universe.
- A reusable grouped-backtest/performance artifact exists under `ai-core/plays/outputs/market-state-performance/`.
- At least `YujiPivotBreakoutStrategy` is tested/grouped across multiple 4h windows.
- At least one 1h strategy (`YujiSwarmStrategy` or `YujiSmartMoneyStrategy`) is tested/grouped if local execution permits.
- The matrix records score-builder-compatible fields where feasible and clearly marks approximations/unavailable exit diagnostics.
- Findings state pros, current direction, and recommended next move.

## Stages

### Stage 1 — Generate 1h state labels + performance matrix scaffold
- **Owner:** Codex
- **Action:** Generate Binance `1h` state labels for BTC/USDT, ETH/USDT, SOL/USDT using the existing market state tool, and create a documented output schema for the state-performance matrix.
- **Output:** `ai-core/plays/outputs/market-state/market-state-binance-1h.csv`, `ai-core/plays/outputs/market-state/market-state-binance-1h.md`, and `ai-core/plays/notes/2026-05-20-market-state-performance-schema.md`
- **Acceptance:** Offline/local only; deterministic output; schema includes strategy, prim proxy, timerange, pair, state dimension/label, trades, profit, drawdown, Sharpe/profit-factor approximations, trades/month, win rate, and unavailable exit diagnostics markers.
- **Commit:** `feat(market-state): add 1h labels and performance schema`

### Stage 2 — Multi-window 4h PivotBreakout matrix
- **Owner:** Codex
- **Action:** Run/group `YujiPivotBreakoutStrategy` over multiple Binance `4h` windows and aggregate state-bucket metrics into a reusable CSV/markdown summary.
- **Output:** `ai-core/plays/outputs/market-state-performance/pivot-breakout-4h-state-performance.csv` and `.md`
- **Acceptance:** Uses local Binance data; no network/secrets/live config changes; documents low-n buckets and approximations.
- **Commit:** `test(market-state): aggregate pivot breakout by state`

### Stage 3 — 1h strategy grouped smoke
- **Owner:** Codex
- **Action:** Run/group one implemented `1h` strategy, preferring `YujiSwarmStrategy`; fall back to `YujiSmartMoneyStrategy` if no trades or execution blocker. Use Binance BTC/ETH/SOL common 1h window.
- **Output:** `ai-core/plays/outputs/market-state-performance/one-hour-state-performance.csv` and `.md`
- **Acceptance:** If no trades, document as evidence; do not tune thresholds just to pass.
- **Commit:** `test(market-state): group 1h strategy by state`

### Stage 4 — Consolidated prim-state performance matrix
- **Owner:** Codex
- **Action:** Combine Stage 2/3 outputs into a normalized matrix and write an interpretation note for allocator design.
- **Output:** `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv` and `ai-core/plays/notes/2026-05-20-prim-state-performance-summary.md`
- **Acceptance:** Identifies candidate state filters/boosters, low-confidence buckets, blocked data needs, and next allocator design steps. Does not promote anything.
- **Commit:** `chore(market-state): consolidate prim performance matrix`

### Stage 5 — Claude/OpenClaw allocator readiness checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Review matrix and decide whether the next play should implement a YujiStrategy allocator/gate, run more tests, or collect missing external data.
- **Output:** `ai-core/plays/notes/2026-05-20-allocator-readiness-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, next move, and explicit live/paper approval boundary.
- **Commit:** N/A unless documentation changes.

## Coordination Protocol

1. Codex works from this file. Each stage ends with a Conventional Commit unless marked N/A.
2. Codex never starts the next stage until Claude/OpenClaw marks the previous one accepted.
3. If Codex needs a decision that is not in this file, it stops and writes a question into `ai-core/plays/notes/questions.md`.
4. Never push without explicit user ask.
5. Never print secrets, API keys, `.env`, exchange keys, wallet keys, or live trading credentials.
6. No live trading container restarts or config swaps without explicit user approval.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 4 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-20
