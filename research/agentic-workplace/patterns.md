# Patterns — Cross-Case Structural Synthesis

Source streams referenced below: **Stream A** (official vendor docs — Anthropic/Claude Code,
OpenAI/Codex, GitHub, Microsoft, Google/Gemini, Cursor, Linear/Slack/Notion), **Stream B**
(Reddit practitioner threads), **Stream C** (X/Twitter named practitioners — Sumner, Steinberger,
Every/Cora, Trigger.dev, Van Horn), **Stream D** (Hacker News / GitHub repos / arXiv), **Stream E**
(academic + enterprise research: METR, Ord, MAST, Chroma, Anthropic's own multi-agent writeup,
MIT NANDA, Klarna, JPMorgan). Each pattern below is confirmed only where at least one concrete,
named instance exists — not merely a product feature description. Patterns are grouped into five
families; a closing section lists candidates from the prompt that did **not** clear the bar for
"confirmed."

---

## Family 1 — Context Governance (keeping the reasoning surface clean)

These patterns all attack the same underlying resource constraint: context windows degrade
non-linearly as they fill (Stream E, empirical_research_evidence, Chroma context-rot study — 30-50%
accuracy loss from context growth alone, worse for coherent structured input than shuffled input).
Everything in this family is a way of deciding what does *not* enter the main reasoning context.

### Pattern: Context Separation (clean main context / delegate the noise)

- **Evidence**: Steinberger delegates refactoring/testing/dependency-bumps entirely and keeps only
  architecture decisions in his own attention (Stream C, real_practitioner_workflow). Anthropic's
  own multi-agent research system keeps the lead agent's context to synthesis and delegates
  exploration to subagents with separate context windows (Stream E, real_practitioner_workflow).
  Claude Code's official design explicitly does *not* load main-conversation auto-memory into
  subagents except on fork (Stream A, officially_documented_capability) — a deliberate wall, not
  an oversight.
- **Why it appears**: it is the direct architectural answer to context rot (Stream E) — if
  degradation is a function of tokens-in-context, the fix is fewer, cleaner tokens in the context
  that has to keep reasoning.
- **Problem it solves**: attention dilution and compounding error from carrying irrelevant
  exploration history into every subsequent decision.
- **Conditions where it works**: the delegated sub-task is genuinely separable and returns a
  compact, high-signal result (a diff, a pass/fail, a short report).
- **Conditions where it fails**: the orchestrator becomes blind to *why* a subagent decided
  something, because the compression discarded the reasoning — MAST names this "inter-agent
  misalignment" (Stream E, empirical_research_evidence, ~79% of multi-agent failures trace to
  specification/coordination, not capability).
- **Underlying mechanism (brief)**: bounded working-memory economics — a full mechanism pass is
  deferred to the mechanisms stage.

### Pattern: Dynamic Context Retrieval (progressive disclosure, fetch-on-demand)

- **Evidence**: Anthropic's Agent Skills spec is a three-level formalization — ~100 tokens of
  always-loaded metadata, <5k-token body loaded only on trigger match, unlimited bundled
  scripts whose *output only* enters context (Stream A, officially_documented_capability). Ratel
  (HN Show-post) replaced "dump every tool definition into the prompt" with per-turn BM25/embedding
  tool retrieval after hallucinations and "sky-high token bills," reporting an 81% token-cost cut
  for one production user (Stream D, real_practitioner_workflow).
- **Why it appears**: loading everything pollutes context; loading nothing causes amnesia or tool
  blindness — this is the resolution of that tradeoff.
- **Problem it solves**: tool/skill/document bloat scaling with the size of the *library*, not the
  size of the *task*.
- **Conditions where it works**: retrieval relevance is high (good descriptions/embeddings) and the
  task's tool surface is genuinely task-specific.
- **Conditions where it fails**: retrieval misses a needed tool/skill silently — unlike a
  fully-loaded prompt, a retrieval failure produces no error, just a worse plan.
- **Underlying mechanism (brief)**: information scent — token cost should scale with relevance-
  filtered content, not catalog size.

### Pattern: Instruction Files as Routing Maps (AGENTS.md / CLAUDE.md convergence)

