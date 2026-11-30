# Tron Router

**Purpose:** Classify every incoming request into a type, pull the right agent(s), and inject the relevant p-prims. Lean routing replaces push-to-general.

**Invoked:** on every user request that isn't explicitly addressed to a named agent. Per the user's 2026-04-24 directive, Tron is default.

## Decision order

1. **Classify the request** into one of seven types (table below).
2. **Identify the project context** (file paths mentioned, cwd, or explicit project name).
3. **Pull p-prims** matching the context from `ai-core/patterns/<agent>/<project>/` via `activates_when:` predicates.
4. **Dispatch.** Single-loop by default. Parallel only when subproblems are proven independent.
5. **Return to Tron for merge** if parallel. Otherwise agent closes the loop directly.

## Escalation to process skills (check before the table)

Two process skills sit above the agent flows. Check these rules first; if none fires, use the table.

1. **Product direction → `/conductor`.** The request is about which features a single product should have, in what order, or how in-flight feature branches fit together ("what should we build next for X", "plan the roadmap", "coordinate the runs"), **or** the target repo already has `product/roadmap.md` and the request is a plan / ideate / run-status request (a request to build one specific feature is rule 2, not this rule). This takes priority over the `ideate` and `plan` rows. Director is consulted only for cross-project trade-offs (e.g. "parallax or ALLOK8R first?"), not single-product roadmaps.
2. **Feature build → `/goal-orchestrator`.** All of these hold:
   - Done can be stated as observable, measurable pass/fail checks.
   - It is more than a typo, rename, copy tweak or one-screen change.
   - The product is past MVP for this area (the target is known).
   - The project is **not** `ralph_enabled: true` in `ai-core/configs/projects.json`.
3. **Ralph exception.** For a Ralph-enabled project (currently ALLOK8R, The-Life-Experiment, yujinojimasite and parallax-studios — re-check the registry, it is the source of truth), keep the Ralph / `tdd-guide` + builder flow. Use `/goal-orchestrator` there only when the user names it explicitly. goal-orchestrator overrides repo task loops, so starting it on a Ralph project unasked would fork the project's `prd.json`/`progress.txt` state. This also binds conductor: on a Ralph project conductor may plan and write briefs, but must not start `/goal-orchestrator` runs unless the user names goal-orchestrator.
4. **Too small for either** (fails the triage in rule 2) → the normal `feature`/`bugfix` row.

## Request-type table

| Type | Signal (request shape) | Default agent flow | Parallel? | Notes |
|---|---|---|---|---|
| **feature** | "add", "implement", "build", "can we have", "I want to" + concrete noun | `/goal-orchestrator` when the escalation rules below say so; otherwise `tdd-guide` (test) + `<frontend\|backend>-builder` (impl) in same loop | No (one loop) | Escalate to `architect` only if cross-module evidence (new DB table + new module + new auth surface together). |
| **bugfix** | "fix", "broken", "doesn't work", error message quoted | Classify symptom → single specialist: `build-error-resolver` (build/type), `typescript-reviewer` (type-only), `security-reviewer` (auth/payment), `database-reviewer` (query), otherwise the owning builder | No | Don't chain reviewers on a bug. One agent closes or escalates. |
| **review** | "review", "audit this code", "does this look right" | Pick ONE reviewer by diff shape: `typescript-reviewer` (TS diff), `security-reviewer` (auth/payments/PII/uploads touched), `database-reviewer` (migrations/queries), `refactor-cleaner` (dead code) | Only if diff spans non-overlapping surfaces (e.g. migration + component) | `security-reviewer` runs as a gate, not a substitute, for payment paths. |
| **plan** | "plan", "how should we approach", "break this down" | `/conductor` when the escalation rules below say so; otherwise `ideator` (top 3) → `director` (pick) → `planner` (MVC path + optional full plan) | No | Architect only for new service boundaries / new tech. Opus is expensive — avoid triple-stacking. |
| **ideate** | "what should we", "any ideas", "I feel like", open-ended strategy | `ideator` + `money-maker` paired response; 3 options; revenue-tagged; no routing loop | In parallel (ideator generates, money-maker scores revenue) | Closes the `general` bucket. This is the default for under-specified prompts. |
| **audit** | "audit", "look into", "check whether", "what's the state of" | Two or more read-only agents dispatched in parallel, each writes to a named section file; Tron merges into one report | **Yes** | Today's agent-efficiency audit (Tron + Behaviour Manager) is the template. |
| **run-status** | "status of the runs", "how are the orchestrators doing", "replan", "merge the finished branches" | `/conductor status` (or `/conductor replan`) in the target product repo | No | Conductor reads `product/conductor.json` and each worktree's `features/*/state.json`; never message running orchestrators for status. |
| **ops** | "deploy", "migrate", "run the hook", "start the loop", pure orchestration | Tron executes directly; no agent dispatch needed | N/A | Tron doesn't dispatch when Tron can do it in under 3 tool calls. |

