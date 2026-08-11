# Yuji's Personal Agentic Architecture

Capstone deliverable of the agentic-workplace research project. Built by critiquing Yuji's own
starting draft against the evidence gathered in `systems.md`, `patterns.md`, `failure-modes.md`,
`mechanisms.md`, and `predictions.md`, and against what is *actually already running* in
`/home/yuji/Desktop/YujiProject` (`ai-core/agents/`, `ai-core/millionaire/`,
`ai-core/configs/projects.json`, and the corrupted `~/.codex/AGENTS.md`).

Yuji's draft was:

```
YUJI -> PRINCIPAL AGENT -> [DOMAIN CONTEXT, TASK SYSTEM] -> ORCHESTRATOR ->
[Research agents, Builder agents, Critic agents] -> VERIFICATION -> ARTIFACT ->
Human decision -> MEMORY UPDATE (feeding back)
```

That draft is directionally correct — it already has a principal, domain context, a task system,
and a feedback loop, which most naive "one big agent" designs lack. But held against the evidence
it has eight specific gaps. Section 1 lists each gap, the fix, and the citation. Section 1 also
contains the corrected diagram.

---

## 1. What changed, and why

### Gap 1 — one decision gate, placed too late

The draft has a single "Human decision" node, positioned *after* the artifact is built. Every
piece of first-party evidence gathered says this is the wrong place to put the *only* gate:
Every/Cora, Sumner, and Steinberger all independently converge on **plan review before execution**
as the cheapest point to catch a wrong direction (Mechanism 7, the best-evidenced mechanism in the
whole study), and MAST's finding that ~79% of multi-agent failures are specification/coordination
errors means most of what goes wrong is wrong *before* any building starts. Waiting until the
artifact exists to involve Yuji means paying full execution cost for mistakes a plan-review gate
would have caught for free.

**Fix:** two explicit gates, not one — a **plan-approval gate** before the orchestrator spawns any
work, and a **pre-irreversible-action gate** before merge/publish/trade/deploy. This also
operationalizes Prediction 5 and directly answers the task's requirement to audit that no
workflow "quietly removes Yuji from an escalation boundary" — Klarna's 2024→2025 reversal is the
negative case for what happens when that second gate is missing, and `ai-core/millionaire`'s own
fail-closed `allocator_gate.py` shows Yuji has already intuited this for trading; the same
discipline needs to generalize to every domain, not stay siloed to crypto.

### Gap 2 — "Critic" and "Verification" are collapsed into one thing

The draft lists Critic as an agent type and Verification as a separate downstream phase, but
doesn't distinguish *why* they're different. The evidence says they rest on two different,
independently-strong mechanisms that must not be merged: **Environmental Feedback** (deterministic,
machine-checkable — tests, lint, source-existence checks; Sumner's 1.39M `expect()` assertions,
built explicitly to avoid self-grading) and **Incentive Opposition** (a reviewer whose payoff is
"find flaws," structurally different from the producer's payoff — Sumner's adversarial reviewers
catching test-disabling gaming). A Critic with the same incentive as the Builder is decoration; a
Verifier that only runs deterministic checks can't catch "technically passes, still wrong"
failures. Neither substitutes for the other.

**Fix:** the diagram keeps them as two separate roles — CRITIC (adversarial, opposed-incentive,
challenges assumptions and reviews for gamed acceptance criteria) and VERIFIER (deterministic —
tests, lint, source re-check, dependency verification) — both feeding the same artifact gate.

### Gap 3 — "MEMORY UPDATE" is an undifferentiated arrow

This is the gap with the sharpest evidence behind it. Yuji's own `~/.codex/AGENTS.md` — read
directly during this research — is **65 lines, entirely a claude-mem plugin's auto-injected
session-log dump**, with zero trace of whatever operating instructions it used to hold. That is a
total, silent, unrecoverable overwrite, caused by exactly this gap: an undifferentiated
"memory update" write path with no classification step and no write-protection on the config file
it happened to land on.

**Fix:** the loop-back arrow is no longer "MEMORY UPDATE," it's an explicit **ARCHIVIST** role
whose only job is classification-before-write — deciding whether a given output is a durable
personal fact (→ Memory), a rule that should bind every session (→ hook, promoted out of prose
entirely), a reusable procedure (→ Skill), a domain fact (→ Project Knowledge), or task residue
that should simply close out (→ Task Ledger, archived). Section 2 makes this classification
explicit per store. Critically, this role never has write access to `AGENTS.md`/`CLAUDE.md`
directly — see Gap 4.

