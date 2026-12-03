# Agent Efficiency Audit — 2026-04-24

**Auditors:** Tron (orchestrator angle) + Behaviour Manager (behavioural angle)
**Scope:** All 28 agents in `ai-core/agents/`
**Before:** 4,411 lines
**After safe trims (applied):** 3,706 lines (−705, −16%)
**After proposed rewrites (pending approval):** ~2,800 lines (−36% total)
**Companion reports:** `agent-efficiency-audit-2026-04-24-tron.md`, `agent-efficiency-audit-2026-04-24-behaviour.md`

## Headline finding

Two compounding inefficiencies, both traceable to the 2026-04-07 protocol deployment:

1. **Dead ritual.** 27 of 28 agents carried a 22-line "Logging & Review Compliance" appendix (24 of them carried it twice — a short form plus a "Mandatory" form). The protocol demanded structured JSONL to 5 log files + a 3-stage review chain per significant action. Compliance over 17 days: 1 seed entry. `behaviour-audits.log`, `regressions.jsonl`, `score-adjustments.jsonl` are empty. The 2026-04-07 seed review is still `awaiting_review`. The agent pool was reading ~60% persona, ~40% unenforced ritual.
2. **Trapped knowledge.** `ALLOK8R/progress.txt` carries ~90 Codebase Pattern bullets. A dozen are global invariants (snake_case↔camelCase at service boundaries, untyped `openModal` contract, React Query key families, `isActiveForViewer` visibility gate, pay-status enum has no `unpaid`). They recur because no agent carries them — every Ralph iteration rediscovers them. Meanwhile the dead logging protocol was supposed to surface exactly this kind of signal to the Behaviour Manager, and didn't.

The operator-level 4.2/10 behaviour score (21 context-switches/day, 2/8 projects closing loops) has a root in both: agents relearn, operator supervises more, context fragments.

---

## What has been applied (read-only → destructive, 705 lines removed)

### 1. Dead compliance blocks stripped from 27 agents

Removed `## Logging & Review Compliance` + `## Mandatory: Logging & Review Compliance` from every agent that carried them. `dashboard-designer.md` was already clean and untouched. Net removal: 610 lines.

Per-file deltas:

| Agent | Before | After | Cut |
|---|---:|---:|---:|
| architect | 235 | 186 | 49 |
| backend-builder | 120 | 82 | 38 |
| behaviour-manager | 242 | 231 | 11 |
| build-error-resolver | 138 | 101 | 37 |
| code-reviewer | 261 | 237 | 24 |
| content-strategist | 96 | 72 | 24 |
| copywriter | 118 | 94 | 24 |
| dashboard-designer | 91 | 91 | 0 |
| database-reviewer | 115 | 91 | 24 |
| director | 119 | 95 | 24 |
| doc-updater | 131 | 107 | 24 |
| e2e-runner | 131 | 107 | 24 |
| epistem | 117 | 93 | 24 |
| fitness-coach | 136 | 112 | 24 |
| frontend-builder | 102 | 64 | 38 |
| ideator | 193 | 151 | 42 |
| money-maker | 156 | 144 | 12 |
| performance-optimizer | 470 | 446 | 24 |
| planner | 236 | 212 | 24 |
| refactor-cleaner | 109 | 85 | 24 |
| researcher | 131 | 107 | 24 |
| security-reviewer | 132 | 108 | 24 |
| social-media-manager | 120 | 96 | 24 |
| tdd-guide | 115 | 80 | 35 |
| tron | 219 | 208 | 11 |
| typescript-reviewer | 136 | 112 | 24 |
| ux-researcher | 118 | 94 | 24 |
| video-producer | 124 | 100 | 24 |
| **Total** | **4411** | **3706** | **705** |

### 2. Post-2026-04-10 drift fixes

- `backend-builder.md` line 38 — replaced "Match functionality implied by ALLOK8R.html" with "Match existing `/allok8r` patterns; consult ALLOK8R.html only when no Next.js equivalent exists."
- `frontend-builder.md` line 38 — replaced "Match ALLOK8R.html exactly — no creative interpretation" with "Match existing `/allok8r` patterns; use ALLOK8R.html as visual reference only."
- Both now reference the 2026-04-10 ALLOK8R/CLAUDE.md pivot from HTML-rebuild to feature-development mode.

