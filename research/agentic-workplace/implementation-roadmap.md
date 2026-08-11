# Implementation Roadmap

Companion to `yuji-system.md`. Each phase below is independently useful — none requires the next
phase to justify the effort of building it, per the task's explicit requirement. Phases are ordered
by dependency, not by importance: Phase 0 is genuinely the highest-leverage phase, not just the
easiest.

## Phase 0 — Simplest useful architecture

**Goal:** make every substantial agent task produce an inspectable artifact instead of an
unfalsifiable chat claim. This alone captures most of Mechanism 1's (Context Externalization) and
Mechanism 5's (Environmental Feedback) value, for near-zero build cost.

**Build:**
- A `research/`, `tasks/`, `docs/decisions/` convention per project (already exists in this
  research project — generalize it).
- A one-page task template: objective, acceptance criteria, verification plan, next action.
- A one-page handoff template.
- A short, reviewed global `~/.codex/AGENTS.md` proposal (Section 3 of `yuji-system.md`) — replace
  the corrupted file with a version under version control.

**Value delivered immediately:** less context loss between sessions, easier resumption, a habit of
writing acceptance criteria before starting — no orchestration, no new agents, no tooling.

## Phase 1 — Persistent personal context

**Goal:** define what should be true in every session without contaminating every task, and close
the specific hole this research found.

**Build:**
- The corrected, git-tracked `~/.codex/AGENTS.md` (working-style facts only, per Section 3).
- A write-protection hook: any non-interactive write to `AGENTS.md`/`CLAUDE.md` paths from a
  memory-writing process is denied; proposals go to a staging file for manual merge instead. This
  is the direct, structural fix for the corruption already found — not just "be more careful."
- A domain-context-pack skeleton (empty directories per domain, ready for Phase 2+ to fill).
- A memory policy: one line stating what memory can and can't hold (Section 3's table).

**Value delivered immediately:** the single highest-priority fix this whole project surfaced
(the AGENTS.md corruption) gets resolved on its own, independent of anything else in this roadmap.

## Phase 2 — Reusable Skills

**Goal:** turn repeated workflows into callable, versioned procedures instead of re-explained
prompts or (worse) new standing agent personas.

**Build the ten Skills from `yuji-system.md` Section 3:** `deep-research`,
`literature-synthesis`, `sppm-analysis`, `code-implementation`, `architecture-review`,
`adversarial-review`, `project-initialisation`, `handoff-generation`, `session-closeout`,
`source-verification`.

**Also:** run the persona audit from Section 4 now, while it's cheap — collapse the nine
same-incentive standing agents (`code-reviewer`, `tdd-guide`, `typescript-reviewer`,
`build-error-resolver`, `e2e-runner`, `database-reviewer`, `performance-optimizer`,
`refactor-cleaner`, `doc-updater`) into Skills invoked by whichever role needs them, before more
get added on top.

**Value delivered immediately:** lower prompting overhead, repeatability, and — per Mechanism 9
(Progressive Disclosure) — lower token cost than the equivalent standing personas, since a Skill
only loads when actually invoked.

## Phase 3 — Task / orchestration layer

**Goal:** make the task, not the chat session, the resumable unit of work (Prediction 1).

**Build:**
- A file-based task ledger per project (`tasks/index.md` or `prd.json` for Ralph-enabled
  projects — several already have this; formalize the schema workspace-wide).
- Explicit statuses: proposed → clarified → ready → active → blocked → review → accepted →
  archived.
- Required fields: objective, domain, context-pack link, owner, acceptance criteria, verification
  plan, next action.
- The two gates from `yuji-system.md` wired as literal checkpoints in the task's status
  transitions (ready→active requires Gate 1; review→accepted requires Gate 2 for anything
  irreversible).

**Value delivered immediately:** any agent — or Yuji, cold — can resume a task from the ledger
alone, without relying on chat history that may not exist by then.

## Phase 4 — Parallel specialized agents

**Goal:** use parallelism only where the evidence says it actually helps — read-heavy,
decomposable work — and isolate it properly where it writes.

**Build:**
- Researcher/Critic/Verifier as dynamically-spawned roles (not standing personas — Section 4),
  read-only by default.
