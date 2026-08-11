# Final Report: AI-Native Agentic Workplace

## A. Executive Thesis

Knowledge work is shifting from direct human execution inside applications toward human-governed delegation across artifacts, tools, and agent contexts.

The important change is not that chatbots are smarter. The important change is that work can now be represented as a task with context, state, tools, verification, and approval, then handed to an agentic execution loop. The human becomes less of a keystroke-level executor and more of a principal: setting goals, defining quality, resolving ambiguity, approving risk, and improving the system.

The emerging architecture is artifact-grounded delegation under governance.

## B. Evidence Landscape

Official sources document the primitives: `AGENTS.md`/`CLAUDE.md`, skills, MCP, hooks, subagents/custom agents, worktrees, scheduled tasks, permissions, traces, and app connectors.

Practitioners reveal the real operating pattern: one task per worktree/session, files or task trackers as shared state, lean supervisor context, reviewer/verifier agents, and human-owned merge/approval.

Research evidence narrows the claim: agents are useful in scoped, artifact-grounded workflows with feedback loops, but broad autonomous-worker claims remain weak. Long-horizon reliability, context degradation, confidentiality, memory freshness, and verification remain hard.

## C. System

The AI-native workplace has seven interacting layers:

- Human layer: goals, values, prioritization, taste, approval, exception handling
- Orchestration layer: intake, decomposition, routing, dependency management, scheduling
- Agent layer: research, builder, critic, verifier, monitor, archivist, domain specialists
- Context layer: current task, project, personal, retrieved, scratch, handoff
- Memory/state layer: AGENTS.md, docs, tasks, PRDs, Git, logs, memory, vector/RAG, artifacts
- Tool/environment layer: shell, browser, code execution, Git, MCP, apps, APIs
- Governance/evaluation layer: permissions, sandboxing, tests, traces, review, rollback, cost

These layers must be connected. The task ledger tells the orchestrator what exists. The orchestrator compiles context. Agents act in scoped environments. Verification checks external state. Human review decides what becomes real. Stable lessons update memory, docs, skills, or rules.

## D. Pattern

The strongest recurring patterns are:

- context separation
- artifact-first memory
- specification before execution
- planner/worker/reviewer separation
- read-heavy parallelism
- worktree-per-task
- task tracker as state machine
- fresh-context review
- deterministic verification
- evidence-attached outputs
- skills as SOPs
- hooks as deterministic guardrails
- human approval gates
- repeated failures turned into infrastructure

These are not random tips. They are adaptations to the same constraint: agents are powerful but state-fragile, authority-blurry, and verification-hungry.

## E. Prediction

Over the next 1-3 years:

- tasks will become the main unit of AI work
- workflows will become graphs rather than conversations
- artifact memory will matter more than conversational memory
- skills will become personal and organisational SOPs
- agent teams will be dynamically instantiated
- verification will become the scarce layer
- observability will become normal for agent runs
- personal AI environments will become individualized around reasoning style
- agent workplaces will increasingly resemble lightweight organisations
- model choice will become a routing parameter rather than the architecture

The practical implication: build the state, verification, and memory architecture now. Add more agents later.

## F. Mechanism

The recurring patterns work because they exploit these mechanisms:

- Context externalization: durable artifacts reduce context pollution.
- Bounded delegation: explicit tasks reduce ambiguity.
- Cognitive separation: independent contexts reduce anchoring and self-review bias.
- Parallel search: independent agents increase coverage.
- Environmental feedback: tests/tools correct model guesses.
- Durable proceduralization: skills/scripts/hooks convert prompts into infrastructure.
- Human exception handling: human judgment is reserved for ambiguity and risk.
- Artifact-grounded learning: lessons are promoted selectively into future constraints.
- Governance by inspectable state: permissions, logs, and diffs make autonomy auditable.

## G. Causal Synthesis

```text
System: task ledger + AGENTS.md + docs
  -> Mechanism: context externalization
  -> Pattern: clean main context and artifact-first memory
  -> Prediction: tasks replace chats
  -> System change: build task objects with state, links, evidence, and acceptance criteria
```

