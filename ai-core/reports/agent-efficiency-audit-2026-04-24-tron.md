# Agent Efficiency Audit — 2026-04-24

**Auditor:** Tron (with Behaviour Manager findings)
**Scope:** All 27 agents in `ai-core/agents/`
**Total lines today:** 4,411 → **recommended:** ~2,800 (~36% cut)

## Summary

Every agent except `dashboard-designer` carries a 20–25 line "Logging & Review Compliance" appendix (most have it pasted TWICE — a short form and a "Mandatory" form). That protocol was deployed on 2026-04-07 and has been dead since: `behaviour-audits.log`, `regressions.jsonl`, `score-adjustments.jsonl` are empty; `agent-events.jsonl` and `review-events.jsonl` have one seed line each from deployment day; the 2026-04-07 review is still `awaiting_review`. No agent and no human has logged anything in 17 days. Beyond the logging corpse, three other patterns recur: (1) reviewer scope overlap — `code-reviewer` re-implements 80% of `typescript-reviewer`, `security-reviewer`, and `database-reviewer`; (2) builder agents carry redundant "Revenue Infrastructure Priority" / "Ship Revenue Features First" blocks that duplicate the workspace-level Revenue Mandate in `CLAUDE.md`; (3) `performance-optimizer` is a 470-line reference skill masquerading as an agent. Net effect: the agent pool reads 60% persona, 40% ritual — and the ritual is unenforced.

## Agent Table

| Agent | Current | Recommended | Primary issue |
|---|---|---|---|
| architect | 235 | 180 | Dup logging block + generic ADR/checklist bloat |
| backend-builder | 120 | 85 | Dup logging + "Revenue Infrastructure Priority" duplicates workspace rule |
| behaviour-manager | 242 | 220 | Owns the dead protocol — needs rewrite not trim |
| build-error-resolver | 138 | 95 | Dup logging + generic TSC hints duplicate typescript-reviewer |
| code-reviewer | 261 | 140 | Overlaps typescript-reviewer, security-reviewer, database-reviewer |
| content-strategist | 96 | 75 | Dup logging block only |
| copywriter | 118 | 95 | Dup logging block only |
| dashboard-designer | 91 | 91 | Clean — keep as-is |
| database-reviewer | 115 | 90 | Dup logging block only |
| director | 119 | 95 | Dup logging block only |
| doc-updater | 131 | 90 | Dup logging + generic codemap template bloat |
| e2e-runner | 131 | 95 | Dup logging block only |
| epistem | 117 | 95 | Dup logging block only |
| fitness-coach | 136 | 110 | Dup logging block only |
| frontend-builder | 102 | 75 | Dup logging + "Ship Revenue Features First" duplicates workspace rule |
| ideator | 193 | 150 | Dup logging + 25-line relationship-to-other-agents diagram |
| money-maker | 156 | 135 | Has only "Mandatory" block (no dup) — just trim the block |
| performance-optimizer | 470 | 120 | See split plan below |
| planner | 236 | 150 | Dup logging + 80-line worked Stripe example belongs in a skill |
| refactor-cleaner | 109 | 85 | Dup logging block only |
| researcher | 131 | 105 | Dup logging block only |
| security-reviewer | 132 | 100 | Dup logging block only |
| social-media-manager | 120 | 95 | Dup logging block only |
| tdd-guide | 115 | 80 | Dup logging + "v1.8 Eval-Driven TDD Addendum" unreferenced |
| tron | 219 | 175 | Logging enforcement section (lines 170–187, 211–220) is dead |
| typescript-reviewer | 136 | 110 | Dup logging block only |
| ux-researcher | 118 | 95 | Dup logging block only |
| video-producer | 124 | 100 | Dup logging block only |

## Per-Agent Diffs (≥20 line trim potential)

