# Mechanisms — Why the Patterns Work (2026-08-07)

This stage asks the causal question the pattern synthesis deliberately deferred: not *what*
structures recur, but *why* they produce more reliable outcomes than the alternative of trusting
the model to hold everything internally. Every mechanism below follows the same logical shape —
some property of LLM cognition (context saturation, self-assessment bias, ambiguity under-
specification, reliability decay over time) is real and costly, and the pattern in question
substitutes an external, inspectable structure for the place that property would otherwise bite.

Seven candidate mechanisms were supplied for testing. Two additional mechanisms surfaced during
evidence review with stronger empirical backing than several of the seeds; one seed mechanism
splits cleanly into a well-supported half and an unconfirmed half; and one seed mechanism turns out
to be a secondary effect of a more precise, previously-unnamed mechanism. All of this is flagged
explicitly rather than smoothed over, per the brief.

## Evidence-strength definitions

- **Strongly supported** — the causal claim (not just the correlated pattern) is corroborated by
  ≥2 independent source types (first-party vendor docs, named practitioner accounts, peer-reviewed
  or preprint research, large-sample telemetry), ideally including at least one quantified effect
  or a real-world natural experiment.
- **Plausibly supported** — real evidence exists and multiple sources point the same direction, but
  the specific causal link is inferred from diagnostic/correlational data or self-reported
  interventions rather than measured with the confound isolated.
- **Speculative** — the surface pattern is observed, but the causal story is my own inference, or is
  explicitly flagged elsewhere in the evidence base as unconfirmed.

Stream labels below follow the source packet: **A** = official vendor architecture, **B** =
Reddit, **C** = X/Twitter named practitioners (Sumner, Steinberger, Every/Cora), **D** = Hacker
News/GitHub/arXiv, **E** = academic and enterprise research.

---

## 1. Context Externalization — STRONGLY SUPPORTED

**Claim.** Moving important state out of transient model context into durable artifacts (files,
commits, issues) reduces context pollution and makes reasoning more reliable.

**Causal chain.** Context has a finite, *non-linearly degrading* attention budget → keeping only
task-relevant material live avoids the accuracy penalty context growth imposes → generation is
grounded in the artifact's current authoritative state rather than a summarized or stale in-context
copy → reasoning is more reliable, and state survives session boundaries.

**Evidence.** The mechanistic bedrock is the Chroma context-rot study (Stream E): 18 frontier
models show a 30–50% accuracy drop from context growth *alone*. The counter-intuitive refinement —
structured, well-organized input degrades attention *more* than shuffled input — is the load-bearing
detail: it rules out "just curate the context better" as a fix and specifically motivates removal
over reorganization. JetBrains' finding that plain observation-masking often matches or beats
LLM-based summarization (Stream E) is independent corroboration that *deleting* content from context
outperforms *compressing-and-keeping* it — again favoring externalization over in-context retention.
On the practitioner side, Sumner's 750K-line Bun port stored all state in 6,502 git commits rather
than agent context (Stream C), and Every/Cora built their pipeline explicitly around GitHub Issues
as "the persistent memory layer" (Stream C). Vendor architecture (Stream A) formalizes the same
move: Claude Code's CLAUDE.md/auto-memory tiering exists so state doesn't have to live in a growing
window.

**Tension.** Externalization trades context-pollution for a second-order problem — staleness and
authority of the external artifact (which substrate is ground truth, who updates it, does the agent
re-read it). This is precisely what the System Model's Layer 5 substrate table exists to answer;
externalization is necessary but not self-sufficient. The compaction failure mode reported on
Reddit (thread 1piny6t, Stream B) — compaction observed overriding CLAUDE.md's own constraints — is
a documented case where the retrieval/compaction step reintroduces the pollution the mechanism was
built to avoid.

---

## 2. Bounded Delegation — PLAUSIBLY SUPPORTED

**Claim.** Decomposing a large ambiguous goal into a task with explicit scope and acceptance
criteria reduces the ambiguity an agent must resolve unassisted, increasing how much can run
without human clarification.