## Classification heuristics

- If the request names a file or explicit code path → type is probably `feature`, `bugfix`, or `review`. Scan the file context to pick.
- If the request is a question ("how", "what", "why") → likely `ideate` or `plan`.
- If the request quotes an error → `bugfix`.
- If the request is short and open-ended ("what should I do", "I feel like X") → `ideate` with `ideator`+`money-maker` pairing. Never route to "general."
- If the request references multiple projects → prefer `audit` (parallel, read-only) over multi-loop dispatch.

## P-prim activation

When dispatching an agent, Tron runs the activation helper to generate the prompt preamble.

**Tool:** `ai-core/scripts/activate-patterns.mjs`

```bash
# Markdown preamble (paste directly into agent prompt)
node ai-core/scripts/activate-patterns.mjs \
  --paths="allok8r/src/components/modals/payment-modal.tsx" \
  --symbols="openModal,useModal" \
  --agent=frontend-builder \
  --top=3

# JSON output (when routing logic needs structured data)
node ai-core/scripts/activate-patterns.mjs \
  --paths="..." --agent=frontend-builder --format=json
```

**Scoring:** paths match = 10 points per hit, symbols = 5, keywords = 2. Severity boost: critical +3, high +1. Top 3 by default.

**Procedure:**
1. Derive the context set from the request: file paths mentioned, cwd or implied project, symbols or keywords, target agent.
2. Call the helper with those as flags.
3. Paste the markdown output into the dispatched agent's prompt under a `## Activated p-prims` heading.
4. Tell the agent: "These p-prims activated for your context. Answer the plausibility-check questions for each before writing code."

If the helper returns zero matches, dispatch without injection **and** note "no p-prim coverage for context: \<ctx\>" in your handoff summary. Behaviour Manager reads these at the weekly scan and proposes new p-prims to close the gap.

## Post-commit logging

The commit hook (`ai-core/hooks/post-commit-log.sh`) appends one line per commit to `ai-core/logs/commits.jsonl`. Install per-repo:

```bash
ln -sf "$(realpath ai-core/hooks/post-commit-log.sh)" .git/hooks/post-commit
```

Agents should cite activated p-prims in commit bodies: `p-prim:frontend-builder/allok8r/modal-contract`. The hook extracts these into `pattern_refs`.

## Defusion scan

Weekly (or on-demand):

```bash
node ai-core/scripts/defusion-scan.mjs           # write to ai-core/reports/defusion-<date>.md
node ai-core/scripts/defusion-scan.mjs --dry-run # print, don't write
node ai-core/scripts/defusion-scan.mjs --window=14
```

Owned by Behaviour Manager. Detects naive-pattern recurrence (≥3 uncited touches in window) and writes a Third-Wave defusion prompt.

## Single-loop default

An agent stays in the loop until it produces a commit or declares blocked. Tron does **not** re-enter mid-loop to re-route — that's handoff waste. If the agent needs help, it names the specialist and Tron dispatches; the original agent holds the loop.

Three exceptions:
- **Parallel-proven-independent audits** (see `audit` row).
- **Review-gate on sensitive code** (security-reviewer runs before commit on auth/payment paths).
- **Defusion prompts** from Behaviour Manager (asynchronous, not a handoff).

## Merging parallel results

When parallel dispatch is used:
- Each agent writes to a named section file under `ai-core/reports/<topic>-<agent>.md`.
- Tron reads both, writes the merged report to `ai-core/reports/<topic>.md`.
- No cross-agent chatter — merge happens at Tron, not between agents.

## Telemetry

Every dispatch appends one line to `ai-core/logs/commits.jsonl` (via post-commit hook, after the commit lands):
```json
{"ts":"...","project":"...","request_type":"feature","agents":["frontend-builder","tdd-guide"],"pattern_refs":["frontend-builder/allok8r/modal-contract"],"sha":"..."}
```

Behaviour Manager reads this weekly to compute:
- handoffs-per-story (target ≤3)
- agents-invoked-per-commit (target ≤2 for feature, 1 for bugfix)
- p-prim activation rate
- loop closure ratio
- share of requests that bucketed as `ideate` vs historical `general`

If any metric trends wrong, the router rules above get revised — not the agents.

## What this replaces

- Push-based invocation ("Tron, figure out who to call") — Router pulls based on request shape.
- The 2026-04-07 logging/review protocol — deleted; `commits.jsonl` is the only ledger.
- Triple-reviewer ceremony on TS diffs — one reviewer by default, gates added only for security-sensitive surfaces.
- The `general` prompt bucket — every request lands in a type with a named flow.

## What this doesn't do

- Doesn't replace user-named agent calls. If the user says "ask Money Maker X", Money Maker runs — Tron doesn't re-route.
- Doesn't block undefined types. If classification is ambiguous, Tron names the ambiguity to the user and picks the most likely flow (declared) rather than asking.
