# Play — tradingview-live-practice

**Started:** 2026-05-20
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Build a safe, research-only TradingView live-practice bridge that lets us practice market-state-driven strategy decisions from TradingView-style market context — without placing trades, restarting live containers, or touching exchange/wallet credentials.

## Why

The state-aware allocator prototype proved that local Binance labels plus the prim-state performance matrix can produce explainable allow/block/weight recommendations. The next leverage point is to also accept *external* TradingView-style market observations (manual or MCP-derived) as inputs, then run them through the same brain to practice live decisions.

This is the bridge from offline backtest evidence toward a future regime-aware YujiStrategy without touching live execution surfaces.

## Best-case upside

```text
TradingView / current market context
  → TradingView state input (manual or MCP)
  → practice logger
  → state-aware allocator decision (allow / block / boost / down-weight)
  → research-only practice log + markdown summary
  → later: paper validation once Yuji approves
```

If this works the workflow stops being "guess at strategy from the chart" and becomes "TradingView scouts the state, the allocator votes, we log the hypothetical decision and learn from it."

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Freqtrade remains the validator/execution engine; TradingView/state labels stay *context features* only.
- `data/primitive_scores.csv` / locked `final_score` remains the promotion/ranking layer.
- This prototype is research-only and must not place trades.
- No live/paper trading, no container restarts, no exchange/wallet keys, no browser automation,
  and no pushes without explicit Yuji approval.
- Never print secrets, `.env`, exchange keys, wallet keys, or live trading credentials.
- Offline/local only. No network calls.
- Every event is tagged `"mode": "research_only_no_trade"`.
- Every stage should end with one Conventional Commit unless marked N/A.

## Validation Gate

This play succeeds only if all are true:

- A documented TradingView-style state input schema exists with deterministic field semantics.
- A research-only practice logger validates that schema and appends events to a JSONL practice log.
- Every event is tagged research-only and carries allocator-decision placeholders.
- Allocator output (from the state-aware allocator) can be paired with each event by `ts` + `symbol` + `timeframe`.
- No trades, container changes, or exchange/wallet calls occur at any stage.
- A final checkpoint recommends whether to wire paper validation, more inputs, or stop.

## Stages

### Stage 1 — TradingView state input schema + practice logger
- **Owner:** Codex
- **Action:** Define the TradingView state input JSON schema (manual or MCP-derived) and build a research-only practice logger that validates input, appends to a JSONL practice log, and updates a markdown summary.
- **Outputs:**
  - `ai-core/plays/outputs/tradingview-practice/tradingview_state_input.example.json`
  - `ai-core/tradepractice/tools/tradingview_practice_logger.py`
  - `ai-core/plays/notes/2026-05-20-tradingview-live-practice.md`
- **Acceptance:**
  - Logger compiles with `python3 -m py_compile`.
  - Running the logger against the example JSON appends an event to `ai-core/plays/outputs/tradingview-practice/practice-log.jsonl` and refreshes the markdown summary.
  - Event carries `"mode": "research_only_no_trade"` and allocator-decision placeholders (`strategy_candidate`, `prim_proxy`, `allocator_decision`, `reason`, `confidence`, `no_trade_boundary`).
  - No network calls, no secrets, no live trading.
- **Commit:** `chore(tradingview): scaffold live practice logger`

### Stage 2 — Practice decision logger ↔ allocator wiring
- **Owner:** Codex (after Stage 1 acceptance)
- **Action:** Add an optional adapter that calls the state-aware allocator (offline) using the TradingView state input as a "current state" override, then merges the allocator decision into the practice event before logging.
- **Outputs:**
  - update to `ai-core/tradepractice/tools/tradingview_practice_logger.py`
  - `ai-core/plays/outputs/tradingview-practice/practice-allocator-merge.example.json`
- **Acceptance:** Logger can either run in "manual" mode (placeholders only) or "allocator-merge" mode (decision filled from allocator output). Allocator-merge mode never touches network, never trades.
- **Commit:** `feat(tradingview): merge allocator decisions into practice log`

### Stage 3 — Integration with state-aware allocator output
- **Owner:** Codex (after Stage 2 acceptance)
- **Action:** Generate a combined research report that joins practice events with the existing allocator decisions JSON/markdown so the operator can see "TradingView state → allocator vote → hypothetical decision" rows over a session.
- **Outputs:**
  - `ai-core/plays/outputs/tradingview-practice/practice-report.md`
  - `ai-core/plays/outputs/tradingview-practice/practice-report.json`
- **Acceptance:** Report covers each practice event with state, allocator decision, confidence, low-n caveats, and an explicit `no_trade_boundary` note.
- **Commit:** `test(tradingview): build practice ↔ allocator report`

### Stage 4 — Paper/live approval checkpoint (no live execution)
- **Owner:** Claude/OpenClaw
- **Action:** Review the practice log + combined report. Decide whether to (a) keep collecting more practice events, (b) propose paper validation terms for Yuji approval, or (c) stop. Live execution is **not** an option at this stage.
- **Output:** `ai-core/plays/notes/2026-05-20-tradingview-live-practice-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, next move, and explicit approval boundary. Must restate that paper or live trading requires explicit Yuji approval for strategy class, config, dry-run/live mode, stake/wallet size, kill-switch rules, container behaviour, and notification routing.
- **Commit:** N/A unless documentation changes.

## Coordination Protocol

1. Codex works from this file. Each stage ends with a Conventional Commit unless marked N/A.
2. Codex never starts the next stage until Claude/OpenClaw marks the previous one accepted.
3. If Codex needs a decision that is not in this file, it stops and writes a question into `ai-core/plays/notes/questions.md`.
4. Never push without explicit user ask.
5. Never print secrets, API keys, `.env`, exchange keys, wallet keys, or live trading credentials.
6. No live trading container restarts, browser automation, or config swaps without explicit user approval.

## Status

- Stage 1 — ✅ accepted on 2026-05-20 (scaffold committed at `a9dc1805`)
- Stage 2 — ✅ accepted on 2026-05-20 (allocator-merge committed at `c2a6f02a`)
- Stage 3 — ✅ accepted on 2026-05-20 (combined report committed at `e01bcf03`)
- Stage 4 — pending
- Session prep (2026-05-20): order-flow playbook + manual-input template shipped;
  TradingView Desktop CDP path blocked on `chrome-sandbox` setuid bit
  (`sudo chmod 4755 /opt/TradingView/chrome-sandbox`). Until that's fixed,
  use TradingView web in the default browser and the manual JSON template;
  see `2026-05-20-tradingview-launch-fix.md` and
  `2026-05-20-tradingview-order-flow-playbook.md`.
