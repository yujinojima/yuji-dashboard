# Play — state-aware-allocator-prototype

**Started:** 2026-05-20
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Build a research-only allocator/gate prototype that reads current market-state labels, historical prim-state performance, and the weighted scoring layer to produce explainable allow/block/weight recommendations for implemented Freqtrade strategies — without placing trades.

## Why

The previous plays proved that local Binance data can produce deterministic market-state labels and that implemented strategies show different performance by market state. The next step is to turn that evidence into an explainable decision tool. This is the bridge from research evidence toward a future regime-aware YujiStrategy.

## Best-case upside

YujiStrategy becomes a state-aware trading brain:

```text
current state
→ strategy/prim mapping
→ state-fit evidence
→ weighted score / confidence
→ allow, block, or down-weight
→ log reason and outcome
```

In the spectacular version, the bot avoids hostile states, emphasizes states where each primitive historically thrives, and feeds live/paper outcomes back into scoring.

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Freqtrade remains the validator/execution engine; TradingView/state labels are context features.
- `data/primitive_scores.csv` / locked `final_score` remains the promotion/ranking layer.
- This prototype is research-only and must not place trades.
- No live/paper trading, no container restarts, no network downloads, and no pushes without explicit Yuji approval.
- Never print secrets, `.env`, exchange keys, wallet keys, or live trading credentials.
- Every stage should end with one Conventional Commit unless marked N/A.

## Validation Gate

This play succeeds only if all are true:

- Implemented strategy → prim/proxy mapping exists and is documented.
- A research-only allocator tool reads:
  - latest/current market-state label CSV
  - `prim-state-performance.csv`
  - `data/primitive_scores.csv`
  - strategy/prim mapping
- Allocator emits explainable JSON/markdown recommendations with allow/block/weight/down-weight decisions.
- Decisions include state match, score bucket if available, confidence, low-n caveats, and no-promotion boundary.
- No trades are placed and no live/paper containers are changed.
- A final checkpoint recommends whether to integrate into strategy code, run more tests, or collect missing data.

## Stages

### Stage 1 — Strategy/prim mapping contract
- **Owner:** Codex
- **Action:** Create a mapping file that links implemented Freqtrade strategies to researched prim/proxy names, timeframe, candidate state boosters/filters, and current score-row status.
- **Output:** `ai-core/plays/outputs/allocator/strategy_prim_map.json` and `ai-core/plays/notes/2026-05-20-allocator-mapping.md`
- **Acceptance:** Includes at least `YujiPivotBreakoutStrategy` and `YujiSwarmStrategy`; documents missing score rows and uses `UNSCORED/TEST` rather than inventing scores.
- **Commit:** `chore(allocator): map strategies to prim proxies`

### Stage 2 — Research-only allocator decision tool
- **Owner:** Codex
- **Action:** Build a CLI tool that loads current state labels, the state-performance matrix, score CSV, and mapping file, then emits explainable allocator decisions.
- **Output:** `ai-core/tradepractice/tools/state_aware_allocator.py`
- **Acceptance:** Runs offline; no trading actions; outputs JSON and markdown; handles missing score rows; preserves low-n and diagnostics caveats.
- **Commit:** `feat(allocator): add research-only state gate`

### Stage 3 — Generate allocator recommendation report
- **Owner:** Codex
- **Action:** Run the allocator tool for current/latest Binance 4h and 1h labels and generate a recommendation report.
- **Output:** `ai-core/plays/outputs/allocator/state-aware-allocator-decisions.json`, `ai-core/plays/notes/2026-05-20-state-aware-allocator-report.md`
- **Acceptance:** Report names allow/boost/down-weight/block recommendations, reasons, confidence, and states; explicitly says research-only/no trade.
- **Commit:** `test(allocator): generate state-aware recommendations`

### Stage 4 — Backtest gate wrapper design
- **Owner:** Codex
- **Action:** Design, but do not live-integrate, how the allocator could gate future backtests/dry-runs or Freqtrade strategy entry conditions.
- **Output:** `ai-core/plays/notes/2026-05-20-allocator-gate-wrapper-design.md`
- **Acceptance:** Provides conservative integration options, logging requirements, kill-switch fields, and approval boundaries.
- **Commit:** `chore(allocator): design gate wrapper integration`

### Stage 5 — Claude/OpenClaw approval checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Review outputs and decide next direction: more evidence, dry-run integration, or live/paper approval request.
- **Output:** `ai-core/plays/notes/2026-05-20-allocator-prototype-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, next move, and explicit approval boundary.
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