### Gap 4 — no governance layer at all

The draft has no equivalent of a binding constraint layer; it implicitly trusts the single human
gate to catch everything. Two facts make this insufficient on its own: (a) Anthropic's own
documentation states CLAUDE.md/AGENTS.md content is "context, not enforced configuration" — only
hooks bind (Mechanism 6a); a human glancing at a plan cannot verify what an advisory file failed to
enforce. (b) Ord's exponential-decay model means reliability doesn't degrade gracefully over a long
unattended run — it falls off a cliff (a 4-hour unattended task succeeds ~6% of the time even at
frontier capability). A single end-of-run human check is structurally too late for anything that
runs longer than the model's actual reliable horizon. Steinberger's $1.3M/30-day spend and
AgentManager's unsupervised production deploy are the reference incidents.

**Fix:** an explicit **GOVERNANCE** layer running underneath the orchestrator at all times, not
folded into the human gate: config-file write-protection (the direct fix for Gap 3/the AGENTS.md
incident), spend/action ceilings, spawn-depth limits, and a command blocklist (real trades, force
pushes, deploys). This is infrastructure, not a markdown reminder — it has to be a hook to count.

### Gap 5 — the Principal Agent and Orchestrator are drawn as equally permanent

The draft implies one fixed "Principal Agent" box and one fixed "Orchestrator" box. The evidence
(MAST, Anthropic's own ~15x multi-agent token-cost admission, and the standing-identity criterion —
"worth it only when incentive is genuinely opposed, or it persists as a named specialist, or it
needs materially different tool scope") says persistent identity is expensive and most roles below
the orchestrator do **not** clear that bar. `ai-core/agents/` already has 27 standing personas
after months of organic growth — a live instance of exactly the persona-sprawl Loop F predicts,
since nothing in an agent system naturally disciplines the "hiring" of a new named agent the way
headcount cost disciplines a human org.

**Fix:** only the Principal (Tron-equivalent) is persistent — it's the fixed interface Yuji always
talks to and the owner of routing/task-ledger state, which does need continuity. The Orchestrator
is instantiated **per task** and decides fresh, each time, whether the work is single-agent or
parallel-fan-out. Researcher/Builder/Critic/Verifier/Archivist are **roles**, not fixed personas —
spun up with a scoped prompt and tool permissions for the task at hand, then discarded. Section 3
applies this same test to every existing `ai-core/agents/` file individually.

### Gap 6 — "Domain Context" is drawn as a single box

A single "Domain Context" box implies one context object gets loaded per task, which is exactly
the shape that causes contamination across Yuji's stated domains (software, research,
university/study, fitness, admin, future businesses). Chroma's finding that accuracy drops 30-50%
from context volume alone — and that *structured* irrelevant context degrades attention *more*
than shuffled noise — means bundling all domains into one context object doesn't just waste
tokens, it actively hurts task performance on the domain that matters.

**Fix:** a **Domain Context Router** replaces the single box — it holds one context *pack* per
domain and loads only the pack the current task belongs to. This is Section 5's mechanism for
selective sharing, made structural rather than a promise.

### Gap 7 — Task System is present but not load-bearing

The draft lists "TASK SYSTEM" next to domain context but the rest of the diagram doesn't visibly
depend on it — the artifact flows straight to a human decision with no visible task record. Given
Prediction 1 (task, not chat, is becoming the atomic unit — Sumner's Bun port left literally zero
trace in chat, all 6,502 commits) and Every/Cora's Issues-as-memory pattern, the Task Ledger has to
be the thing every role reads its "what am I doing and why" from, and the thing the Archivist
writes status back to — not a parallel, loosely-connected box.

**Fix:** Task Ledger is drawn as the shared substrate both the Orchestrator and every role read
from and write status to, git-tracked, not implied.

### Gap 8 — no explicit concurrency isolation

Not present at all in the draft, and Yuji already runs multiple Ralph-enabled projects
(ALLOK8R, The-Life-Experiment) plus this multi-stream research project concurrently. Sumner's
agents destroyed each other's work via concurrent git operations within two minutes before
worktree-per-task was adopted; the arXiv concurrency study puts merge-conflict rates at
19.8-41.7% for simultaneous agent writes.

