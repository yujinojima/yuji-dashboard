# Play — pivot-paper-observation-tooling

**Started:** 2026-05-21
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Build offline/local observation tooling for PivotBreakout paper/TradingView monitoring so quality-tier logs and review reports are ready before any paper launch.

## Why

Paper preparation is complete, but paper launch requires explicit Yuji approval. The next safe improvement is to build the logging/reporting tooling that would support paper observation if approved later.

Best-case upside:

```text
TradingView/manual observation or future paper signal
→ A+/A/B/C/D quality tier
→ append local signal/trade observation log
→ generate daily/weekly review by tier
→ make paper decision evidence-rich from day one
```

## Non-negotiables

- Preparation/tooling only; do not start paper/dry-run bot.
- No live trading.
- No exchange/API keys.
- No active bot config swaps.
- No live container starts/restarts.
- No network backfills.
- No remote push.
- Do not replace `data/primitive_scores.csv` or invent `final_score`.
- Quality tiers are observation labels, not execution approval.
- Every Codex stage ends with one Conventional Commit unless marked N/A.

## Inputs

- Approval packet:
  - `ai-core/plays/notes/2026-05-21-pivot-paper-approval-packet.md`
- Observation logging plan:
  - `ai-core/plays/notes/2026-05-21-pivot-paper-observation-logging.md`
- Live observation template:
  - `ai-core/plays/outputs/observation/pivot-live-observation-template.json`
- Tier tool:
  - `ai-core/tradepractice/tools/pivot_quality_tiers.py`
- Latest state/proxy artifacts:
  - `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
  - `ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv`

## Validation Gate

This play succeeds only if:

- Local CLI(s) can append manual/TradingView observations without starting a bot.
- Local CLI(s) can produce a review report from observations.
- Files are written only under `ai-core/plays/outputs/paper/` and notes under `ai-core/plays/notes/`.
- Every artifact clearly says research-only/no paper-live approval.
- No paper/live process is started.

## Stages

### Stage 1 — Observation tooling design
- **Owner:** Codex
- **Action:** Define exact CLI contract for appending observations and generating review summaries.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-observation-tooling-design.md`
- **Acceptance:** Defines commands, inputs, outputs, schemas, safety boundaries, and examples.
- **Commit:** `docs(observation): design pivot paper tooling`

### Stage 2 — Implement manual observation logger
- **Owner:** Codex
- **Action:** Build an offline CLI that validates a manual/TradingView observation JSON and appends to JSONL/CSV logs.
- **Output:** `ai-core/tradepractice/tools/pivot_paper_observation_log.py`
- **Acceptance:** Validates template fields; preserves research-only flags; writes local logs; syntax/help checks pass.
- **Commit:** `feat(observation): add pivot paper logger`

### Stage 3 — Implement observation review report
- **Owner:** Codex
- **Action:** Build or extend tooling to summarize logged observations by quality tier and pair/timeframe.
- **Output:** `ai-core/tradepractice/tools/pivot_paper_observation_report.py`
- **Acceptance:** Reads local observation logs; emits markdown/CSV summary; handles no-trade/manual-only rows.
- **Commit:** `feat(observation): add pivot paper review report`

### Stage 4 — Generate seed observation artifacts
- **Owner:** Codex
- **Action:** Use latest local BTC/ETH/SOL 4h context to create seed observation logs and a sample review.
- **Output:** `ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl`, `ai-core/plays/notes/2026-05-21-pivot-paper-seed-review.md`
- **Acceptance:** Seed rows are marked stale/local context and research-only; no bot launch.
- **Commit:** `test(observation): seed pivot paper observations`

### Stage 5 — Claude/OpenClaw checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Review tooling readiness and decide whether to ask again for paper launch approval or continue observation-only.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-observation-tooling-checkpoint.md`
- **Acceptance:** Clear recommendation with pros, current direction, next move, and approval boundary.

## Status

- Stage 1 — pending
- Stage 2 — pending
- Stage 3 — pending
- Stage 4 — pending
- Stage 5 — pending
