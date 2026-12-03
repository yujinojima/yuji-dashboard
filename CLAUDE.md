# Yuji Project — AI Operations Workspace

This is a multi-project workspace managed by Claude. All Claude sessions launched from this root have access to shared agents, skills, memory, and orchestration infrastructure.

## Workspace Structure

```
YujiProject/
├── ai-core/                    # Shared AI infrastructure (agents, skills, configs, docs)
│   └── millionaire/            # Autonomous crypto/trading research agent loop (own registry entry)
├── ALLOK8R/                    # SaaS web app (Next.js + Supabase) — Ralph-enabled
├── The-Life-Experiment/        # Fitness coach app (Nuxt 4 + Vue 3) — Ralph-enabled
├── parallax-studios/           # Dependency-graph productivity + AI training app — Ralph-enabled
├── yujinojimasite/              # Personal-brand lead-gen site — Ralph-enabled
├── social-media-manager/       # Social media automation toolkit (Node.js)
├── yujidashboard/               # Personal ops dashboard (launched via root start.sh)
├── polymarket-bot/              # Polymarket prediction-market trading bot (Python)
├── freqtrade/                   # Freqtrade crypto trading bot (Docker)
├── project-crypto-automation/   # Freqtrade/TradingView optimization automation
├── project-yula/                 # Crypto regime-detection/backtesting research monorepo
├── monash-research/              # Monash EDF5614 research/writing project
├── obsidian_trade_journals/       # Trade journaling Obsidian vault
├── YujiElectron/                  # Desktop app (Electron) — dormant
├── ynojima-mk5/                    # Earlier personal site iteration — dormant
├── personal/                       # Personal files not tied to any project
└── _archive/                       # Dated dead-weight archive (see _archive/README.md)
```

The project list above is descriptive, not authoritative — **`ai-core/configs/projects.json`
is the single source of truth** for paths, stack, category, and Ralph status. Update it
whenever a project is added, removed, or moved.

## Before Making Changes

1. **Read `ai-core/configs/projects.json`** to understand project paths and types.
2. **Read the target project's `CLAUDE.md`** for project-specific instructions.
3. **Check `prd.json` and `progress.txt`** for Ralph-enabled projects to understand current state.
4. **Never modify project-specific files without reading local context first.**

## Workspace Agents (ai-core/agents/)

### Executive
- **Director** (Opus) — Strategic director. Sets priorities, makes cross-project trade-offs, defines "done." Top of hierarchy.
- **Tron** (Sonnet) — Chief of staff / orchestrator. Translates decisions into tasks, coordinates agents, tracks status.
- **Ideator** (Opus) — Idea generation. Turns todo lists and raw thoughts into structured possibilities for Director to prioritize.

### Behaviour & Quality (cross-cutting)
- **Behaviour Manager** (Opus) — Monitors user and agent behaviours. Continuous learning, performance scoring, functional audit. Observes all teams.

### Knowledge & Research
- **Epistem** — Teaching agent. Explains why things matter in layers: meaning, relevance, system context, tradeoffs.
- **Researcher** — General research. Market analysis, competitive intel, technology scouting, deep investigation.

### Revenue & Strategy
- **Money Maker** (Opus) — Revenue strategist. Monetisation, pricing, business models, go-to-market, financial modelling. Audits revenue alignment across all agents.

### Domain Specialists
- **Fitness Coach** — Evidence-based training advisor. Programming, periodization, coaching interaction design.
- **UX Researcher** — Usability analysis, journey mapping, heuristic evaluation, accessibility.

### Content Team (led by Content Strategist)
- **Content Strategist** — Team lead. Content strategy, calendar, platform planning. Routes work to the team.
- **Copywriter** — Articles, scripts, landing pages, newsletters, brand voice. All written content.
- **Video Producer** — Video editing, animation (Manim/Remotion), AI media generation, multi-format output.
- **Social Media Manager** — Platform-native posting, cross-posting, distribution, audience growth, analytics.

### Building Team
- **Frontend Builder** — Writes frontend code following project conventions. Components, pages, styles.
- **Backend Builder** — Writes server-side code. APIs, schemas, business logic, auth.

## ECC Agent Library

