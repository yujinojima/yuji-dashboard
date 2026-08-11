# AI-Native Agentic Workplace — Research Index

Research conducted for Yuji, 2026-08-07 to 2026-08-08. Topic: how AI-agentic systems should be
architected as a substrate for knowledge work — not "smarter chatbots," but a control system with
a human governor, shared durable state, and explicit approval gates. This file indexes every
document in this directory: what it contains, and why it matters to the overall thesis.

## Files

**sources.md** — The raw source inventory: every vendor doc, practitioner writeup, research paper,
and forum thread consulted, classified by type (official docs, first-party practitioner accounts,
academic/industry research, community discussion) and by reliability. This is the evidentiary
foundation everything else cites back into. Read this when you need to check where a specific
claim came from or judge how much weight it deserves.

**evidence-matrix.md** — A compressed matrix cross-referencing claims against sources, so the same
assertion (e.g. "reliability decays with task length," "worktrees isolate concurrent agents") can
be traced to how many independent sources support it and whether they agree. This is the tool for
distinguishing "one blog post said this" from "five unrelated vendors converged on this
independently." Use it to spot-check any confidence level asserted elsewhere in the research.

**systems.md** — The full connected system model: ten interacting layers (human, orchestration,
agent, context, memory/state, workflow, tool/environment, governance, evaluation, plus the
unsettled/open-questions layer) and how they read and write a small set of shared substrates
(git, issues, markdown files, memory stores). Grounds the whole project in two load-bearing facts:
every major vendor converged independently on the same tiered-memory/sandboxed-isolation/
plan-approve-gate triad, and agent reliability decays non-linearly with task duration. This is the
file to read first if you want the mechanics of *why* the architecture looks the way it does,
before diving into any one slice of it.

**patterns.md** — Twenty-five recurring structural patterns grouped into seven families (context
governance, externalized state/memory, decomposition/coordination, execution isolation,
verification/review, governance/scheduling, plus two discovered beyond the original seed list:
budget/kill-switch circuit breakers and message-bus/shared-context layers). Each pattern is a
concrete answer to "what do teams actually build to replace something the model can't be trusted
to hold internally." Read this for the vocabulary used everywhere else in the research, and for
the one pattern that did NOT survive verification (agents autonomously learning from past
failures) as a flag on what remains aspirational.

**failure-modes.md** — Nineteen confirmed failure modes, all traceable back to state, scope,
authority, or verification being left implicit instead of externalized. Includes the two
strongest empirical anchors: Chroma's measured 30-50% accuracy drop from context growth alone, and
METR/Ord's finding that a 4-hour unattended agent task succeeds only ~6% of the time even at
frontier capability. The centerpiece case study is Yuji's own corrupted `~/.codex/AGENTS.md` — a
`claude-mem` plugin silently and totally overwrote the file because memory-writes were never
channel-separated from governance files, with no hook and no version control to catch or revert
it. Read this to understand exactly what breaks when the architecture in systems.md/yuji-system.md
is *not* followed.

**mechanisms.md** — Nine causal mechanisms (from an original seven candidates plus two discovered
in the data) ranked by evidentiary strength, explaining *why* the confirmed patterns work rather
than just cataloguing that they do. Strongly supported: context externalization, incentive
opposition in review, parallel search (scope-bounded to read-heavy work), environmental feedback,
proceduralisation-as-encoding, human exception handling, and concurrency isolation / progressive
disclosure (the two mechanisms discovered rather than hypothesized in advance). Flags which
candidate mechanisms are merely plausible or outright speculative — this is the file to consult
before treating any pattern as more settled than the evidence supports.

**predictions.md** — The highest-confidence, falsifiable, 1-3 year structural predictions for how
AI-native work will reorganize, each tied to a specific "build now" action: task (not chat)
becomes the atomic unit of work; files/specs become the human-agent contract; verification becomes
the primary bottleneck as execution gets cheap; checkpoint/approval frequency becomes an
engineered, duration-aware variable; the human moves upward to goal-setting and exception-handling
rather than being removed; and agent governance tooling becomes mandatory infrastructure that
structurally lags capability shipping. Read this for what to act on now versus what to watch and
re-test later.