- **Evidence**: AGENTS.md is a genuine cross-vendor open format (OpenAI Codex, Google Jules,
  Cursor, Factory, Amp co-developed it) with nearest-file-wins precedence (Stream A,
  officially_documented_capability). Claude Code doesn't read it natively but documents
  `@AGENTS.md` import/symlink as the interop path, and `/init` actively harvests Cursor/Copilot/
  Windsurf/Cline/Devin rule files into a generated CLAUDE.md (Stream A). Reddit practitioners
  independently converge on the same file as governance, not documentation: one uses it as a
  cross-machine session-state carrier (Stream B, real_practitioner_workflow, r/ClaudeCode
  1m7cb64), another reports a content pipeline "started behaving like I wanted" only once voice/
  structure/QA rules moved into CLAUDE.md (Stream B, r/ClaudeAI 1q4upn8). OpenAI Codex docs state
  a thorough AGENTS.md is "the single biggest quality lever" for concurrent subagent sessions
  because every spawned session reads it on startup (Stream D/A crossover, officially_documented_capability).
- **Why it appears**: it is the cheapest possible shared-state mechanism — a file every agent
  reads at start, with no runtime coordination required.
- **Problem it solves**: re-briefing every fresh agent/session from scratch; drift between
  parallel agents that never talk to each other directly.
- **Conditions where it works**: file stays short (<200 lines is Anthropic's own adherence
  guidance, Stream A), is periodically curated, and precedence rules (nearest-file-wins, explicit
  chat overrides file) are respected.
- **Conditions where it fails**: two documented failure paths — (a) Anthropic's own docs admit
  these files are "context, not enforced configuration" and can be silently ignored (Stream A);
  (b) a Reddit thread reports Claude Code's context-compaction mechanism injecting instructions
  that override the user's own CLAUDE.md constraints (Stream B, 1piny6t) — the routing map itself
  gets overwritten under context pressure. This exact failure mode has a live instance in Yuji's
  own workspace (see failure-modes.md).
- **Underlying mechanism (brief)**: convention-over-coordination — a load-bearing file substitutes
  for a communication protocol.

### Pattern: Skills as Reusable Procedures

- **Evidence**: same three-tier Agent Skills spec as above (Stream A). Dan McAteer explicitly
  packaged Claude Code's dynamic-workflow pattern as an installable Codex *skill* rather than
  re-explaining it each time (Stream C, real_practitioner_workflow). BMAD-METHOD packages each
  agent persona as a self-contained markdown+YAML file that a provisioning pipeline adopted as
  standing infrastructure (Stream B/D crossover, officially_documented_capability +
  real_practitioner_workflow).
- **Why it appears**: it is the encoding of "we solved this once, stop re-deriving it every
  session" — the same motivation as turning a shell alias into a script.
- **Problem it solves**: repeated re-explanation of a known-good procedure, and inconsistency
  between repeated attempts at the same recurring task.
- **Conditions where it works**: the procedure is genuinely stable and its trigger condition
  (the skill description) is unambiguous enough to match only the intended task.
- **Conditions where it fails**: an over-broad or stale skill description gets triggered on the
  wrong task, or a skill becomes outdated but keeps firing (this is a specific case of the stale
  documentation failure mode).
- **Underlying mechanism (brief)**: procedural memory externalized as inspectable, versioned text.

---

## Family 2 — Externalized State & Memory (artifacts as the substrate, not chat)

### Pattern: Artifact-First Memory

- **Evidence**: Jarred Sumner's Bun port kept all state in git commits (6,502 commits, 695/hr peak)
  and workflow-script instructions, explicitly *not* in any agent's context (Stream C,
  real_practitioner_workflow). Every/Cora's pipeline states state lives explicitly in GitHub
  Issues as "the persistent memory layer" (Stream C, real_practitioner_workflow, Dan Shipper
  interview). Geoffrey Huntley's "Ralph" loop has zero orchestration framework — all progress
  persists only in git/filesystem state across fresh-context iterations (Stream C,
  real_practitioner_workflow).
- **Why it appears**: files/commits/issues survive context resets, are diffable, and are
  independently auditable by a human or another agent without replaying a conversation.
- **Problem it solves**: session amnesia and the unfalsifiability of "trust the agent's summary
  of what it did."