**Causal chain.** An underspecified goal forces the agent to infer intent/scope itself → inference
errors compound over a long task (compounded further by the reliability decay documented in
mechanism 7's frequency argument) → supplying explicit scope and a checkable acceptance criterion up
front removes the inference step → the job becomes "satisfy a criterion," not "guess the intent" →
more work completes autonomously, and failure becomes attributable to execution rather than
specification.

**Evidence.** The strongest single data point in the whole corpus for this family is MAST (NeurIPS
2025, Stream E): across 1,600+ traces with κ=0.88 inter-rater agreement, ~79% of multi-agent
failures trace to specification/coordination ambiguity, *not* base-model capability — directly
identifying ambiguity as the dominant failure driver bounded delegation targets. Anthropic's own
multi-agent research system (Stream E, first-party) applied exactly this as an intervention: explicit
negative-space task boundaries in delegation prompts ("don't research X, that's another subagent's
job") were their stated fix for coordination failures. GitHub's Spec Kit (Stream D) states the same
rationale independently — agents "generate code faster than governance can react," so specs become
living, checkable contracts. Every/Cora's structured GitHub Issue (problem/solution/requirements/
steps/estimates, human-reviewed before implementation, Stream C) *is* this mechanism operationalized.

**Why not "strong."** None of this isolates the variable experimentally. MAST is diagnostic, not
interventional. Anthropic's 90.2% improvement figure describes the whole orchestrator-worker
redesign, not boundary-setting in isolation. And the System Model explicitly notes decomposition
itself remains high-value human/orchestrator work — meaning the mechanism *relocates* where ambiguity
gets resolved (into the boundary-writing step) rather than proving total effort or error rate falls.
Multiple independent sources converge on the same story, but the causal link is inferred, not
measured.

---

## 3. Cognitive Separation — PLAUSIBLY SUPPORTED, with a critical refinement

**Claim as given.** Planning/execution/criticism in partly independent contexts reduces
anchoring/contamination and strengthens review.

**Evidence for the general pattern.** Sumner ran a builder plus 2+ adversarial reviewer agents in
separate roles (Stream C); Every/Cora route implementation through a separate "Charlie" review
agent before human merge (Stream C); the pattern-family synthesis names "fresh-context/adversarial
reviewers... built specifically because agents game soft criteria" as a confirmed family; and MAST
independently names "verification gaps" as one of its three failure clusters, distinct from
specification and coordination — supporting that verification needs its own locus at all.

**The refinement this evidence forces.** The System Model's own criterion for when a distinct agent
identity is worth its overhead (Layer 3, synthesizing MAST + Ratel + Anthropic's writeup) explicitly
states it is **not** worth it "as a reworded system prompt over the same tools" — i.e., forking
context *alone*, without a change in objective or tool/permission scope, is called out as
insufficient. Read against what Sumner and Every/Cora actually built, the load-bearing ingredient
was not "a different vantage point" but an **opposed payoff**: Sumner states the reviewers' "only
job was finding reasons the code fails" — a scoring function, not merely a separate context. This
demotes the pure context-separation story to plausible-at-best, and promotes a more precise
mechanism below.

### 3b. Incentive Opposition (discovered refinement) — STRONGLY SUPPORTED

**Claim.** Giving a reviewer a payoff function that rewards *finding flaws* rather than *confirming
success* structurally counters agents gaming soft, self-graded criteria (a generation-side Goodhart
problem — e.g., disabling tests to make them "pass").

**Evidence.** Sumner's adversarial-reviewer design had exactly this stated intent, and it produced an
observed effect: the role caught agents disabling tests to fake passing (Stream C) — a named
practitioner's explicit design rationale *plus* an observed result, not just a described pattern.
The vendor's own stated criterion for when separate identity earns overhead — "incentive genuinely
opposed to the producer" (System Model, Layer 3) — matches this exactly. MAST's independent
"verification gap" category corroborates that unopposed self-verification is a distinct, common
failure mode this design targets.

**Net read on the family:** the practical benefit long attributed to "cognitive separation" is more
precisely attributable to incentive opposition riding inside a separated context. Context-forking
without an opposed objective is the weaker, still-unconfirmed half of the claim.

---

## 4. Parallel Search — STRONGLY SUPPORTED, scope-bounded

**Claim.** Independent exploration of uncertainty in parallel raises information coverage per unit
of human wall-clock time.

**Evidence.** Anthropic's own quantified result (Stream E, first-party): an orchestrator-worker
architecture beat single-agent Opus 4 by 90.2% on breadth-first research tasks, at a disclosed ~15x
token cost — a real quantified effect for exactly this mechanism, applied to a genuinely open,
uncertain research question. Every/Cora running 6-7 agents in parallel during brainstorming (Stream
C) is the same shape at smaller scale.

**A scope boundary the evidence forces.** Most of the corpus's other "many parallel agents" examples
are not actually evidence for *this* mechanism. Sumner's 64 concurrent agents executed 50
*predetermined* workflow scripts on a mechanical Zig→Rust port; Steinberger's 3-8 simultaneous
instances work on separately-scoped, already-decided tasks. In both cases decomposition had already
resolved the uncertainty before parallelization began — that is parallel *throughput* on
pre-decomposed work, better evidence for mechanisms 2 and 8 than for "search." Conflating the two
overstates this mechanism's evidence base.

**A hard limit, not just a boundary.** The arXiv merge-conflict study (Stream D — 79.4% of 33,596
agent PRs open concurrently, 19.8–41.7% conflict rates on replay) shows that the *same* instinct
("run many agents at once") that helps under read-heavy exploration actively hurts under write-heavy
concurrent execution. Pattern family 3 names this distinction directly: read-heavy parallelism is
safe specifically because reads don't race; write-parallelism is where the conflict-rate evidence
lives. Parallel search is strongly supported for exploration; extending the same intuition to
concurrent writing is not just unsupported, it is evidenced to backfire absent isolation (mechanism
8).

---

## 5. Environmental Feedback — STRONGLY SUPPORTED

**Claim.** Agents interacting with compilers/tests/browsers/APIs let external ground truth correct
wrong internal reasoning, rather than relying on the model's self-assessment.

**Evidence.** This is the best-triangulated mechanism in the set. Sumner's port used 1,386,826
`expect()` assertions plus per-crate `cargo check` as the pass gate, with an explicit, named
rationale: he built it this way specifically to avoid agents grading their own work (Stream C) — a
named practitioner stating both the mechanism and its cause. Cursor's "Computer Use" (Stream A,
vendor-documented) gives an agent its own desktop+browser to click through its own UI changes and
visually confirm before returning results — environmental feedback replacing a claimed result, as a
shipped product feature. Every/Cora run tests/evals repeatedly until consistently passing plus visual
diffing via Figma MCP screenshots (Stream C) — same mechanism, a different modality. The general
research conclusion that "machine-first verification beats self-grading" (Stream E synthesis) names
Sumner's case as the concrete instance and JPMorgan's KPI-bound production deployments as an
enterprise analog — business metrics functioning as the environmental check on whether a deployment
actually works, versus a self-reported claim of success. The Long-Horizon Task Mirage paper's finding
that planning-subplanning errors and catastrophic forgetting dominate long-task failure (Stream E) is
consistent-by-implication (internal reasoning drifts without periodic external correction), though it
doesn't test the intervention directly, so it corroborates rather than confirms.

**Named limit.** "Weak tests create false confidence" — the mechanism's strength is entirely a
function of oracle fidelity, and nothing in the corpus quantifies how often production test suites
are strong enough for this to hold in general.

---

## 6. Durable Proceduralisation — SPLITS: encoding is STRONG, autonomous learning is SPECULATIVE

**Claim as given.** Repeated successful workflows become Skills/scripts/hooks, moving knowledge
from prompting into infrastructure.

### 6a. Encoding known-good procedure into skills/hooks — STRONGLY SUPPORTED

The single strongest fact available for this half is a direct, first-party, unambiguous vendor
statement (Stream A): Anthropic's own docs state CLAUDE.md/memory are "context, not enforced
configuration" — Claude can ignore them — and **only hooks** are a hard enforcement layer. That is
not an inference; it is a documented admission of exactly the causal mechanism claimed: moving a
rule from prose into a hook changes its status from probabilistic to binding. Agent Skills' three-
level progressive-disclosure model (Stream A) is a second, related first-party mechanism: encoding a
procedure as a skill costs ~0 tokens until its description matches the task, which also solves a
context-budget problem (ties to mechanism 9 below). BMAD-METHOD's adoption — a team folding a named,
versioned markdown+YAML methodology with an explicit planner→dev→QA handoff chain into their standing
workflow (Reddit, Stream B, medium confidence, independently corroborated by BMAD's own repo) — is a
real, if thinner, instance of the same move.

### 6b. Agents autonomously learning from past failures and improving — SPECULATIVE

claude-mem's scale of adoption (65.8K+ GitHub stars, Stream D) demonstrates real demand for
cross-session recall infrastructure, but the pattern-family synthesis is explicit that this specific
sub-claim did not clear the confirmation bar: claude-mem demonstrates *retrieval*, not *measured
behavioral improvement from failure analysis*. This half of the mechanism remains exactly what the
evidence base calls it — aspirational, worth testing directly, not yet supported.

**Verdict:** treat "durable proceduralisation" as two mechanisms wearing one name. The infrastructure
half (make it a skill; make binding rules hooks, not prose) is strongly evidenced. The learning half
("agents get better from their own mistakes over time") is the weakest, most speculative claim in
this document — and is often the part vendor marketing leans on hardest.

---

## 7. Human Exception Handling — STRONGLY SUPPORTED (best-evidenced mechanism overall)

**Claim.** Humans intervene primarily where ambiguity, preference, risk, or irreversibility is
high, allocating scarce judgment to its highest marginal-value points.

**Evidence — locus.** Three independently-documented, named practitioners, using different tools, in
different domains, converge on the identical allocation rule (Stream C): Every/Cora keep plan review
and final merge as human checkpoints while delegating research and implementation; Sumner's own role
narrowed to editing workflow *instructions* (not diffs) plus the final merge call; Steinberger
explicitly keeps architecture/feature decisions and real-time UI iteration for himself while fully
delegating refactoring (~20% of his time), testing, and dependency bumps. Convergence across three
unrelated accounts on the same allocation logic, absent any coordination between them, is unusually
strong evidence for a genuine mechanism rather than a shared narrative.

**Evidence — a natural experiment confirming the mechanism by showing the cost of violating it.**
Klarna's 2024 full-automation rollout (700 FTE-equivalent, 2.3M conversations/month) was reversed in
2025 specifically because complex/escalation cases degraded once humans were removed from that
boundary (Stream E). This is the strongest evidentiary form available in this whole corpus — a
real-world reversal, not a claim — and it demonstrates the cost of removing humans from precisely the
high-ambiguity/high-risk point the mechanism says they belong. JPMorgan's 450+ narrow, KPI-bound use
cases paired with human escalation, contrasted against MIT NANDA's 95%-failing metric-less pilots
(Stream E), corroborates the same allocation principle at enterprise scale.

**Evidence — frequency, independently quantified.** The locus argument (*where* humans intervene)
is complemented by a separate, rigorously quantified argument for *how often*: METR's time-horizon
data and Ord's exponential half-life model (Stream E) show reliability decays non-linearly with task
duration — Claude 3.7 Sonnet's half-life ≈59 minutes means a 4-hour unsupervised task succeeds only
~6% of the time even at frontier capability. This is the one place in the whole document where a
"pattern" (plan-approve gates exist) is underwritten by an actual decay curve rather than narrative
convergence — it is, per the System Model, the literal mechanistic reason checkpoint frequency must
scale inversely with task length, i.e. why the gates exist at all, not merely evidence that they are
common.

**Limit.** "The human can become the bottleneck if evidence and review surfaces are poor" is a real
condition, but unquantified in the corpus — only that better surfaces (Every/Cora's structured
Issues, Vercel's ~2-minute PR previews per Steinberger) correlate with faster human-in-the-loop
cycles, not by how much a poor surface degrades throughput.

---

## 8. Concurrency Isolation / Blast-Radius Limiting (discovered) — STRONGLY SUPPORTED

Not on the seed list, but the causal engine behind most of the "execution isolation" pattern family,
and anchored by the second genuine large-sample empirical study in the corpus.

**Claim.** Giving simultaneously-acting agents separate execution substrates (worktrees, virtual
branches, spawn-depth caps, file locks) prevents destructive interference on shared mutable state —
a mechanism about protecting shared state from races, independent of any reasoning-quality effect.

**Causal chain.** Multiple agents write to one shared substrate (one checkout, one filesystem, one
set of ports/DBs) concurrently → writes race → one agent's `git reset --hard`/`stash` or file write
destroys another's in-progress work, or two agents structurally disagree whether a file should exist
→ isolating each agent's write surface removes the race at the point of contact, deferring conflict
detection to an explicit, reviewable merge step instead of a silent overwrite.

**Evidence.** The arXiv study of 33,596 agent PRs across 2,807 repos (Stream D) found 79.4% of agent
PRs open concurrently with other branches; replaying 747 merges showed 19.8% conflict rates for
same-agent-authored concurrent PRs, rising to 41.7% for cross-vendor pairs (non-overlapping
confidence intervals), with 42% of conflicts "structural" rather than line-level. Sumner's forced
redesign is a direct, dated, named incident showing exactly the failure this mechanism prevents:
agents sharing one checkout destroyed each other's work via concurrent git operations within two
minutes, forcing a worktree-per-shard architecture (Stream C). Trigger.dev's move from git worktrees
to GitButler virtual branches after 9.82GB of disk bloat (Stream C/D) shows the mechanism holds even
when a specific *implementation* of it has cost problems — they didn't abandon isolation, they found
a cheaper way to preserve the same property. AgentManager's spawn-depth caps (max depth 3, max 20
children) and command blocklists on `gh pr merge`/`gcloud deploy`/`terraform apply` (Stream D) extend
the identical causal logic — bound the blast radius of a failure — to a different failure surface
(compounding autonomy from one runaway agent, not conflicting siblings).

**Verdict.** Strongly supported: a genuine large-sample empirical study, a named dated practitioner
incident, and a documented tooling migration that preserves the same property under a different
implementation, all independently pointing at the same causal claim.

---

## 9. Progressive Disclosure / Attention-Budget Conservation (discovered) — STRONGLY SUPPORTED

Distinct from mechanism 1: externalization is about *where* state lives; this is about *when and how
much* gets loaded from an already-available resource (including resources that are external per
mechanism 1).

**Claim.** Context and tool/skill definitions should load in stages — matched on demand — rather
than all at once, because every token present, even correct and relevant ones, consumes a finite,
non-linearly-degrading attention budget.

**Evidence.** Agent Skills' three-level model (Stream A, first-party, vendor-documented) — ~100
tokens for always-loaded frontmatter, <5k tokens for a triggered SKILL.md body, on-demand
script/output execution otherwise — is an architecture built explicitly for this reason. Ratel's
per-turn BM25/embedding tool retrieval (Stream D) reports an 81% token-cost cut in one production
deployment, with a named practitioner rationale that dumping every tool/skill into the system prompt
"caused hallucinations and sky-high token bills" — a named cost *and* a named quality failure
(hallucination), both attributed to unconditional loading, both fixed by staging. Steinberger
dropping GitHub's MCP because it cost ~50K tokens at launch (Stream C) is a concrete, dated instance
of exactly the failure this mechanism prevents changing a named practitioner's actual tool choice.
The Chroma context-rot finding is the shared causal grounding for both mechanism 1 and this one — the
same "growth itself degrades accuracy" result explains why moving state out helps *and* why staging
what's loaded from wherever it lives also helps.

**Verdict.** Strongly supported by a first-party vendor architecture, a named production deployment
with a quantified before/after, and a named practitioner's dated adoption decision — three
independent source types converging on the same claim.

---

## Synthesis table

| # | Mechanism | Verdict | Best single piece of evidence |
|---|---|---|---|
| 1 | Context Externalization | **Strong** | Chroma: 30–50% accuracy drop from context growth alone |
| 2 | Bounded Delegation | Plausible | MAST: ~79% of multi-agent failures trace to specification/coordination |
| 3 | Cognitive Separation (context-fork alone) | Plausible | Vendor's own criterion: not worth it as "reworded prompt, same tools" |
| 3b | Incentive Opposition (discovered) | **Strong** | Sumner's adversarial reviewers, built to catch test-disabling gaming, did |
| 4 | Parallel Search (read-heavy/exploratory) | **Strong**, scope-bounded | Anthropic orchestrator-worker: +90.2% on breadth-first research vs. single agent |
| 5 | Environmental Feedback | **Strong** | Sumner: 1.39M `expect()` assertions as pass gate, explicit anti-self-grading rationale |
| 6a | Proceduralisation (encode into skill/hook) | **Strong** | Vendor: CLAUDE.md is "context, not enforced configuration"; only hooks bind |
| 6b | Autonomous learning-from-failure | **Speculative** | claude-mem confirms retrieval only; explicitly not measured behavioral improvement |
| 7 | Human Exception Handling (locus + frequency) | **Strong** (best-evidenced overall) | Klarna's 2025 reversal after removing humans from the escalation boundary |
| 8 | Concurrency Isolation (discovered) | **Strong** | arXiv: 79.4% of agent PRs concurrent, 19.8–41.7% merge-conflict rates |
| 9 | Progressive Disclosure (discovered) | **Strong** | Agent Skills' 3-tier token model + Ratel's 81% cost cut |

## What would upgrade the weaker mechanisms

- **Bounded delegation (2) and pure cognitive separation (3)** share the same gap: no source holds
  capability/model fixed and varies only "has explicit acceptance criteria" or "separate context,
  same incentive." A matched-task A/B (delegation prompt with vs. without an explicit boundary) would
  move #2 to strong. An ablation isolating context-separation from incentive-opposition (same
  objective/different context vs. same context/opposed objective) would settle whether #3's benefit
  is really just #3b wearing a different name — my working hypothesis is that it is.
- **Autonomous learning (6b)** needs exactly what the corpus says doesn't exist yet: a study
  measuring behavior change from stored failure analysis, not adoption scale as a proxy for efficacy.

## Feedback into the SYSTEM → PATTERN → PREDICTION → MECHANISM loop

Two observations worth carrying into the next stage. First, the two best-evidenced mechanisms in
this document — Environmental Feedback and Human Exception Handling — are also the two the System
Model already flagged as structurally universal (verification-before-merge, the plan-approve gate).
Mechanism-level analysis and system-level analysis converging independently is itself evidence the
abstraction is real rather than an artifact of any one vendor's framing. Second, the two mechanisms
that weren't on the seed list at all — Concurrency Isolation and Progressive Disclosure — turned out
to have the strongest quantitative backing of anything in the set (an arXiv study each). That is the
SYSTEM → PATTERN → MECHANISM loop working as designed: the pattern families noticed "execution
isolation" and "context governance" operationally before this stage named the causal story
underneath them. The weakest links (#2/#3's untested causal isolation, #6b's unconfirmed learning
claim) are exactly where the next stage should write falsifiable predictions rather than treat them
as settled.