### architect (235 → 180, cut 55)
- Remove `> ## Logging & Review Compliance` (lines 214–224, 11 lines).
- Remove `> ## Mandatory: Logging & Review Compliance` (lines 227–235, 9 lines).
- Remove `> ## Project-Specific Architecture (Example)` block (lines 186–209) — describes a generic AI-SaaS stack with no relation to any real project.
- Trim `> ## Architectural Principles` — five sub-headed lists that restate Robert Martin basics (lines 47–82).

### backend-builder (120 → 85, cut 35)
- Remove both logging blocks (lines 99–120, 22 lines).
- Remove `> ## Revenue Infrastructure Priority` (lines 66–78) — duplicates workspace CLAUDE.md Revenue Mandate verbatim.

### build-error-resolver (138 → 95, cut 43)
- Remove both logging blocks (lines 117–138, 22 lines).
- Remove `> ## Quick Recovery` nuclear/reinstall snippets (lines 83–95) — belongs in a skill, not an agent persona.
- Trim `> | Error | Fix |` table (lines 46–56) down to a two-line pointer "for common TS fixes, see typescript-reviewer."

### code-reviewer (261 → 140, cut 121)
- Remove both logging blocks (lines 240–261, 22 lines).
- Remove `> ### Security (CRITICAL)` section (lines 32–60) — fully duplicated in security-reviewer with the same bad/good examples.
- Remove `> ### React/Next.js Patterns` and `> ### Node.js/Backend Patterns` (lines 98–157) — duplicated in typescript-reviewer HIGH section.
- Retarget this agent: "orchestrator that routes to the right specialist reviewer." Keep the confidence filter, severity table, and output format.

### doc-updater (131 → 90, cut 41)
- Remove both logging blocks (lines 110–131, 22 lines).
- Remove `> ### 4. Codemap Format` template (lines 52–74) — belongs in the codemap skill.

### frontend-builder (102 → 75, cut 27)
- Remove both logging blocks (lines 81–102, 22 lines).
- Remove `> ## Ship Revenue Features First` (lines 48–60) — duplicates workspace Revenue Mandate.

### ideator (193 → 150, cut 43)
- Remove both logging blocks (lines 172–193, 22 lines).
- Remove `> ## Relationship to Other Agents` ASCII diagram (lines 111–129) — references "Behaviour Analyst" which was renamed to Behaviour Manager months ago. The diagram is wrong and decorative.

### planner (236 → 150, cut 86)
- Remove both logging blocks (lines 215–236, 22 lines).
- Remove `> ## Worked Example: Adding Stripe Subscriptions` (lines 101–178) — 78-line Stripe plan has nothing to do with the persona's role, belongs in a skill.

### tdd-guide (115 → 80, cut 35)
- Remove both logging blocks (lines 94–115, 22 lines).
- Remove `> ## v1.8 Eval-Driven TDD Addendum` (lines 82–91) — references pass@1/pass@3 evals that don't exist in any project here.

### tron (219 → 175, cut 44)
- Remove `> ## Logging & Review Enforcement` (lines 170–187, 18 lines) — my own dead enforcement text. Nobody to enforce against.
- Remove `> ## Mandatory: Logging & Review Compliance` (lines 211–220, 10 lines).
- Keep Parallel Builder Execution section — still actively used.

### performance-optimizer — see dedicated split plan below.

### behaviour-manager (242 → 220, cut 22)
- Remove `> ## Mandatory: Logging & Review Compliance` (lines 234–242, 9 lines) — this agent OWNS the protocol, it's circular.
- Trim `> ### Logging & Review Compliance (continuous)` (lines 143–153) from 11 lines down to 2 lines pointing at the new rule.
- Do NOT trim the Operator Rubric — that's the one actively producing the weekly reports.

### Everything else with only dup logging (22 lines each)
`content-strategist, copywriter, database-reviewer, director, e2e-runner, epistem, fitness-coach, money-maker, refactor-cleaner, researcher, security-reviewer, social-media-manager, typescript-reviewer, ux-researcher, video-producer` — delete both `> ## Logging & Review Compliance` and `> ## Mandatory: Logging & Review Compliance` sections. (money-maker has only one block, delete that one.)