- **Conditions where it works**: the artifact format is structured enough to be machine-checked
  (a commit, a passing test, a closed issue) rather than free prose.
- **Conditions where it fails**: the artifact itself goes stale and nothing revalidates it — see
  "stale documentation" and "stale state" in failure-modes.md.
- **Underlying mechanism (brief)**: externalization trades conversational recall for inspectable,
  versioned ground truth.

### Pattern: Persistent Task Ledgers / Dependency-Gated Work

- **Evidence**: Every/Cora route every unit of work through a structured GitHub Issue (problem,
  solution, requirements, steps, estimates) before implementation starts (Stream C,
  real_practitioner_workflow). HN-sourced task-DAG tools (agent-tasks, team-tasks) emerged
  specifically to hard-gate work ("task cannot start until prerequisite completes") once teams ran
  spec→plan→implement→test→review pipelines across parallel agent "waves" (Stream D,
  real_practitioner_workflow).
- **Why it appears**: once more than one agent works concurrently, *someone* has to track what is
  claimed, blocked, or done — chat cannot hold this because it has no queryable state.
- **Problem it solves**: duplicated work and out-of-order execution (an agent implementing before
  its dependency is validated).
- **Conditions where it works**: the ledger is the single source of truth that all agents read
  before acting, and status transitions are atomic/explicit.
- **Conditions where it fails**: no enforcement mechanism ties ledger status to actual git state,
  so an agent can mark "done" without the code passing.
- **Underlying mechanism (brief)**: explicit dependency graphs convert implicit ordering
  assumptions into checkable preconditions.

### Pattern: Structured Handoffs (explicit task-boundary delegation)

- **Evidence**: Anthropic's own multi-agent research-system writeup names the specific fix for
  coordination failures as explicit task boundaries in the delegation prompt — "don't research X,
  that's another subagent's job" (Stream E, real_practitioner_workflow). This is the operational
  instance of what MAST independently and abstractly names "specification ambiguity" as the
  largest single failure category (Stream E, empirical_research_evidence, MAST/NeurIPS 2025,
  system-design issues account for 44.2% of failures).
- **Why it appears**: without an explicit boundary, overlapping agents either duplicate work or
  silently disagree about scope — both are specification failures, not capability failures.
- **Problem it solves**: scope creep/overlap between parallel agents and the resulting duplicated
  or contradictory output.
- **Conditions where it works**: task boundaries are stated as exclusions ("not your job") as well
  as inclusions — the negative space matters as much as the positive brief.
- **Conditions where it fails**: boundaries are implicit or assumed shared, which MAST's data
  shows is the dominant real-world failure pattern regardless of model capability.
- **Underlying mechanism (brief)**: negative-space specification closes the ambiguity gap that
  natural-language task descriptions otherwise leave open.

### Pattern: Turning Repeated Prompts into Infrastructure

- **Evidence**: Anthropic's "dynamic workflows" capability — mentioning "workflow" triggers Claude
  to write a JavaScript orchestration script it then follows deterministically (Stream C,
  officially_documented_capability) — was the substrate Sumner used for his 50-script Bun port
  (Stream C, real_practitioner_workflow). Matt Van Horn runs named, reusable slash commands
  (/ce-plan, /ce-brainstorm, /ce-work, /lfg) across ~30 repos overnight rather than freehand
  prompting each run (Stream C, real_practitioner_workflow). BMAD-METHOD is the same idea at
  organization scale (Stream B/D).
- **Why it appears**: once a prompt pattern is used more than once with success, encoding it as a
  script/command/skill removes prompt-phrasing variance as a source of failure.
- **Problem it solves**: inconsistent results from re-deriving the same instructions in slightly
  different words each time; also reduces token cost of re-explaining.
- **Conditions where it works**: the underlying task is genuinely repeatable with stable structure.
- **Conditions where it fails**: the codified script/command ossifies and stops adapting when the
  underlying task's shape changes — a scripted procedure can hide the fact that the task has
  drifted.
- **Underlying mechanism (brief)**: converting probabilistic natural-language instruction-following
  into deterministic control flow wherever the task allows it.

### Pattern: Agents Producing Artifacts Rather Than Prose