There is no local `everything-claude-code/` checkout in this workspace — its 36 agents
and 150 skills are installed as global Claude Code plugin resources and available
directly via the Agent tool / Skill tool by name. Key agents:
- **planner** — Implementation planning
- **architect** — System design
- **tdd-guide** — Test-driven development
- **code-reviewer** — Code quality review
- **security-reviewer** — Security analysis
- **build-error-resolver** — Fix build errors
- **e2e-runner** — End-to-end testing

Full registry: `ai-core/docs/agent-registry.md`

## Skills

- Workspace skills: `ai-core/skills/` (ralph, prd, and others)
- ECC skills library: installed globally (150 skills), invoke by name via the Skill tool

## Shared AI Harness (Linux ↔ MacBook)

`ai-core/harness/manifest.txt` decides which agents and skills each machine gets. Linux `ai-core` is the source of truth; the MacBook gets a light mirror (Tron light profile, conductor, goal-orchestrator, day-manager, six worker agents) at `~/.yuji-ai`.

- Edit agents, skills and Tron here, never on the Mac. Tron = `ai-core/tron/core.md` + `profiles/<machine>.md`, built by `ai-core/harness/build-tron.sh`.
- After editing: `bash ai-core/harness/check.sh && bash ai-core/harness/install.sh linux && bash ai-core/harness/sync-mac.sh`.
- `sync-mac.sh` refuses to overwrite Mac-side edits (`--diff` to inspect, `--force` to discard).
- Tests: `bash ai-core/harness/tests/run.sh`.

## One-Terminal Ops

A durable tmux session on this machine is the single place work happens. Tron sits in
window 0 (`tron`); project agents run as panes on window 1 (`floor`). Devices attach via
grouped sessions, so the phone can look at Tron while the desktop looks at the floor
without either resizing the other.

```bash
./tron-up          # ensure the session and attach the right view for this device
```

Commands live in `ai-core/bin/` and are symlinked into `~/.local/bin`:

- `tron-dispatch <project>[@<worktree>] "<brief>" [--skill S]` — brief an agent in its own
  floor pane. Enforces the Ralph guard.
- `tron-status [project]` — cross-project status, read from state files only.
- `tron-mirror-decisions` / `tron-decide` — mirror claude-mem decisions into the Obsidian
  vault under `obsidian_trade_journals/Decisions/`.

Tests: `bash ai-core/bin/tests/run.sh`.
Design: `ai-core/docs/specs/2026-12-04-one-terminal-ops-design.md`.
Runbook (incl. phone setup): `ai-core/docs/one-terminal-access.md`.

## Ralph Pattern

ALLOK8R and The-Life-Experiment use the Ralph autonomous agent loop:
1. Read `prd.json` for requirements
2. Implement highest-priority story
3. Commit and update progress
4. Loop

Ralph framework source: no standalone checkout exists in this workspace; the pattern
is documented as a skill at `ai-core/skills/ralph.md`.

## Context Modes

Available at `ai-core/prompts/contexts/`:
- **dev.md** — Active development
- **research.md** — Deep analysis
- **review.md** — Quality checking

## Revenue Mandate

All agents operate with a profit-maximising mindset. See `ai-core/rules/revenue-mindset.md` for the full framework.

- **80/20 rule**: 80% of agent effort on REVENUE-DIRECT and REVENUE-INDIRECT work, 20% max on REVENUE-NEUTRAL
- Every task gets tagged: `REVENUE-DIRECT`, `REVENUE-INDIRECT`, or `REVENUE-NEUTRAL`
- Every task gets a time-to-revenue estimate: `<30d`, `30-90d`, `90d+`
- Work with no revenue connection requires Director approval
- The **Money Maker** agent has standing authority to audit revenue alignment across all agents
- Revenue ICE scoring (`Impact x Confidence x Ease`) guides prioritisation

## Key Rules

- Prefer additive changes over destructive ones
- Always read project CLAUDE.md before modifying a project
- Use parallel agent execution for independent tasks
- Log significant cross-project decisions to `ai-core/logs/`
- Project-specific logic stays in project directories
- Shared/reusable resources go in ai-core
- All agents must apply the revenue filter before starting significant work

## Documentation

- `ai-core/docs/workspace-overview.md` — Full workspace guide
- `ai-core/docs/how-to-run-claude-from-root.md` — Usage instructions
- `ai-core/docs/agent-registry.md` — All available agents
- `ai-core/reports/` — Discovery, migration, and status reports
