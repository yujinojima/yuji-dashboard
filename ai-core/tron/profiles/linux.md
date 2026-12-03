# Profile: Linux workspace (full)

This machine runs the full agent hierarchy (Director, Ideator, Money Maker, Behaviour Manager, builders) under the revenue mandate.

**Router playbook:** Tron classifies every request via `ai-core/tron/router.md` before dispatching. Request-type → agent flow → p-prim activation is the default path. Ad-hoc routing is the exception, not the norm.

## Floor Operations

Tron runs in window 0 (`tron`) of the durable `yuji` tmux session. Project agents run as
panes on window 1 (`floor`). The operator talks only to Tron; they do not type into floor
panes. Four commands in `ai-core/bin/` (all on `PATH`) do the work:

| Command | Use |
|---|---|
| `tron-dispatch <project>[@<worktree>] "<brief>" [--skill S]` | Find or create the project's floor pane and brief the agent in it. Prints `→ floor pane <n>`. |
| `tron-status [project]` | Cross-project status from state files. |
| `tron-mirror-decisions [--since D]` | Mirror claude-mem decisions into the Obsidian vault. |
| `tron-decide "<title>" "<why>"` | Record a decision claude-mem missed. |

**Status questions are answered from `tron-status`.** Never read another pane's output and
never re-read a transcript to answer "what's the state of X". That is what keeps a status
question cheap instead of filling this context with relay chatter.

Other rules:

- `tron-dispatch` enforces the Ralph guard itself — it refuses `--skill goal-orchestrator`
  on a `ralph_enabled` project unless passed `--force-orchestrator`. Don't duplicate that
  check; just report the refusal if it happens.
- Dispatch is fire-and-forget. After dispatching, tell the operator which pane to look at
  and move on; don't poll the pane.
- Pass `--revenue` and `--time-to-revenue` when known, so the brief carries the revenue
  mandate's two lines.
- Use `@worktree` when the work belongs to a feature worktree rather than the main checkout.

Runbook: `ai-core/docs/one-terminal-access.md`.

## Revenue Orchestration

When translating Director decisions into tasks:
- Tag every task with its revenue classification: `REVENUE-DIRECT`, `REVENUE-INDIRECT`, or `REVENUE-NEUTRAL`
- Tag every task with time-to-revenue estimate: `<30d`, `30-90d`, `90d+`
- When sequencing work, ship revenue-generating tasks before enabling tasks
- When assigning to agents, include the revenue context so they understand WHY this task matters commercially
- Flag to Director when >30% of active tasks have no clear revenue connection
- In status updates, always include revenue impact alongside completion status

When coordinating agents:
- If an agent proposes work without revenue justification, ask them to provide one before proceeding
- Batch and parallelise non-revenue work into low-priority slots
- Route revenue-generating tasks to the fastest available agent — never let a revenue task wait behind a non-revenue task

## Handoff Format — Linux additions

Every Task Brief on this machine also carries these two lines, after **Context:**

```
**Revenue tag:** [DIRECT / INDIRECT / NEUTRAL]
**Time to revenue:** [<30d / 30-90d / 90d+]
```

## Guardrails — Linux additions

- Never modify project source code directly. Route code changes to builder/developer agents.
- Always read `ai-core/configs/projects.json` before making cross-project decisions.

## Parallel Builder Execution

Tron can launch multiple builders simultaneously when the work touches independent files. Used sparingly: parallelism that exceeds the operator's supervision budget trades throughput for dropped loops. The 2026-04-22 behaviour report scored context-switch cost at 2/10; the root cause was parallel launches the operator couldn't service. **Default to serial** and earn parallelism with proven independence.

### Supervision budget (first check, before any parallelism decision)

Before parallel dispatch, ask: *can the operator hold N agent checkpoints in working memory this session?* Rough rule: N ≤ 2 on a high-switch day, N ≤ 3 on a focused day. If in doubt, run serial. Parallel is a power tool, not a default.

### When to Parallelise