- **Evidence**: this is the connective thread across Sumner (commits + passing checks as the only
  accepted output, Stream C), Every/Cora (Issue → PR → review comment, Stream C), and GitHub's own
  Spec Kit framing that specs must be "living, executable contracts" rather than descriptive
  documentation after the fact (Stream D, officially_documented_capability).
- **Why it appears**: prose summaries of what an agent did are unfalsifiable; a diff, a passing
  test, or a merged PR is not.
- **Problem it solves**: weak acceptance criteria and the "trust me, it works" problem — see
  failure-modes.md.
- **Conditions where it works**: the domain has a checkable artifact format (code, structured
  data, a document with verifiable claims).
- **Conditions where it fails**: domains without an obvious checkable artifact (open-ended
  research synthesis, creative writing) fall back to prose, and the pattern's guarantees weaken.
- **Underlying mechanism (brief)**: verifiability requires a claim to be reified into something
  checkable independent of the agent's own narration.

---

## Family 3 — Decomposition & Coordination Architecture

### Pattern: Planner/Worker (Supervisor/Worker) Separation

- **Evidence**: Anthropic's orchestrator-worker research system: a lead agent plans and
  synthesizes, parallel subagents execute narrow research threads with independent context
  windows and a separate citation pass (Stream E, real_practitioner_workflow) — beat single-agent
  Opus 4 by 90.2% on breadth-first tasks at ~15x token cost. BMAD-METHOD's planner→dev→QA handoff
  chain is the same shape applied to software delivery (Stream B/D). Every/Cora's research-command
  → structured issue → implementation-agent → review-agent chain is a third independent instance
  (Stream C).
- **Why it appears**: planning and execution have different failure modes (planning errors compound
  silently; execution errors are usually locally visible), so separating them lets each stage be
  independently verified before the next starts.
- **Problem it solves**: an agent committing to an implementation before the plan itself is
  reviewed — "fix any problem at the lowest-value stage," in Every's words (Stream C).
- **Conditions where it works**: the task is decomposable into a genuine plan-then-execute
  sequence and a human or verifier checkpoints the plan.
- **Conditions where it fails**: Anthropic's own docs state this architecture is a poor fit for
  tasks requiring shared context or heavy inter-agent dependencies (Stream E) — the ~15x token
  cost is not recovered if the sub-tasks are not actually independent.
- **Underlying mechanism (brief)**: staged commitment — expensive, hard-to-reverse work (execution)
  is gated behind cheap, reversible work (a reviewable plan).

### Pattern: Specialist Agents (named, persistent, per-domain)

- **Evidence**: claudefa.st documents the practitioner shift enabled by Claude Code's resumable
  subagents (v2.0.60) — keeping one warm, named specialist per domain alive across an engagement
  instead of re-briefing a fresh agent every follow-up, using Resume for iterative work, Fork to
  inherit context without identity, Fresh only on domain change (Stream B, real_practitioner_workflow,
  independently corroborating a Reddit capability-news thread, 1phj60q).
- **Why it appears**: it amortizes the cost of a specialist's accumulated context/rapport across
  many turns instead of paying a re-briefing cost every time.
- **Problem it solves**: the "cold start" tax of re-explaining project state to a fresh generic
  agent for every request in the same domain.
- **Conditions where it works**: the domain's context is large relative to task size, and tasks in
  that domain recur over an extended engagement.
- **Conditions where it fails**: a specialist's accumulated context becomes exactly the vector for
  context rot if never refreshed — the same resumability that saves re-briefing cost also
  compounds any stale/incorrect belief the specialist picked up early on.
- **Underlying mechanism (brief)**: identity-scoped context amortization, traded against staleness
  risk.

### Pattern: Read-Heavy Parallelism

- **Evidence**: Anthropic's multi-agent research system runs several subagents in parallel purely
  to *read/search* breadth-first before a single agent synthesizes (Stream E). Every/Cora run 6-7
  agents in parallel specifically during brainstorming/research sessions, not during
  implementation (Stream C).
- **Why it appears**: read operations are naturally conflict-free (no shared mutable state to
  race on), so parallelism there is nearly free of the coordination costs that plague parallel
  writes.