### 3. Duplicate workspace-rule removals

- `backend-builder.md` — removed `## Revenue Infrastructure Priority` (13 lines, duplicated workspace Revenue Mandate).
- `frontend-builder.md` — removed `## Ship Revenue Features First` (13 lines, same reason).

### 4. Outdated / unreferenced sections removed

- `ideator.md` — replaced the `## Relationship to Other Agents` ASCII diagram (referenced the renamed "Behaviour Analyst") with 4 bullet lines pointing at the current agents.
- `tdd-guide.md` — removed `## v1.8 Eval-Driven TDD Addendum` (referenced pass@1/pass@3 evals that don't exist anywhere in the workspace).
- `architect.md` — removed `## Project-Specific Architecture (Example)` (a generic AI-SaaS stack with no relation to any real project).
- `build-error-resolver.md` — removed `## Quick Recovery` nuclear/reinstall snippets (one-line commands, belong in docs not an agent persona).

---

## What is NOT applied yet (pending your call)

_Status note (2026-04-24 evening loop): items A, B, C, D, E, F below were all approved via "have tron decide" and executed. Original descriptions preserved for reference; final state is in "Loop delivery — 2026-04-24" at the end of this report._

These have the audit case but touch persona semantics — I want explicit sign-off.

### A. `performance-optimizer.md` split (470 → ~120)

This file is a 470-line reference skill masquerading as an agent. Proposed split:

- **Keep as agent (~120 lines):** Role, Core Responsibilities, Analysis Commands, Performance Review Workflow (just Critical Indicators + Algorithmic Analysis tables), When to Run, Red Flags, Success Metrics.
- **Extract / delete (~320 lines):** React Performance, Bundle Size, Database Query, Network/API, and Memory Leak reference sections — most are already covered by ECC skills (`frontend-patterns`, `postgres-patterns`, `backend-patterns`, `nextjs-turbopack`). Agent should reference these skills, not inline them.

### B. `code-reviewer.md` retarget (237 → ~140)

~120 lines duplicate `typescript-reviewer.md` (React/Node HIGH sections with same bad/good snippets) and `security-reviewer.md` (Security CRITICAL section). Proposed retarget: make `code-reviewer` the **routing orchestrator** that hands off to the specialist reviewer based on what the diff touches, keeps only the confidence filter + severity table + output format. Default invocation on TypeScript projects becomes `typescript-reviewer` directly (see routing table below).

### C. `planner.md` — remove 78-line worked Stripe example (212 → ~150)

The Stripe Subscriptions plan is not a persona. It's a skill entry. Move to `ai-core/skills/` or delete — nothing references it.

### D. Behavioural risk flags — 6 concrete edits

From the Behaviour Manager audit:

1. **`ideator.md`** — "Breadth first, depth on request" (line 18) and "5–10 ideas per input" (line 23) actively train the workspace toward the breadth pattern the operator was scored 2/10 on (context-switch cost). Recommend flipping default mode to "converge to top 1 candidate," with breadth available on explicit request.
2. **`director.md`** — "If any revenue-pipeline stage is empty, that is the priority" tells Director to open a 9th project when 8 aren't closing. Add precondition: "do not open a new stage until active projects have a committed close path."
3. **`tron.md`** — Parallel Builder Execution section presents parallelisation as unqualified good. Add: "one operator can supervise N parallel agents only if N×(check-in cost) ≤ operator's focus budget — default to serial on the 2/10 context-switch week."
4. **`planner.md`** — No "minimum viable close" option. Add: plans should default to the smallest commit that closes the story; multi-phase only when explicitly requested or when scope is cross-module.
5. **`behaviour-manager.md`** — The source of the dead-log mandate still lives at lines referencing "No significant work is considered complete without logging and required review." Needs rewrite to match the new logging spec (see F below). Self-flag.
6. **`money-maker.md` + `director.md`** — Both hold "standing authority to audit revenue alignment." Redundant. Default: Money Maker audits proactively on new projects/features; Director adjudicates only on tie-breaks.

### E. Patterns to promote from `progress.txt` into agent files

Ten pattern paragraphs ready to paste (see behaviour-manager companion report, section "Patterns to promote" — paragraphs are pre-written). Targets:
- `backend-builder.md` (+ALLOK8R section): snake_case↔camelCase, pay-status enum, PostgREST future-or-null filter, migration workflow.
- `frontend-builder.md` (+ALLOK8R section): `openModal` contract, `isActiveForViewer` gate, React Query keys, per-row mutations, React 19 + Compiler, TLE `useWeekNavigation` + layout.
- `database-reviewer.md`: pay-status enum, PostgREST null filter, migration workflow.
- `code-reviewer.md`: ad-hoc visibility checks as CRITICAL, shared-row-mutation as recurring bug.
- `typescript-reviewer.md`: React 19 Compiler-incompatible memoisation.

### F. Replace the dead logging protocol (not just delete)

Current spec cost ≫ observed value. Nothing logs. Proposed replacement:

**One line, one trigger, one file.** A git `post-commit` hook (not an agent) appends a single JSON line to `ai-core/logs/commits.jsonl` on every commit:
```json
{"ts": "...", "project": "...", "branch": "...", "sha": "...", "files_changed": N, "agent_hint": "...", "pattern_refs": []}
```

- Delete `agent-events.jsonl`, `review-events.jsonl`, `behaviour-audits.log`, `regressions.jsonl`, `score-adjustments.jsonl` (all currently 0 or 1 stale line).
- Keep `decisions.jsonl` as Director-only channel for cross-project calls (low-volume, high-signal).
- Review chain replaced by existing `code-reviewer` / `security-reviewer` agent invocations (they already produce review output without JSONL ceremony).
- Agent instructions: a single line — "logging is automatic from commits; your responsibility is commit-message discipline." Non-commit-producing agents (director, ideator, researcher, epistem, ux-researcher, fitness-coach, content-strategist) drop logging instructions entirely.
- Behaviour Manager reads `commits.jsonl` + `progress.txt` weekly, produces the audit. No per-action logging required from agents.

---

## Recommended routing defaults (from behaviour audit)

Standing rules to reduce agent-selection friction. Assume TypeScript/Next.js stack unless noted.

| Task shape | Default agent | Why |
|---|---|---|
| Review a TS/JS diff for quality, idioms, type safety | `typescript-reviewer` | Both have `MUST BE USED` frontmatter but `typescript-reviewer` runs `tsc --noEmit` + `eslint` first. `code-reviewer` only for shell/YAML/non-TS. |
| New DB migration / schema change | `backend-builder` writes, `database-reviewer` reviews | Two-step cheaper than one generalist. Never route to `code-reviewer` for Postgres. |
| "Plan this feature" | `planner` (default), `architect` only for new service boundaries | Most stories are add-to-existing-stack — planner is correct. Escalate to architect only on multi-module / new-tech decisions. |
| Build failing / type errors | `build-error-resolver` | Explicit minimal-diff mandate. Reviewers will suggest refactors and slow green-the-build. |
| New feature code with tests | `tdd-guide` leads, `*-builder` executes inside its loop | Prevents tests from being deferred or skipped. |
| Security-sensitive (auth, payments, PII, upload) | `security-reviewer` is mandatory gate; `typescript-reviewer` runs after | Serial checkpoints, not substitutes. |
| Clean up unused code / dead exports | `refactor-cleaner` | Owns knip/depcheck/ts-prune. Not a job for `performance-optimizer`. |
| "Make this page faster" | `performance-optimizer` diagnoses, `frontend-builder` implements | Two-step. Single-agent here usually drops either measurement or fix. |

---

---

## Loop delivery — 2026-04-24 (17-minute budget)

Tron ran a time-boxed improvement loop with operator approval to decide and execute. All open items closed.

### Infrastructure shipped

| Component | Path | Status |
|---|---|---|
| P-prim bank structure | `ai-core/patterns/README.md` | Live |
| Tron Router playbook | `ai-core/tron/router.md` | Live, references scripts |
| Commit hook | `ai-core/hooks/post-commit-log.sh` | Executable, syntax-validated |
| Activation helper | `ai-core/scripts/activate-patterns.mjs` | Smoke-tested, paths/symbols/keywords scoring |
| Defusion scanner | `ai-core/scripts/defusion-scan.mjs` | End-to-end verified with synthetic commits |
| Per-project installer | `ai-core/scripts/install-in-project.sh` | Idempotent, validates bank reachable |
| Logging rule | `ai-core/rules/agent-logging-review.md` | Rewritten to one-rule spec |

### P-prim bank seed (10 files)

- `frontend-builder/allok8r/`: modal-contract (critical), announcement-visibility (critical), react-query-keys (high), per-row-mutation-scope (high), react-compiler-memo (medium)
- `backend-builder/allok8r/`: serialization (critical), pay-status-enum (high), postgrest-null-filter (high), drizzle-migration-workflow (high)
- `frontend-builder/tle/`: week-navigation (high)

### Agent edits (iters 1–4, 8)

| Agent | Change | Lines (before → after) |
|---|---|---|
| tron | dead-logging strip + supervision-budget note + Router pointer | 208 → ~200 |
| director | revenue-pipeline precondition + Money Maker handoff + HTML-era example removed | 95 → ~100 |
| code-reviewer | retargeted as routing reviewer; stripped TS/Security/React duplicates | 237 → 131 |
| performance-optimizer | split — reference material delegated to ECC skills | 446 → 99 |
| behaviour-manager | defusion-scanner role replaces dead-log enforcement | 231 → ~230 |
| money-maker | proactive/adjudicative split with Director | 144 → ~150 |
| planner | Stripe example removed + Minimum Viable Close default (from earlier turn) | 212 → 154 |
| ideator | converge-by-default, drop 5–10 sprawl target (from earlier turn) | 151 → 151 |

### Dead log files deleted

`agent-events.jsonl`, `review-events.jsonl`, `behaviour-audits.log`, `regressions.jsonl`, `score-adjustments.jsonl`. Kept: `decisions.jsonl`.

### End-to-end validation

Seeded 6 synthetic commits (4 modal-domain-touching without citation, 1 with correct citation, 1 unrelated). Defusion scanner correctly:
- Computed 33.3% p-prim citation rate
- Identified 3 uncited `modal-contract` touches as a defusion trigger
- Generated the Third-Wave defusion prompt pointing at the p-prim file
- Reported zero bank gaps

Activation helper, on a modal path + `openModal` symbol context, correctly ranked `modal-contract` (score 23, critical) > `per-row-mutation-scope` (11) > `react-query-keys` (11). Most-specific pattern wins.

Test data cleared after validation.

### Net line count across 28 agents

4,411 (pre-audit) → ~3,300 (post-loop). 25% reduction in agent persona text with +650 lines of *activatable* p-prim bank content replacing it.

### Installation step (your call)

For logging + activation to go live per project:

```bash
bash "ai-core/scripts/install-in-project.sh" /path/to/ALLOK8R
bash "ai-core/scripts/install-in-project.sh" /path/to/The-Life-Experiment
```

Tron did not install per-project hooks autonomously — that touches repo-level `.git/hooks/` and should be a deliberate adoption step.

### Open items for next sessions

- Install hook in ALLOK8R + TLE (one-line each, above).
- First real weekly defusion scan once a week of `commits.jsonl` accumulates.
- Grow the bank — patterns not yet promoted from progress.txt: TLE-specific Supabase patterns, social-media-manager p-prims, a `shared/` layer for cross-agent patterns (e.g., immutable-object preference, boundary validation).
- Wire Router invocation into Claude Code hooks (PreToolUse) so activation happens automatically on agent dispatch rather than manually from Tron — needs user approval of the hook config.