**Fix:** Builder role is explicitly worktree-isolated per task in the diagram annotation. This is
flagged, per the evidence, as workload-dependent (Trigger.dev abandoned worktrees for GitButler
after disk bloat) — the mechanism (separate write surfaces) is confirmed even though the specific
implementation isn't settled.

---

## 2. The corrected architecture

```
                                        YUJI
                  goals · taste · risk tolerance · irreversible-action authority
                    domain-conflict arbiter · classifies durable lessons
                                          |
        <<< GATE 1: PLAN APPROVAL >>>  --+--  <<< GATE 2: PRE-IRREVERSIBLE-ACTION >>>
        (before any execution spawns)    |    (before merge / publish / trade / deploy /
                                          |     spend / send — the click itself, never delegated)
                                          v
                          PRINCIPAL AGENT  (persistent — "Tron")
             intake -> clarify -> decompose -> propose plan -> route -> track status
                                          |
                    reads/writes                        reads/writes
                          v                                     v
             DOMAIN CONTEXT ROUTER                     TASK LEDGER (git-tracked)
        one context PACK per domain, loaded          objective / owner / status /
        selectively — software, research,            dependencies / acceptance
        study, fitness, admin, business,              criteria / next action /
        long-form-thinking (NOT one blob)             verification plan / run history
                          |                                     |
                          +-----------------+-------------------+
                                            v
                    ============ GATE 1: Yuji approves the PLAN ============
                                            v
                         ORCHESTRATOR  (ephemeral, instantiated per task)
              decides single-agent vs parallel fan-out for THIS task only;
                    assigns scope, tool permissions, worktree
                                            v
     +------------------------------- GOVERNANCE (hooks, always-on, binding) -------------------------------+
     |  write-protection on AGENTS.md/CLAUDE.md/config  ·  spend & action ceilings  ·  spawn-depth limit    |
     |  command blocklist (real trades, force-push, deploy)  ·  this is infrastructure, NOT advisory prose  |
     +-------------------------------------------------------------------------------------------------------+
                                            v
       +---------------+---------------+---------------+---------------+---------------+
       v               v               v               v               v
   RESEARCHER       BUILDER          CRITIC          VERIFIER        ARCHIVIST
   read-only,      scoped write,   adversarial,    deterministic    classifies output
   parallel-safe   worktree-       OPPOSED         checks: tests,   BEFORE any write:
   fan-out OK      isolated per    incentive to    lint, source     durable fact->Memory
   for breadth     task (Sumner/   Builder — NOT   re-check, dep    rule->hook proposal
   (research only, arXiv           the same agent  audit — machine  procedure->Skill
   never for       concurrency     grading its     verdict, not     domain fact->Project
   competing       evidence)       own work        self-report      Knowledge; else->
   writes)                                                          Task Ledger + discard
       |               |               |               |               |
       +---------------+---------------+---------------+---------------+
                                            v
                       ARTIFACT + VERIFICATION REPORT
              (diff / doc / prim file / test run / source list — an
                     inspectable artifact, not an unfalsifiable claim)
                                            v
                ============ GATE 2: Yuji approves IRREVERSIBLE ACTION ============
                                            v
             MEMORY  |  SKILL  |  PROJECT KNOWLEDGE  |  binding HOOK  |  TASK LEDGER
                       (routed by the Archivist's classification, Section 3)
                                            |
                                            +---> feeds back into DOMAIN CONTEXT ROUTER
                                                  and TASK LEDGER (loop closes — this is
                                                  a control system, not a pipeline)
```

Everything below GATE 1 and above GATE 2 can run unattended; everything crossing GATE 2 cannot.
That is the one-sentence operating rule this diagram is designed to make impossible to violate by
accident.

---

## 3. Information placement theory

