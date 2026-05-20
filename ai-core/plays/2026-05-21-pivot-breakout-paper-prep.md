# Play — pivot-breakout-paper-prep

**Started:** 2026-05-21
**Owner pair:** Claude/OpenClaw (planner/reviewer/gatekeeper) + Codex (implementer)
**Target:** Prepare, but do not launch, a dry-run/paper-trading approval packet for `YujiPivotBreakoutStrategy` 4h with quality-tier observation logging.

## Why

The quality-tier observation play produced strong separation:

```text
A+ : 22 trades | +60.61% | PF 7.19 | win 90.91%
A  : 32 trades | +36.46% | PF 2.45 | win 75.00%
B  : 25 trades | +24.31% | PF 2.10 | win 80.00%
C  : 59 trades | -0.69%  | PF 0.99 | win 66.10%
D  : 30 trades | -37.06% | PF 0.52 | win 50.00%
```

The next best step is to prepare the exact dry-run/paper setup and approval packet, not start paper automatically.

## Best-case upside

A paper setup lets us observe whether the historical A+/A/B tier separation holds forward in live conditions while risking no capital:

```text
PivotBreakout 4h signal
→ state/proxy quality tier
→ paper observation log
→ forward evidence
→ later decision on sizing/filtering/live
```

## Non-negotiables

- Read `ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md` before crypto/Freqtrade decisions.
- Preparation only; do not start paper/dry-run bot.
- No live trading.
- No exchange/API key use.
- No active bot config swaps.
- No live container starts/restarts.
- No network backfills.
- No remote push.
- Do not replace `data/primitive_scores.csv` or invent `final_score`.
- Quality tiers are observation labels, not execution approval.
- Every Codex stage ends with one Conventional Commit unless marked N/A.

## Proposed paper candidate

- Strategy: `YujiPivotBreakoutStrategy` as baseline signal source.
- Observation/tiering: quality-tier tooling from `pivot-breakout-quality-tier-observation`.
- Timeframe: `4h`.
- Pairs: BTC/USDT, ETH/USDT, SOL/USDT.
- Mode: dry-run/paper only, after explicit Yuji approval.
- Initial behavior: observe all baseline signals and label A+/A/B/C/D. Do not automatically block based on tier in first paper phase.

## Validation Gate

This play succeeds only if it creates an approval-ready packet containing:

- exact strategy/config recommendation
- proposed dry-run config diff or copy
- stake/wallet assumptions
- quality-tier logging plan
- kill-switches
- review cadence
- exact start/stop/rollback commands
- risks/caveats
- explicit approval checklist

No paper process may be started in this play.

## Stages

### Stage 1 — Paper setup requirements and approval checklist
- **Owner:** Codex
- **Action:** Define exact paper-prep requirements, approval checklist, and safety boundaries.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-paper-requirements.md`
- **Acceptance:** Includes what Yuji must approve before launch and what remains prohibited.
- **Commit:** `docs(paper): define pivot approval checklist`

### Stage 2 — Draft dry-run config plan
- **Owner:** Codex
- **Action:** Inspect existing Freqtrade config and draft a safe paper/dry-run config plan or non-active config copy.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-paper-config-plan.md` and, only if safe, `freqtrade/user_data/config-pivot-paper-draft.json`
- **Acceptance:** Does not touch active config; secrets omitted; dry_run true; conservative stake assumptions documented.
- **Commit:** `docs(paper): draft pivot dry-run config`

### Stage 3 — Observation logging plan
- **Owner:** Codex
- **Action:** Design how quality tiers, state/proxy fields, and paper outcomes would be logged during dry-run.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-paper-observation-logging.md`
- **Acceptance:** Defines files/fields/review cadence; integrates TradingView/manual observation template; no execution.
- **Commit:** `docs(paper): design quality-tier logging`

### Stage 4 — Operator runbook and rollback
- **Owner:** Codex
- **Action:** Produce exact runbook for start/stop/status/log review if Yuji later approves launch.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-paper-runbook.md`
- **Acceptance:** Commands are explicit, reversible, dry-run only, and separated from approval command; includes kill-switches.
- **Commit:** `docs(paper): write pivot dry-run runbook`

### Stage 5 — Claude/OpenClaw approval packet checkpoint
- **Owner:** Claude/OpenClaw
- **Action:** Review all prep artifacts and produce final yes/no recommendation for whether to ask Yuji for paper launch approval.
- **Output:** `ai-core/plays/notes/2026-05-21-pivot-paper-approval-packet.md`
- **Acceptance:** Clear recommendation, pros, current direction, exact approval request, and explicit no-action-until-approved boundary.

## Status

- Stage 1 — ✅ accepted by Claude/OpenClaw on 2026-05-21
- Stage 2 — ✅ accepted by Claude/OpenClaw on 2026-05-21
- Stage 3 — ✅ accepted by Claude/OpenClaw on 2026-05-21
- Stage 4 — ✅ accepted by Claude/OpenClaw on 2026-05-21
- Stage 5 — ✅ accepted by Claude/OpenClaw on 2026-05-21