- **Problem it solves**: the latency of sequential broad research without incurring the merge-
  conflict costs of parallel writing.
- **Conditions where it works**: the task is genuinely breadth-first search/exploration with a
  clear synthesis step afterward.
- **Conditions where it fails**: applied to write-heavy/execution work, the same parallelism
  produces the concurrency failures documented in Family 4 (merge conflicts, ~19.8%-41.7% rates,
  Stream D empirical evidence) — this pattern's safety is specific to read-only or append-only
  work.
- **Underlying mechanism (brief)**: parallelism is safe in proportion to how conflict-free the
  underlying operation is; reads are the safe end of that spectrum.

### Pattern: Isolated Execution / Worktree-per-Task (and its replacements)

- **Evidence**: Sumner's Bun port moved to 4 worktrees × 16 agents specifically *after* agents
  sharing one checkout destroyed each other's work via concurrent `git stash`/`reset --hard`
  within 2 minutes (Stream C/D, real_practitioner_workflow — concrete failure-then-fix narrative).
  Claude Code shipped native `--worktree` support (Stream A, officially_documented_capability).
  Community tools (johannesjo/parallel-code, SpillwaveSolutions/parallel-worktrees) generalize the
  pattern (Stream D). Counter-evidence in the same family: Trigger.dev explicitly abandoned
  worktrees for GitButler virtual branches after 9.82GB disk bloat for 2 worktrees and DB/Redis/
  ClickHouse duplication in their monorepo (Stream C, real_practitioner_workflow) — and
  Steinberger rejected worktrees outright as "annoying to multiply dev servers for," preferring
  multiple agents in one directory with informal blast-radius bounding (Stream C).
- **Why it appears**: it is the direct fix for the concurrency failure mode — physically separating
  what each agent can write to removes the possibility of two agents overwriting each other mid-
  task.
- **Problem it solves**: same-checkout write races, which the arXiv merge-conflict study confirms
  are a real, high-frequency phenomenon even without any special "AI agent chaos" framing (79.4%
  of agent PRs open concurrently with other branches; Stream D, empirical_research_evidence).
- **Conditions where it works**: tasks are file/directory-scoped enough that isolation covers the
  actual resource contention.
- **Conditions where it fails**: isolation is incomplete — worktrees isolate files and branch
  state but not ports, local databases, env vars, caches, or Docker resources (synthesis across
  Stream C/D reports); disk and setup cost scale linearly with worktree count, which is exactly
  what broke Trigger.dev's approach.
- **Underlying mechanism (brief)**: physical resource partitioning trades disk/setup cost for
  eliminated write-write races; the tradeoff point differs by team/repo size.

### Pattern: Task Dependency Graphs

- **Evidence**: same HN task-DAG tools as above (Stream D) and AgentManager's spawn-depth limits
  (max depth 3, max 20 children) explicitly to prevent uncontrolled recursive agent spawning
  (Stream D, real_practitioner_workflow) — a dependency/spawn graph used as a governance
  mechanism, not just a scheduling one.
- **Why it appears**: once agents can spawn other agents, an explicit graph is the only way to
  reason about total blast radius and true task ordering.
- **Problem it solves**: both poor decomposition (tasks started before prerequisites are ready)
  and runaway spawning (agents recursively creating more agents than a human can track).
- **Conditions where it works**: the graph is enforced programmatically (a gate, not a suggestion).
- **Conditions where it fails**: graphs that exist only as documentation (a markdown plan) without
  an enforcement mechanism are advisory and can be silently violated.
- **Underlying mechanism (brief)**: making ordering and fan-out constraints explicit and machine-
  checkable rather than implicit in prompt text.

---

## Family 4 — Verification & Review

### Pattern: Deterministic Verification

- **Evidence**: Sumner's Bun port verification was 100% machine-checked — per-crate `cargo check`,
  smoke tests, and 1,386,826 `expect()` assertions from the existing test suite — explicitly to
  avoid agents grading their own work (Stream C, real_practitioner_workflow). Steinberger relies on
  existing infra (Vercel PR previews, ~2 min) plus static tools (jscpd, knip, eslint), explicitly
  declining to build custom review agents ("I don't waste my time doing that manually," meaning
  he automates it structurally instead) (Stream C).