| Store | WHAT | WHERE | HOW LONG | WHICH AGENTS | WHEN UPDATED | WHY |
|---|---|---|---|---|---|---|
| **Codex global `~/.codex/AGENTS.md`** | Only durable, cross-project *working-style* facts: SPPM/falsifiability reasoning lens, default verification expectation, "don't assume access to prior-session memory," instruction to route to project docs instead of loading everything globally. **Nothing project-specific, nothing biographical beyond what shapes tone/rigor.** | `~/.codex/AGENTS.md`, kept under **git** (a personal dotfiles repo) even though it's outside any project repo | Long-lived, changes rarely (reviewed, not auto-written) | Every Codex session, every project — by design this is the one thing that's *always* loaded | Only by Yuji, manually, or via an explicit Archivist proposal that Yuji reviews and merges like a PR | Global scope means every write here is high-blast-radius; the corruption already observed (a claude-mem session-log dump silently replacing the entire file) is the proof this file needs write-protection, not convention. **Fix baked into the design, not just noted:** a PreToolUse-style hook denies any non-interactive write to this path from a memory-writing tool; any plugin/process that wants to *propose* a change writes to a staging file instead, and Yuji merges it manually, the same way a PR merges — so an overwrite becomes a diff to review, not a silent loss. |
| **Project-level `AGENTS.md` / `CLAUDE.md`** | Project purpose, non-goals, architecture summary, build/test/lint commands, code conventions, verification standard, pointers to deeper docs, project-specific always-apply gotchas | One per project root (e.g. `ALLOK8R/CLAUDE.md`, `ai-core/millionaire/EXECUTION-WIRING.md` plays this role for that subsystem) | Medium-long; updated when architecture or conventions actually change, reviewed at project milestones | All agents working in that project | By Yuji or by an Archivist proposal reviewed by Yuji — same write-protection principle as global, scoped to the project repo (where git already gives you the diff-and-revert safety net for free) | Advisory context only (per Anthropic's own framing) — genuinely load-bearing constraints belong in hooks/tests, this file should not be mistaken for enforcement |
| **Skills** | Reusable procedures — *how*, not *who* or *what happened*. Ten recommended below. | `ai-core/skills/` (workspace-shared) or `~/.claude/skills/` (personal, cross-workspace) | Long-lived, versioned; updated when a procedure is used enough times to be worth generalizing | Whichever role/agent matches the trigger condition — Skills are invoked, not owned by one persona | After a procedure has been repeated 2-3 times ad hoc, or via `/skill-create` from session history | Progressive disclosure (Mechanism 9) means a Skill only costs tokens when actually invoked — this is the correct place for anything that would otherwise become a 28th standing agent persona (see Section 4, Gap 5) |
| **Memory** (auto-memory / MEMORY.md-style) | Stable personal preferences, recurring interests, communication style, durable non-rule constraints — things true about Yuji, not about any one project | `~/.claude/projects/.../memory/MEMORY.md` or equivalent per-workspace memory store | Long, but softly — memory is recall, not law, and should be pruned when stale | Agents in the current workspace; **not inherited by subagents by default** (a real, cited gap — Gemini CLI and Claude Code made opposite default choices here, so don't assume propagation without checking) | Continuously, by the Archivist role, gated by Gate 2-style review for anything non-trivial | Memory is the wrong place for anything that needs to *bind* behavior (that's a hook) or anything project-specific (that's Project Knowledge) — its only job is "don't make me re-explain who I am" |
| **Project Knowledge** | Durable domain facts and decisions: architecture decisions, API contracts, product strategy, the millionaire prim files (Situation/Rule/Mechanism/Evidence/Certainty/Falsifiable), literature-synthesis notes for the Master of Ed research | `docs/architecture.md`, `docs/decisions/`, `ai-core/millionaire/knowledge/`, this research project's `systems.md`/`mechanisms.md`/`sources.md` | Long-lived, append-and-refine, never silently overwritten (git-tracked) | Agents working in that domain/project | During research/build work, as findings solidify — the millionaire prim's own required fields (`reaction_validated`, `Evidence.Certainty`, `Evidence.Falsifiable`) are the right *template* for this store everywhere, not just trading | This is where falsifiability discipline actually lives — it's what stops "the agent said so" from becoming institutional fact |
| **Task State** | Objective, owner, status, dependencies, blockers, acceptance criteria, verification plan, run history, next action | `tasks/` directory, `prd.json`/`prd.md` for Ralph-enabled projects, later GitHub Issues | Short-to-medium — lives until the task closes, then archives (doesn't vanish, moves to history) | Orchestrator + whichever roles are active on that task; Principal Agent reads across all task ledgers for status rollups | Every state transition (proposed → clarified → ready → active → blocked → review → accepted → archived) | This is the substrate Gate 1 and Gate 2 actually operate on — an agent should never be resuming from chat memory when a task file exists |
| **Session Context** | Only what the current agent needs *right now*: the exact current request, relevant excerpts, open questions, latest decisions, this run's verification commands | Ephemeral — the live context window itself | Expires at task completion / handoff / explicit archive | Only the currently-active agent(s) | Every turn, implicitly | Anything worth keeping past this session should already have been written to one of the six stores above before the session ends — that's literally what the `session-closeout` skill (below) checks |

### Recommended Skills

| Skill | Trigger | Output |
|---|---|---|
| `deep-research` | Any question needing multi-source investigation | Source-tiered findings + evidence matrix, not a single prose answer |
| `literature-synthesis` | Master of Ed coursework, academic reading | Structured synthesis with claim-to-source mapping, distinguishing summary from Yuji's own inference |
| `sppm-analysis` | Any System→Pattern→Prediction→Mechanism reasoning pass (explicitly cross-domain — see Section 5) | Causal-loop writeup with confidence tiers per claim (the same apparatus this research project itself used) |
| `code-implementation` | Bounded, scoped build tasks | Diff + tests, produced inside a worktree, never a bare prose description of "what I did" |
| `architecture-review` | System-boundary or tradeoff decisions | Explicit failure-mode list + tradeoffs, not just an approval |
| `adversarial-review` | Before any Gate 2 crossing | A genuinely opposed-incentive pass — actively hunts for gamed acceptance criteria, not a rubber stamp |
| `project-initialisation` | New project/domain stood up | AGENTS.md skeleton + task-ledger skeleton + docs skeleton, from Day 1 |
| `handoff-generation` | End of any multi-step task | Next-session state: what's done, what's open, what the next action is |
| `session-closeout` | End of any session | Forces classification: which of today's outputs go to Memory / Skill / Project Knowledge / hook-proposal / discard — this is the Archivist role's actual mechanism |
| `source-verification` | Any claim from external sources | Source-quality tiering, freshness check, direct-quote limits — the discipline this research project itself was built on |

---

## 4. Agent topology — reconciled with what already exists

### The test for standing identity

Per Mechanism 3b and the vendor's own admission (a reworded system prompt on the same tools isn't
worth the ~15x token overhead), a role earns a **persistent, named identity** only if at least one
of these holds:
1. Its incentive is genuinely opposed to the producer's (adversarial reviewer).
2. It persists as a named specialist across an engagement, with continuity value (a chief of
   staff who needs to remember routing/status).
3. It needs materially different tool/permission scope than everything else (a strategic layer
   with no code-write access at all, for instance).

Everything else should be a **Skill invoked by a dynamically-spawned role**, not a standing agent.

### Auditing `ai-core/agents/` (27 files) against that test

| Keep as standing persona | Why it clears the bar |
|---|---|
| **Director** | Distinct scope (cross-project priority, no code-write access) — genuinely different tool permissions from everything else |
| **Tron** | Continuity value — the fixed interface Yuji talks to; owns routing/task-ledger state across sessions |
| **Behaviour Manager** | Cross-cutting auditor with a genuinely different incentive (catch drift, not produce output) — closest existing thing to a real adversarial reviewer |
| **Security Reviewer** | Opposed incentive to Backend/Frontend Builder by design — textbook Mechanism 3b case |
| **Money Maker** | Standing cross-project audit authority (explicitly opposed to "did this feel productive," asks "did this move revenue") — a real adversarial incentive, not a rebrand |
| **Researcher, Epistem, Fitness Coach, UX Researcher** | Each gates a genuinely distinct domain-context pack (Section 5) — the legitimate reason for separate identity is the distinct corpus, not a distinct personality |

| Collapse into Skills invoked dynamically | Why it fails the bar |
|---|---|
| **code-reviewer, tdd-guide, typescript-reviewer, build-error-resolver, e2e-runner, database-reviewer, performance-optimizer, refactor-cleaner, doc-updater** | Same incentive as the Builder (produce correct, working code) — procedural checklists, not opposed reviewers. Each should be a Skill the Verifier or Builder role invokes for that task, not a 9-persona standing bench |
| **Frontend Builder, Backend Builder** | Not opposed incentives from each other or from "Builder" generically — the only thing that varies is tech stack, which is task metadata, not a personality. Spawn one **Builder** role per task, scoped to the relevant stack, worktree-isolated |
| **Content Strategist, Copywriter, Video Producer, Social Media Manager** | Share one incentive (produce good content) and largely overlapping tools. Collapse to **Content Strategist as a domain router** (owns the content domain-context pack) + Skills for copywriting/video/distribution, spawned per task |
| **Ideator, Planner, Architect** | These map directly onto the Principal Agent's own decompose/plan/design step and the Orchestrator's Researcher/Builder roles above — keep the *procedures*, retire the *standing personas* |
| **Dashboard Designer** | Narrow, low-frequency — a Skill invoked by a Builder when a dashboard task comes up, not a permanent identity |

This directly implements the causal-loop model's Loop F prediction: nothing in an agent system
naturally disciplines persona count the way headcount cost disciplines a human org chart, so this
audit has to be done deliberately and periodically (make it a recurring Behaviour Manager task,
not a one-time cleanup).

### `ai-core/millionaire` as the reference implementation, not a bespoke system

Reading `EXECUTION-WIRING.md` directly, the trading loop already *is* the topology above, scoped
to crypto: `regime_classifier.py` / `regime_allocator.py` (Researcher-equivalent, read-only signal
production) → `trust_scorer.py` computing Beta(2+W, 2+L) posteriors from a real trade ledger
(Verifier-equivalent — deterministic, environmental feedback per Mechanism 5, explicitly not
self-graded) → `allocator_gate.py` (Governance-equivalent — a **binding, fail-closed hook**, not
advisory markdown; this is Mechanism 6a done right) → freqtrade execution (Builder-equivalent).
This is the single best-realized instance of turning a soft rule into hard infrastructure anywhere
in Yuji's workspace, and the prim template's required fields
(`reaction_validated: assumed|observed-once|observed-repeatedly`,
`Evidence.Certainty: guess|hypothesis|evidence|proven`, `Evidence.Falsifiable`) are the correct
*template for Project Knowledge everywhere*, not just trading (Section 3, Section 5).

Two concrete recommendations for this specific system:
1. **Keep** the wiring as-is; it doesn't need to be rebuilt to match this document's diagram — it
   already matches it. Treat it as the demo case when explaining the architecture to anyone else.
2. **Audit** (this task's explicit ask): confirm that whatever gates real capital — as opposed to
   paper/dry-run — still has an explicit human approval step distinct from the automated
   `allocator_gate.py` open/closed signal. The gate script correctly answers "should a *signal*
   fire," but "should Yuji's real money move" is a different, higher-stakes question that Prediction
   5 says must stay a human decision even if the signal layer is fully automated. If real capital
   currently flows on the gate alone with no separate human checkpoint, that is exactly the Klarna
   failure pattern (an escalation boundary silently removed, not repositioned) and should be fixed
   before scaling size.

### Single-agent vs. parallel — decided per task, not per role

- **Single-agent by default.** Most of Yuji's work (implementing a scoped feature, writing a
  section of this research, fixing a bug) is tightly coupled and doesn't benefit from
  parallelism — Anthropic's own orchestrator-worker gain (90.2%) was measured specifically on
  *breadth-first research*, not general coding.
- **Parallel fan-out only for read-heavy, decomposable work**: research streams (this project's
  own Streams A-F), multi-file code review, codebase exploration, source verification across many
  claims. Read-heavy parallelism is safe specifically because reads don't race.
- **Never parallel-write to the same surface** without worktree isolation — this is the arXiv
  concurrency study's 19.8-41.7% conflict-rate warning, and Sumner's two-minute destructive-overlap
  incident before adopting worktree-per-task.

---

## 5. What Yuji should still be doing himself

Given his actual background — CS degree (can read architecture and code directly, doesn't need an
agent to translate it), Master of Education in Applied Behaviour Analysis (a formal training in
exactly the evidentiary/falsifiability discipline this whole system depends on), Deloitte controls
consulting (an audit/risk instinct that maps directly onto Gate 2), and fitness/sales work
(judgment about people and persuasion that isn't delegable) — here is what should stay human:

**Keep:**
- **Setting goals and cross-domain priority.** The Director persona should stay advisory
  (prepares the tradeoff analysis); the actual call on what matters *this week* across software,
  study, fitness, and business stays Yuji's — Loop F's finding (agents have no natural check on
  their own proliferation or priority-drift) means this can't be delegated to an agent auditing
  itself.
- **Gate 1 (plan approval)** on anything non-trivial. This is the cheapest point to catch a
  mistake and the single most consistently corroborated human-role finding across every case
  studied.
- **Gate 2 (pre-irreversible-action)** on every action that spends money, publishes publicly,
  merges to a shared branch, or moves real trading capital — never delegate the click itself,
  regardless of how good the automated signal is (see the millionaire audit above).
- **Classifying findings into durable stores**, at least until the Archivist's classification
  judgment has a track record — Mechanism 6b (agents autonomously learning from failure) is the
  single most speculative claim in the entire evidence base; don't build automatic-write trust
  around a mechanism the research itself flags as unproven.
- **Designing verification criteria himself** where his ABA training is actually the differentiator
  — behavioural/learning-outcome verification for anything in the Master of Ed domain, and
  acceptance-criteria design generally, since "was this actually measured correctly" is literally
  his specialization, not the agents'.
- **Resolving conflicts between domains** — e.g., a fitness-business idea competing with software
  project time; this is exactly the kind of judgment call the causal synthesis says has no
  structural counterpart in an agent system.
- **Periodically asking "is this overbuilt."** The Loop F persona-sprawl audit above should become
  a standing habit, not a one-time cleanup — nothing else will do it for him.

**Delegate:**
- Source gathering, first-pass decomposition, options generation.
- Implementation of bounded, scoped tasks (with worktree isolation).
- Deterministic verification (tests, lint, source-existence checks).
- Adversarial review, once genuinely opposed-incentive scoping is set up.
- Summarization, routine monitoring, documentation drafts, handoff generation.

---

## 6. Multi-domain support with selective sharing

Yuji's stated domains: software projects, research, university/study, long-form thinking,
information synthesis, career/work projects, admin, planning, fitness projects, future businesses.

**What prevents contamination:** the Domain Context Router (Gap 6 fix) means each domain gets its
own context pack — its own directory of docs/knowledge files, its own task-ledger namespace, its
own subset of Skills relevant to it — and the Orchestrator loads *only* the pack for the domain the
current task belongs to. Concretely: a fitness-coaching task never sees the millionaire trading
prims; a Master-of-Ed literature-review task never sees ALLOK8R's Supabase schema; an admin task
never sees either. This isn't a promise, it's structural — the router is the thing that has to be
told to cross domains, so silent bleed requires an explicit action, not an accident. This is
Chroma's context-rot finding and Agent Skills' progressive-disclosure pattern applied one level up,
at the domain boundary rather than just within a single task.

Only four things are *not* domain-scoped by design, and each is deliberately minimal:
1. The global `~/.codex/AGENTS.md` — working-style facts only (Section 3).
2. The `sppm-analysis` Skill — a reasoning *procedure*, not content, so sharing it doesn't leak
   any domain's facts.
3. The `session-closeout`/`handoff-generation` Skills — process, not content.
4. The top-level task-ledger *index* (status rollup only, not the tasks' content) — so Yuji and
   the Principal Agent can see what's happening across all domains without loading any one
   domain's context.

**Where cross-domain sharing IS desirable, concretely:** Yuji's SPPM habit and epistemic-cognition
interest are the one genuine bridge across three domains that would otherwise stay fully
separated — the millionaire knowledge base's prim template (`reaction_validated`,
`Evidence.Certainty: guess|hypothesis|evidence|proven`, `Evidence.Falsifiable`), his Master of Ed
research (which needs the identical discipline: distinguishing observed-and-repeated findings from
guesses in the ABA literature), and this very research project (`mechanisms.md`'s own
STRONGLY/PLAUSIBLY/SPECULATIVE tiering is the same apparatus again). Recommendation: formalize this
once, as the shared `sppm-analysis` Skill in Section 3, and let any domain's Researcher/Critic role
invoke it — it's the one place where deliberately breaking domain isolation pays off, precisely
because it's a reasoning procedure being shared, not domain content leaking sideways. Everything
else stays separated by default.