## Logging Protocol Recommendation

**REPLACE.** The current spec asks every agent, on every significant action, to write structured JSONL to 5 separate log files and route through a 3-stage review chain (Application → Director → Behaviour Manager). Result across 17 days: 1 seed entry, 0 reviews completed. The protocol is too expensive for the value — agents don't log because logging costs more than the observation is worth, and the review chain never executes because nobody is the subject/object relationship owner.

**New cadence — one line, one trigger, one file:**

```
When a code-producing agent produces a git commit, append ONE line to
ai-core/logs/commits.jsonl:
  {timestamp, project, agent, commit_sha, story_id, revenue_tag}
Nothing else logs anywhere. No review chain. No per-session events.
```

Justification: commits are already an objective, observable signal. Ralph loops produce them, builder agents produce them. One event per commit is ~5/day workspace-wide — a volume Behaviour Manager can actually scan weekly. The review chain (Application Review → Director Review) is replaced by the existing `code-reviewer` / `security-reviewer` agent invocations already in the workflow — those produce their own output and don't need a JSONL ceremony. Delete `agent-events.jsonl`, `review-events.jsonl`, `behaviour-audits.log`, `regressions.jsonl`, `score-adjustments.jsonl`. Rewrite `ai-core/rules/agent-logging-review.md` to this one-liner spec, or delete it.

Agent-side change: replace the 22-line duplicate block in every agent with a single line: `**Logging:** After any git commit, append one line to ai-core/logs/commits.jsonl.` Non-commit-producing agents (director, ideator, researcher, epistem, ux-researcher, fitness-coach, content-strategist) drop the line entirely.

## performance-optimizer Split Plan

This file is 470 lines and is the outlier. Reading it: lines 85–306 (~220 lines) are a reference manual — algorithmic complexity tables, React anti-patterns with bad/good code, bundle analysis, SQL query examples, network patterns, memory leak patterns. That is not a persona. That is a skill document with an agent header stapled on.

**Split:**

1. **Keep as agent** (~120 lines): Role, Core Responsibilities, Analysis Commands, Performance Review Workflow (sections 1–2 only — Critical Indicators table + Algorithmic Analysis table), When to Run, Red Flags, Success Metrics.

2. **Extract to new skill** `performance-optimization` under `ai-core/skills/` or reference existing ECC skills (~220 lines extracted):
   - React Performance Optimization (lines 89–133) → already covered by ECC `frontend-patterns`.
   - Bundle Size Optimization (lines 134–172) → already covered by ECC `nextjs-turbopack` / `bun-runtime`.
   - Database & Query Optimization (lines 173–207) → already covered by ECC `postgres-patterns` (and duplicates database-reviewer's content).
   - Network & API Optimization (lines 208–252) → partially in ECC `backend-patterns`.
   - Memory Leak Detection (lines 253–322) → could live in ECC `frontend-patterns` or a new narrow skill.

3. **Delete** (lines 322–418 + 444 + logging blocks): Lighthouse CLI snippets, web-vitals JS snippet, performance report template, logging blocks. These are either one-line commands people can look up or belong nowhere.

**Net:** 470 → 120 as an agent, the extracted material gets covered by existing ECC skills that the agent can reference instead of inlining. Match the band of other review agents (code-reviewer ~140, typescript-reviewer ~110, security-reviewer ~100).

## Notes on Post-2026-04-10 Drift

None of the agents still reference "ALLOK8R.html is the source of truth" — that framing lives only in ALLOK8R's project CLAUDE.md. `frontend-builder.md` line 38 says "Match ALLOK8R.html exactly — no creative interpretation," which is now wrong per the 2026-04-10 update. Change to: "Match existing `/allok8r` patterns; use ALLOK8R.html as visual reference only."

`backend-builder.md` line 38 says "Match functionality implied by ALLOK8R.html" — same fix: "Match existing `/allok8r` patterns; consult ALLOK8R.html only when no Next.js equivalent exists."

Two lines. Fix those when you cut the logging blocks.
