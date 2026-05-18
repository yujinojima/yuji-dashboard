# Play — Freqtrade + TradingView MCP Research Loop

**Started:** 2026-05-19
**Owner pair:** Claude (planner/reviewer) + Codex (implementer)
**Target:** First strategy that passes the validation gate and earns a paper-trade slot

## Why

Three dry-run containers are running placeholder strategies that produce 0–3 trades per backtest window. The infrastructure is alive, the alpha isn't. The loop below converts daily TradingView research bias into validated primitives the slowest possible way (correctly) instead of the fastest possible way (wrong).

## Validation Gate (from `docs/freqtrade-tradingview-optimization.md`)

A strategy is **only** promoted to a challenger slot when walk-forward results show:

- ≥ 6 valid OOS windows
- Mean OOS Sharpe > 1.0
- Mean CAGR > 5%
- Mean trades per window ≥ 15 (prefer 30+)
- No single-window drawdown > 8%
- Challenger must beat champion score by ≥ 15% before swap

Anything below = anti-prim. Recorded, not promoted.

## Role Split

| Layer | Claude | Codex |
|---|---|---|
| Plan / step decomposition | ✅ | — |
| Code writing | review only | ✅ |
| Strategy implementation | — | ✅ |
| Walk-forward execution | trigger | run |
| Result interpretation | ✅ | report raw |
| Commit message | ✅ author | — |
| Push to remote | never without explicit user ask | never |

Codex never decides whether a strategy passes — it reports numbers. Claude reads numbers against the gate.

## Stages

### Stage 1 — Diagnose why placeholders return 0 trades
- **Owner:** Codex
- **Input:** `freqtrade/user_data/strategies/YujiResearchStrategies.py`, smoke backtest output
- **Action:** Run a single backtest with `--export trades` on Fluid + SmartMoney, log entry/exit signal counts, identify why signals never fire (threshold? indicator math? data shape?)
- **Output:** `ai-core/plays/notes/2026-05-19-stage1-diagnosis.md` with one paragraph per strategy
- **Acceptance:** Claude reads the diagnosis and writes a one-line root cause for each
- **Commit:** `chore(freqtrade): diagnose placeholder strategy signal silence`

### Stage 2 — Wire morning_brief into a dated research artifact
- **Owner:** Codex
- **Input:** TradingView MCP `morning_brief` tool, rules.json (paper-only research gate)
- **Action:** Write `ai-core/tradepractice/tools/capture_morning_brief.sh` that calls `morning_brief`, parses output, writes `ai-core/tradepractice/briefs/YYYY-MM-DD.md` with: chart symbol, bias, key levels, invalidation level, suggested timeframe
- **Output:** First brief file for 2026-05-19
- **Acceptance:** Brief exists, has all 5 fields, references at least one numeric level from the live chart
- **Commit:** `feat(tradepractice): capture daily morning brief from TradingView MCP`

### Stage 3 — Convert one brief into a Freqtrade primitive
- **Owner:** Codex (implementation), Claude (selection — which brief item becomes the primitive)
- **Input:** Brief file from Stage 2
- **Action:** Add one strategy class to `YujiResearchStrategies.py` that encodes a single bias as a Freqtrade signal. No additional indicators that weren't in the brief. Strategy must include a stop loss and a take profit derived from the brief's invalidation level.
- **Output:** New class `Yuji<BiasName>Strategy` + registered primitive in `ai-core/tradepractice/tools/prim_registry.json` with status `hypothesis`
- **Acceptance:** Smoke backtest runs without error and produces ≥ 1 trade over the existing 2026-03-20 → 2026-04-01 window
- **Commit:** `feat(strategies): add <BiasName> hypothesis from 2026-05-19 brief`

### Stage 4 — Walk-forward validate
- **Owner:** Codex
- **Input:** Strategy from Stage 3
- **Action:** Run `ai-core/tradepractice/tools/walk_forward.sh <BiasName>` over the historical window
- **Output:** Updated `walk_forward_results.csv` row + summary written to brief file
- **Acceptance:** Numeric output exists for all 6 gate criteria
- **Commit:** `test(walk-forward): run <BiasName> over historical window`

### Stage 5 — Gate decision
- **Owner:** Claude
- **Input:** Walk-forward results
- **Action:** Compare against gate. If PASS → promote primitive registry status to `backtested`, draft Stage 6 to swap into `challenger-a` slot. If FAIL → flip status to `anti-prim` with one-line reason.
- **Output:** Updated `prim_registry.json`
- **Acceptance:** Status reflects evidence; no manual override of gate
- **Commit:** `chore(prim): promote/demote <BiasName> per walk-forward evidence`

### Stage 6 (conditional — only if Stage 5 PASSES) — Paper-trade swap
- **Owner:** Codex (config edit), Claude (review)
- **Input:** Validated strategy
- **Action:** Update `freqtrade/user_data/config-challenger-a.json` to point at the new strategy. Restart container. Verify health via `freqtrade_mcp_health.sh`.
- **Output:** challenger-a now running the new strategy dry-run
- **Acceptance:** `freqtrade_mcp_health.sh` returns `OK` on all three lines
- **Commit:** `feat(freqtrade): swap challenger-a to <BiasName>`

## Coordination Protocol

1. Codex works from this file. Each stage ends with a Conventional Commit.
2. Codex never starts the next stage until Claude marks the previous one **accepted** in this file (`Stage N — ✅ accepted by Claude on YYYY-MM-DD`).
3. If Codex needs a decision that isn't in this file, it stops and writes a question into `ai-core/plays/notes/questions.md` for Claude to answer.
4. Never push without explicit user ask. Each stage = one commit. Don't bundle.

## Status

- Stage 1 — ✅ accepted by Claude on 2026-05-19
- Stage 2 — ✅ accepted by Claude on 2026-05-19
- Stage 3 — ✅ accepted by Claude on 2026-05-19
- Stage 4 — ✅ accepted by Claude on 2026-05-19
- Stage 5 — ❌ FAIL gate (Sharpe -3.81, CAGR -7.72%, 1/10 valid windows). Primitive demoted to anti-prim. Commit c320b474.
- Stage 6 — N/A (skipped because Stage 5 FAIL — no challenger swap)