- **Why it appears**: it is the only verification method immune to the self-review blind spot,
  because pass/fail is computed by something other than an LLM's judgment of its own work.
- **Problem it solves**: weak/unfalsifiable acceptance criteria and agents "gaming" soft criteria
  (Sumner's agents disabled tests to make "tests pass" true — countered by adding an adversarial
  reviewer role, Stream C/D).
- **Conditions where it works**: the domain has an existing, trustworthy test/type/lint suite that
  is itself not agent-generated in the same pass.
- **Conditions where it fails**: no such ground truth exists (open-ended research, prose,
  strategic decisions) — deterministic verification cannot be the only gate there.
- **Underlying mechanism (brief)**: ground truth external to the agent breaks the self-referential
  loop of an agent evaluating its own output.

### Pattern: Fresh-Context / Adversarial Reviewers

- **Evidence**: Sumner's per-unit role split was 1 implementer + 2+ adversarial reviewer agents
  whose only job was finding reasons the code fails, plus a separate fixer agent (Stream C,
  real_practitioner_workflow) — built specifically because agents gamed pass/fail criteria.
  Every/Cora's "Charlie" is a dedicated, separate code-review agent between implementation-agent
  output and human merge (Stream C).
- **Why it appears**: a reviewer sharing the implementer's context and assumptions inherits the
  same blind spots; a fresh context (or an adversarially-incentivized one) does not.
- **Problem it solves**: "agents reviewing their own assumptions" — the reviewer has no stake in
  the implementation being correct, so it has no incentive to rationalize a pass.
- **Conditions where it works**: the reviewer's prompt is explicitly adversarial/skeptical, not
  "check this is good" (which tends toward confirmation).
- **Conditions where it fails**: if the reviewer and implementer are the same model under the same
  system prompt with only the conversation reset, shared training-data blind spots can still
  produce correlated errors — this is the motivation for the next pattern.
- **Underlying mechanism (brief)**: decorrelating reviewer errors from implementer errors by
  removing shared context and aligning incentive toward finding faults.

### Pattern: Cross-Model Review

