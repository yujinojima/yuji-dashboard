# Play — market-state-prim-allocation

**Started:** 2026-05-19
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Build the next Crypto Millionaire/Freqtrade loop: research primitives, classify market states, backtest which prims excel in which states, then prepare the path for live/paper testing and a YujiStrategy allocator that selects sophisticated prims based on current market-state match.

## Why

The `historical-data-backfill` play confirmed the local Binance `4h` dataset is usable for validation and wired TradingView as a market-state scout. The next step is not to generate random strategies; it is to learn **which primitives work in which market states** and turn that into an allocator/selection layer.

## Architecture

```text
Research prims
→ classify market states
→ backtest prims by state
→ update weighted scores / state performance matrix
→ live/paper test candidates
→ YujiStrategy selects/weights sophisticated prims by current state match
```

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Crypto Millionaire is the orchestration layer; Freqtrade is the crypto validation/execution engine.
- TradingView/Pine is a market-state scout and hypothesis generator, not final proof.
- TradePractice `data/primitive_scores.csv` / locked `final_score` remains the primary crypto promotion/ranking layer.
- Hard metric thresholds are sanity/data-quality guards only, not a competing promotion model.
- Use existing local Binance history first. Do not run network downloads unless Yuji explicitly approves exact commands.
- No live trading container restarts/reconfiguration without explicit approval.
- Never print secrets, API keys, `.env`, exchange keys, wallet keys, or live trading credentials.
- No push without explicit user ask.

## Validation Gate

This play succeeds only if all are true:

- A primitive inventory identifies candidate crypto/Freqtrade prims, current score buckets, evidence status, and likely market-state labels.
- A market-state schema exists with deterministic labels that can be computed or approximated from local OHLCV data.
- A prim × market-state test matrix exists and names which strategies/prims are testable now using local data.
- At least one local-data smoke/backtest groups results by market-state label and records score-builder fields where feasible.
- The output feeds the weighted scoring workflow rather than replacing it.
- Any live/paper step remains a documented future checkpoint requiring Yuji approval.

## Stages

### Stage 1 — Prim inventory + state hypothesis map
- **Owner:** Codex
- **Action:** Inspect crypto/Freqtrade prims, strategy files, `data/primitive_scores.csv`, existing Millionaire/TradePractice docs, and recent play outputs. Produce a matrix of prims/strategies, score bucket, current evidence, likely market states, and whether local data can test them now.
- **Output:** `ai-core/plays/notes/2026-05-19-prim-state-inventory.md`
- **Acceptance:** Report cites the weighted scoring system, avoids new promotion rules, identifies top testable candidates and reasons, and clearly separates researched prims from implemented Freqtrade strategies.
- **Commit:** `chore(prims): inventory market-state candidates`

### Stage 2 — Deterministic market-state labeller design
- **Owner:** Codex
- **Action:** Create a local-data market-state labeller/spec using OHLCV-derived labels such as trend/range, volatility compression/expansion, relative strength, reclaim/breakdown, and liquidity-sweep proxy where feasible.
- **Output:** `ai-core/tradepractice/tools/market_state_report.py` and `ai-core/plays/notes/2026-05-19-market-state-schema.md`
- **Acceptance:** Tool runs offline on local Binance data, emits deterministic markdown/CSV, and documents limitations/proxies honestly.
- **Commit:** `feat(market-state): label local crypto regimes`

### Stage 3 — Prim × state backtest matrix plan
- **Owner:** Codex
- **Action:** Map implemented Freqtrade strategies/prims to state labels and generate an executable test plan for local-data windows. Prefer existing scripts/harnesses; do not invent a separate scoring system.
- **Output:** `ai-core/plays/notes/2026-05-19-prim-state-test-matrix.md`
- **Acceptance:** Names exact strategies/configs/timeframes/timeranges, expected score-builder outputs, and blockers for untestable prims.
- **Commit:** `chore(backtest): plan prim-state test matrix`

### Stage 4 — Local-data prim/state smoke
- **Owner:** Codex
- **Action:** Run or script a small local-data smoke that groups at least one strategy's backtest windows by market-state label and records profit/drawdown/Sharpe/profit-factor/trades-per-month where feasible.
- **Output:** Append `ai-core/plays/notes/2026-05-19-prim-state-test-matrix.md` or create `ai-core/plays/notes/2026-05-19-prim-state-smoke.md`
- **Acceptance:** No network, no secrets, no container reconfiguration; results are honest and explicitly not a promotion gate by themselves.
- **Commit:** `test(market-state): smoke prim performance by state`

### Stage 5 — YujiStrategy allocator design checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Review Stages 1–4 and design the next step for a YujiStrategy/allocator that selects or weights sophisticated prims based on live market-state match and weighted score. Ask Yuji before any live/paper execution.
- **Output:** `ai-core/plays/notes/2026-05-19-yujistrategy-allocator-design.md`
- **Acceptance:** Design states pros, current direction, recommended next move, and explicit approval boundary for live/paper testing.
- **Commit:** N/A unless documentation changes.

## Coordination Protocol

1. Codex works from this file. Each stage ends with a Conventional Commit unless marked N/A.
2. Codex never starts the next stage until Claude/OpenClaw marks the previous one accepted.
3. If Codex needs a decision that is not in this file, it stops and writes a question into `ai-core/plays/notes/questions.md`.
4. Never push without explicit user ask.
5. Never print secrets, API keys, `.env`, exchange keys, wallet keys, or live trading credentials.
6. No live trading container restarts or config swaps without explicit user approval.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-19
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-19
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-19
- Stage 4 — ✅ accepted by Claude/OpenClaw on 2026-05-20
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-20