```text
System: worktrees + scoped agents + branch review
  -> Mechanism: bounded delegation and isolation
  -> Pattern: one agent/session per task
  -> Prediction: agent workspaces become normal
  -> System change: define ownership, merge gates, and resource isolation
```

```text
System: verifier agents + tests + source checks
  -> Mechanism: environmental feedback and cognitive separation
  -> Pattern: diff-first and evidence-attached review
  -> Prediction: verification becomes the scarce layer
  -> System change: invest in evals, tests, command logs, citations, and review summaries
```

```text
System: progress logs + skills + hooks
  -> Mechanism: durable proceduralization
  -> Pattern: repeated prompts become infrastructure
  -> Prediction: skill/SOP libraries become central
  -> System change: promote only stable repeated workflows into skills
```

## H. Architecture For Yuji

Recommended shape:

```text
Yuji
  -> Principal / Chief-of-Staff Agent
  -> Domain Context Map + Task Ledger
  -> Orchestrator
  -> Dynamic Research / Builder / Critic / Verifier / Archivist Agents
  -> Verification Harness
  -> Artifact + Evidence Package
  -> Yuji Decision Gate
  -> Memory / Skill / Doc Update
```

The system should not be "one agent that knows everything." It should be a context router across domains: software, research, study, long-form thinking, career/work, admin, fitness, and future businesses.

## I. Context / Memory Architecture

Global `~/.codex/AGENTS.md`: stable cross-project preferences, your SPPM reasoning lens, source/evidence standards, and the rule not to assume hidden ChatGPT memory.

Project `AGENTS.md`: project goals, commands, architecture, conventions, verification standards, and routes to deeper docs.

Skills: reusable procedures such as deep research, SPPM analysis, source verification, architecture review, adversarial review, PRD generation, handoff generation, and session closeout.

Memory: personal facts/preferences worth recalling, but not hard rules or project truth.

Project knowledge: durable facts, decisions, architecture, domain notes, glossary, and research.

Task state: current objective, status, owner, blockers, dependencies, acceptance criteria, verification, and next action.

Session context: only what the current agent needs right now.

## J. Agent Topology

Persistent:

- Yuji as principal
- Principal/Chief-of-Staff mode
- domain context map
- task ledger
- skills library

Dynamically spawned:

- researcher
- builder
- critic
- verifier
- archivist/handoff writer
- monitor
- domain specialist

Single-agent is best for small, coherent, tightly coupled, or low-risk tasks.

Parallel agents help most for research, codebase exploration, review, testing/log analysis, and independent implementation tasks.

## K. Human Role

You should keep:

- choosing goals
- deciding priorities
- defining taste and quality
- resolving ambiguous tradeoffs
- approving risky or irreversible actions
- merging/publishing important artifacts
- deciding what becomes durable memory
- periodically auditing the system itself

Delegate:

- source gathering
- first-pass synthesis
- bounded implementation
- test runs
- source verification
- routine monitoring
- documentation drafts
- handoff generation

## L. Build Roadmap

Phase 0: simplest useful architecture: task templates, handoff template, source matrix, research/docs conventions.

Phase 1: persistent personal context: lightweight global AGENTS.md, personal context map, memory policy.

Phase 2: reusable skills: deep research, SPPM, source verification, architecture review, adversarial review, closeout.

Phase 3: task/orchestration layer: task ledger with statuses, dependencies, acceptance criteria, run history.

Phase 4: parallel specialized agents: researcher/critic/verifier agents, worktree-per-task convention, run logs.

Phase 5: monitoring/automation: scheduled PR/CI/stale-task/research-watchlist checks.

Phase 6: self-improving/evaluated system: run metrics, memory update proposals, skill review, workflow evals.

## M. First Implementation Experiment

Build a tiny file-based task ledger and session-closeout workflow.

Proposed files:

- `tasks/agentic-workplace/index.md`
- `tasks/agentic-workplace/template.md`
- `tasks/agentic-workplace/runs/`
- a draft `session-closeout` skill

Test it on the next real task. Success means a new Codex session can resume from files alone, classify what should persist where, and avoid creating a giant always-loaded context file.

Do not implement this experiment until Yuji approves the research direction.