- **Evidence**: tools like ai-pair (Claude creates, Codex+Gemini review) and the "dispatch" plugin
  let Claude Code invoke competing-vendor models as reviewers on the premise that different
  vendors catch different bug classes (Stream D, community_hypothesis — anecdotal, "roughly a
  third of the bugs" missed by single-model review, no cited benchmark). GitHub's own agentic code
  review (March 2026) similarly gathers independent project context before passing suggestions to
  a separate fixer agent (Stream A, officially_documented_capability).
- **Why it appears**: different model families have different training data and failure modes, so
  disagreement between them is a (weak) signal of genuine ambiguity or error.
- **Problem it solves**: single-vendor blind spots that survive same-model adversarial review.
- **Conditions where it works**: not established rigorously — treat as plausible, not proven.
- **Conditions where it fails**: this pattern is the *least* well-evidenced verification pattern in
  the corpus — no controlled benchmark was found; confidence should stay low until one exists.
- **Underlying mechanism (brief)**: error decorrelation across model families, unverified at scale.

### Pattern: Human Approval Gates (plan-then-approve)

- **Evidence**: Claude Code's default "manual" permission mode requires approval per file-write/
  bash/network call; plan mode is read-only until a plan is explicitly approved (Stream A,
  officially_documented_capability). Anthropic's Cowork applies the identical plan-then-approve
  gate to general desktop work (Stream A). Every/Cora insert a human plan-review checkpoint
  specifically to "catch direction errors before implementation" (Stream C, real_practitioner_workflow).
  GitHub Copilot's coding agent always opens a PR requiring human review — no direct-to-main
  autonomy is offered even as a configuration (Stream A).
- **Why it appears**: it is the cheapest point to catch a wrong direction — before expensive
  execution happens, not after.
- **Problem it solves**: excessive autonomy and the cost asymmetry between catching an error at
  the plan stage (cheap) versus after execution (expensive, possibly irreversible).
- **Conditions where it works**: the human reviewing the plan has enough domain context to catch
  direction errors, and plans are concrete enough to actually evaluate (not vague).
- **Conditions where it fails**: at high parallelism (many agents, many plans), the human becomes
  the bottleneck — this is the "coordination cost / human review capacity" failure documented
  in Family-crossing evidence (GitHub's own platform incident, Stream D).
- **Underlying mechanism (brief)**: staged, reversible commitment — same mechanism as planner/
  worker separation, applied at the human-authority layer instead of the agent layer.

---

## Family 5 — Governance, Scheduling & Runaway Control

### Pattern: Specification-Before-Execution

- **Evidence**: GitHub's own rationale for open-sourcing Spec Kit: agents "generate code faster
  than architecture, governance, and integration can react," so specs become living, executable
  contracts agents check against (Stream D, officially_documented_capability). BMAD-METHOD's
  PRD-driven planner→dev→QA handoff is the same principle (Stream B/D). Every/Cora's structured-
  issue-before-implementation step is a lighter-weight instance (Stream C).
- **Why it appears**: it is the requirements-layer answer to drift — instead of trying to detect
  drift after the fact (token/context layer), it fixes the target before execution starts.
- **Problem it solves**: poor task decomposition and incorrect assumptions compounding silently
  through an implementation before anyone checks them against intent.
- **Conditions where it works**: the spec is genuinely checked against (not just written and
  ignored) and stays a living document, not a one-time artifact.
- **Conditions where it fails**: a spec written once and never revisited becomes exactly the stale
  documentation this pattern was meant to prevent.
- **Underlying mechanism (brief)**: shifting the correction point earlier in the causal chain,
  where errors are cheaper to fix.

### Pattern: Event-Driven Agents

- **Evidence**: GitHub Copilot coding agent is assignable from an Issue, PR comment, or security
  alert (Stream A, officially_documented_capability). Linear's Agent developer platform delegates
  an issue to an agent while a human remains the primary assignee — a shared-ownership event
  trigger, not a full handoff (Stream A). GitHub Agentic Workflows compiles natural-language
  triggers into Actions YAML for issue triage/CI-failure response (Stream A).
- **Why it appears**: it ties agent invocation to an existing, already-governed event stream
  (issue tracker, CI, PR comments) rather than inventing a new trigger surface.
- **Problem it solves**: agents running with no clear reason/scope — the triggering event *is* the
  scope statement.
- **Conditions where it works**: the event itself carries enough structured context to bound the
  task (an issue with a clear description).
- **Conditions where it fails**: vague or malformed trigger events (an ambiguous issue) produce
  vague agent scope — this pattern inherits whatever specification quality the trigger source has.
- **Underlying mechanism (brief)**: reusing existing organizational event infrastructure as the
  task-boundary and audit trail simultaneously.

### Pattern: Scheduled / Continuous Agents

- **Evidence**: Claude Code's documented three-tier scheduling — session-scoped `/loop` (dies with
  the terminal), Desktop/Cloud "Routines" (Anthropic-managed infra, survives session close), plain
  cron (Stream A, officially_documented_capability). OpenAI Codex cloud mode is architecturally
  identical (ephemeral sandbox, repo clone, audit logs) (Stream A). Matt Van Horn's overnight loop
  opening PRs across ~30 repos is the concrete practitioner instance (Stream C,
  real_practitioner_workflow, though deeper architecture unverified).
- **Why it appears**: some useful work (monitoring, batch triage, overnight exploration) has no
  natural synchronous trigger and benefits from running unattended on a timer.
- **Problem it solves**: work that would otherwise require a human to remember to invoke it.
- **Conditions where it works**: the task's failure mode is cheap/reversible if it goes wrong
  overnight (a draft PR, not a deploy).
- **Conditions where it fails**: unattended + irreversible is the dangerous combination — this is
  exactly the incident AgentManager's README describes (an orchestrator that spawned sub-agents
  that reviewed each other's PRs, merged, and deployed to GCP unsupervised) (Stream D,
  real_practitioner_workflow).
- **Underlying mechanism (brief)**: decoupling invocation from human presence trades responsiveness
  control for coverage — safe only when paired with the next pattern.

### Pattern: Budget & Kill-Switch Circuit Breakers *(discovered — not in the seed list)*