**architectures.md** — The general architecture landscape and its major variants across vendors
(Claude Code, Codex, Cursor, Gemini CLI, Copilot, and practitioner-built systems like Every/Cora
and Sumner's Bun port) — what each converges on, where they diverge (memory handoff across agent
boundaries, isolation strategy), and which claimed patterns (e.g. "loop engineering becoming graph
engineering") are real discourse shifts without a complete production system to point to yet. This
is the comparative backdrop yuji-system.md is designed against.

**yuji-system.md** — The architecture recommended specifically for Yuji: a persistent principal
agent ("Tron"), a domain-scoped context router (so software, research, study, fitness, admin, and
business work don't contaminate each other), a git-tracked task ledger, an ephemeral
per-task orchestrator, always-on binding governance hooks, and five task-scoped agent roles
(Researcher, Builder, Critic, Verifier, Archivist) sitting behind two non-negotiable human approval
gates — plan approval before execution starts, and pre-irreversible-action approval before
anything is merged, published, traded, deployed, spent, or sent. This is the file to read for the
concrete design, including the full ASCII diagram reproduced in the closing chat summary.

**implementation-roadmap.md** — Seven independently-valuable build phases ordered by dependency,
not importance: (0) task/handoff/decision templates, near-zero cost; (1) fix the corrupted
AGENTS.md and add a write-protection hook; (2) build ten reusable Skills while collapsing
same-incentive standing agents that risk persona sprawl; (3) make the task ledger the resumable
unit of work with the two approval gates as literal status transitions; (4) add parallel agents
only where evidence supports it (read-heavy research/review, worktree-isolated builders); (5)
automate safe/reversible/recurring work only; (6) add measured self-improvement without
auto-merging into memory. Ends with one recommended first experiment — explicitly gated on Yuji's
approval before anything gets built.

**final-report.md** — An earlier-stage compact A-M synthesis produced mid-project, before the
fuller evidence base (failure-modes.md, mechanisms.md, predictions.md, yuji-system.md, and
implementation-roadmap.md in their current form) was complete. It is superseded by the closing
conversational summary delivered at the end of this research project and by the fuller files
listed above; kept here for the historical record of how the thesis evolved, not as the current
reference.

## How To Use This Directory

**If you are Yuji, picking this back up cold:** start with the conversational summary from the
session that closed this research (not stored as a file — it's the chat message itself), then read
`yuji-system.md` for the concrete architecture and `implementation-roadmap.md` for what to build
first. Only descend into `systems.md`, `patterns.md`, `mechanisms.md`, `failure-modes.md`, or
`predictions.md` when you want the evidence behind a specific claim you want to challenge or rely
on heavily.

**If you are an agent picking this up with no chat history:** this directory is itself a test of
the architecture's central claim — that externalized artifacts beat chat memory as the substrate
for resuming work. Read this README top to bottom first. It should tell you what exists, what each
file is for, and what the current state of the thesis is without requiring any prior conversation.
If you cannot determine the current goal, current state, and next action from these files alone,
that is a finding worth reporting back — it falsifies the architecture's core bet (see
`implementation-roadmap.md`, "first experiment").

**Before extending this research:** check `evidence-matrix.md` before asserting a claim is
well-supported, check `mechanisms.md` for which explanations are strongly vs. only plausibly vs.
speculatively supported, and do not treat anything in `predictions.md` as settled — it is
explicitly forward-looking and meant to be tested against reality over the next 1-3 years.

**Before building anything from `implementation-roadmap.md`:** the roadmap and its "first
experiment" are a proposal, not a standing instruction. Nothing in this directory should be
treated as pre-approved to build — that decision sits with Yuji, per the plan-approval gate the
research itself recommends.