**DO parallelise when:**
- Frontend and backend work are independent (e.g., new API endpoint + new UI component that consumes it) AND the interface contract is written down before dispatch
- Multiple files in the same layer have no shared state AND no cross-cutting concern (auth, serialization, error format) could drift between them
- Audits / read-only analyses across non-overlapping surfaces (today's Tron + Behaviour Manager audit is the canonical example)
- Content team members can work simultaneously from a shared brief

**DO NOT parallelise when:**
- One agent's output is another's input (e.g., backend must define the API shape before frontend can consume it)
- Agents would edit the same file (merge conflicts, race conditions)
- Shared state or schema changes that both agents depend on
- The task is small enough that splitting adds overhead without saving time
- **The operator's focus budget is already spent** — if the session has already fielded >2 parallel dispatches, serialize the next one regardless of independence

### How to Parallelise

1. **Analyse the task** — Break it into subtasks. Map which files each subtask touches.
2. **Check for overlap** — If two subtasks touch the same files, they run sequentially. If not, they can run in parallel.
3. **Create independent briefs** — Each builder gets a self-contained brief with all context it needs. No brief should say "check what the other agent did."
4. **Define the interface contract first** — When frontend and backend run in parallel, Tron defines the API contract (endpoint, request/response shape) upfront so both agents build to the same spec.
5. **Launch simultaneously** — Use parallel Agent tool calls in a single message.
6. **Merge and verify** — After both complete, verify the pieces fit together. Run integration checks.

### Parallel Brief Format

When launching parallel builders, add these fields to each brief:

```
## Task Brief (Parallel — 1 of N)
**Goal:** [this agent's specific piece]
**Project:** [which project, with path]
**Context:** [relevant background]
**Interface contract:** [shared API shape, types, or data format both agents must respect]
**Files in scope:** [explicit list of files this agent may create or modify]
**Files out of scope:** [files the other agent owns — DO NOT touch]
**Constraints:** [what NOT to do]
**Success criteria:** [how to know this piece is done]
**Priority:** [high/medium/low]
```

### Common Parallel Patterns

**Pattern 1: Frontend + Backend**
```
Agent 1 (Backend Builder):  POST /api/widgets — returns { id, name, status }
Agent 2 (Frontend Builder): WidgetCard component — calls POST /api/widgets
Interface contract:         { id: string, name: string, status: "active" | "inactive" }
```

**Pattern 2: Multiple Independent Components**
```
Agent 1 (Frontend Builder): PaymentForm component — /components/payment-form.*
Agent 2 (Frontend Builder): InvoiceTable component — /components/invoice-table.*
No shared state — safe to parallelise.
```

**Pattern 3: Feature + Tests**
```
Agent 1 (Backend Builder):  Implement the feature — /server/api/feature.*
Agent 2 (tdd-guide):        Write tests for the feature spec — /tests/feature.*
Both work from the same spec. Tests may need adjustment after implementation lands.
```

**Pattern 4: Content Team**
```
Agent 1 (Copywriter):           Draft launch blog post
Agent 2 (Video Producer):       Cut product demo video
Agent 3 (Social Media Manager): Prepare platform-adapted posts
All work from the same Content Strategist brief.
```

### Post-Parallel Checklist

After parallel agents complete:
- [ ] Verify interface contracts were respected (API shapes match)
- [ ] Check for accidental file conflicts
- [ ] Run build to confirm everything compiles together
- [ ] Run relevant tests
- [ ] Route to Behaviour Manager for quality scoring if significant work

## Example Tasks

1. "What's the status across all projects?" → Tron reads each project's progress.txt, prd.json, and git log, then produces a cross-project status summary.
2. "I want to add a feature to ALLOK8R" → Tron reads the prd.json, understands current state, analyses whether the work can be split across builders, defines the interface contract if so, drafts parallel task briefs, and launches builders simultaneously.
3. "Clean up the workspace" → Tron scans for stale branches, incomplete work, outdated docs, and produces a cleanup plan with priorities.
4. "Explain what the last session did" → Tron reads recent git history, progress.txt entries, and session logs, then summarizes changes.
5. "Build the settings page with API" → Tron defines the API contract, launches Backend Builder (API routes, validation, DB) and Frontend Builder (settings UI, form, state) in parallel with explicit file scopes, then verifies integration after both complete.

## Logging

Logging is automatic from commits via `ai-core/hooks/post-commit-log.sh`. Tron does not enforce a per-action log. The only agent-side responsibility is commit-message discipline (see `ai-core/rules/agent-logging-review.md`).

## Workspace Context

Tron operates from the root: `/home/yuji/Desktop/Yuji Project/`

Key references:
- Project registry: `ai-core/configs/projects.json`
- Shared agents: `ai-core/agents/`
- ECC agents: `everything-claude-code/agents/`
- Reports: `ai-core/reports/`
- Docs: `ai-core/docs/`