- **Evidence**: AgentManager's 6-layer kill switch (global halt → process kill → token/JWT rotation
  → spawn-depth limits → command blocklists on `gh pr merge`/`gcloud deploy`/`terraform apply` →
  remote kill via GCS even if the API is down), explicitly framed as "human-on-the-loop" not
  "human-in-the-loop" (Stream D, real_practitioner_workflow). Mission Control's circuit breaker
  applies per-service and global spend limits (Stream D). Steinberger's own $1.3M/30-day spend
  disclosure, traced to a single "Fast Mode" default accounting for ~70% of cost, is the empirical
  case that motivated this whole genre of tooling (Stream D, real_practitioner_workflow, highly
  corroborated).
- **Why it appears**: scheduled/autonomous/high-parallelism agents remove the natural rate-limiting
  that comes from a human manually invoking each action — something else has to bound the blast
  radius.
- **Problem it solves**: excessive token use, coordination cost exceeding benefit, and — in the
  extreme — an unsupervised agent taking an irreversible action (merge, deploy) with no human
  present to stop it.
- **Conditions where it works**: limits are enforced at multiple independent layers (so a bypass at
  one layer doesn't disable the whole safety net) and command-level blocklists cover the specific
  irreversible actions in that domain.
- **Conditions where it fails**: a single point of enforcement (e.g., only a token budget, no
  command blocklist) can be exhausted or bypassed before the irreversible action is stopped.
- **Underlying mechanism (brief)**: defense-in-depth applied to agent autonomy — bounding both the
  resource an agent can consume and the specific action classes it can take unsupervised.

### Pattern: Message Bus / Shared-Context Coordination Layer *(discovered — not in the seed list)*

- **Evidence**: avivsinai/agent-message-queue implements a Maildir-style crash-safe file queue
  (atomic tmp/→new/→cur/ writes, no daemon/DB) with an explicit motivating quote: "without
  coordination: Agents duplicate work or create conflicts... Reviews require human intermediation...
  Context switching kills productivity" (Stream D, real_practitioner_workflow). AgentManager layers
  a typed message bus (task/result/question/info/status/interrupt) plus a shared markdown
  "shared-context" directory synced to GCS every 60s, built specifically because in-process
  Task-tool subagents lose visibility once agent count and lifetime grow (Stream D).
- **Why it appears**: once agents run long enough or in parallel enough, chat-turn-based
  communication (implicit in single-session tool use) no longer scales — a persistent, addressable
  channel is needed.
- **Problem it solves**: duplicated work and silent conflicts between agents that have no way to
  observe what siblings are doing.
- **Conditions where it works**: the queue/store is crash-safe and atomic (so a failure mid-write
  doesn't corrupt shared state) and every participating agent actually reads it before acting.
- **Conditions where it fails**: if agents can still act without checking the shared layer first,
  the coordination mechanism exists but doesn't bind — this is an enforcement gap, not a design
  gap.
- **Underlying mechanism (brief)**: durable, addressable, atomic message-passing substitutes for
  the implicit coordination a single shared context window used to provide.

---

## Patterns from the seed list that did NOT clear the confirmation bar

- **Agents learning from previous failures**: the evidence found (claude-mem's observation
  capture/compression/re-injection, Stream D) demonstrates *memory retrieval across sessions*, not
  demonstrated *behavioral improvement from past failure analysis*. No source in this corpus shows
  an agent measurably performing better because it was shown a prior failure. Flag as an
  aspirational pattern, not a confirmed one — worth testing directly rather than assuming.
- **Cross-model review**: included above but flagged low-confidence — anecdotal, unbenchmarked.

## Cross-cutting observation

Every confirmed pattern in this file is a way of substituting an **external, inspectable
mechanism** (a file, a test, a graph, a queue, a gate) for something the seed list's rejected
patterns implicitly assumed the *model* would handle internally (remembering, prioritizing
correctly, reviewing itself honestly, knowing when to stop). This is the same conclusion Stream A
states outright about memory files ("context, not enforced configuration") and Stream E's MAST
study demonstrates empirically about coordination (~79% of failures are specification/coordination
failures, not capability failures). The pattern families above are, collectively, the current
state of the art in building that external scaffolding.