- Worktree-per-Builder-task convention for anything that writes code.
- A run log per spawned role instance (what it was scoped to, what it produced, what gate it fed).

**Use for:** multi-stream research (as this project itself did), multi-file code review, source
verification across many claims, codebase exploration.

**Avoid for:** tightly coupled architecture changes, shared migrations, anything where the
decomposition itself is the unresolved question — per Anthropic's own framing, this is expensive
(~15x token cost) and MAST's evidence says most of what goes wrong in these configurations is
coordination/specification error, not model capability.

**Value delivered immediately:** broader research coverage and cleaner main-context sessions,
without inheriting the concurrency failure modes documented in the arXiv study.

## Phase 5 — Monitoring / automation

**Goal:** automate the stable, recurring, low-irreversibility work — explicitly not anything that
touches Gate 2.

**Build:**
- Scheduled checks: PR/CI status, stale-task detection, AGENTS.md drift review (does the global
  file still match what it should hold, per Phase 1's policy).
- A weekly cross-project status rollup for Yuji, sourced from the Phase 3 task ledgers' index only
  (not full content — this is the one cross-domain read allowed by Section 5's contamination
  boundary).
- Read-only by default; anything that would write needs an explicit stated exception and stays
  behind Gate 1.

**Value delivered immediately:** continuous awareness without continuous manual checking — this
is squarely inside the "safe when failure is cheap/reversible" zone the evidence supports, and
explicitly outside the zone (unattended + irreversible) that produced the AgentManager incident.

## Phase 6 — Self-improving / evaluated system

**Goal:** let the system learn from outcomes without inheriting Mechanism 6b's speculative,
unproven "agents learn from failure automatically" claim.

**Build:**
- Run metrics per task: duration, cost estimate, verification result, number of human revisions
  requested, failure category if any.
- A memory/skill *update-proposal* workflow — the Archivist proposes, Yuji approves, nothing
  auto-merges into Memory/Skills/AGENTS.md (same write-protection principle as Phase 1, applied to
  every durable store, not just the global config file).
- A small eval set for the recurring workflows (does the `session-closeout` skill actually produce
  resumable state; does the `sppm-analysis` skill actually get invoked across the domains it's
  meant to bridge).
- A periodic (quarterly, say) stale-rule/stale-persona review — the Loop F audit from Section 4,
  turned into a standing habit rather than a one-time cleanup.

**Value delivered immediately:** autonomy expands only where reliability is actually measured, not
assumed — this is the phase that keeps the whole system honest about which of its own mechanisms
are proven (Environmental Feedback, Human Exception Handling) versus still speculative
(learning-from-failure).

---

## The one experiment to run first — NOT to be implemented until Yuji approves the research direction

**Build a tiny file-based task ledger + a `session-closeout` skill for this exact research
project**, and use it on the very next real task in `YujiProject`.

**Scope, if approved:**
- `tasks/agentic-workplace/index.md` + a task template.
- A `session-closeout` skill draft producing: objective, artifacts changed, decisions made,
  verification run, unresolved questions, recommended Memory/AGENTS.md/Skill updates (Section 3's
  classification, done by hand once before trusting it to an Archivist role), and next action.

**Why this experiment specifically:** it is the cheapest possible test of the architecture's
central and most load-bearing claim — that externalizing state into artifacts (Mechanism 1) beats
carrying it in chat memory. It requires zero orchestration, zero new agents, and zero governance
tooling to test, which means it can falsify or confirm the thesis before any of the more expensive
phases above get built.

**High-information test:** hand the task ledger and closeout notes to a *fresh* session with no
chat history and see whether it can identify the current goal, current state, and next action from
the files alone.

**Success criteria:**
1. A new session identifies the current objective from files alone, without being told.
2. The task ledger correctly separates "what's happening now" from "what's durably true" — nothing
   that belongs in Project Knowledge is stuck in the task file, and vice versa.
3. At least one real lesson from the session gets correctly classified into Memory, AGENTS.md
   (as a hook proposal, not prose), a Skill, or Project Knowledge — or correctly identified as
   not worth persisting at all.
4. No large always-loaded context object gets created in the process — the whole point is
   selective loading, not a bigger blob.

Do not build Phases 2-6 until this experiment either confirms the thesis or reveals which part of
it needs revision.
