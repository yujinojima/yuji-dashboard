# Workspace Overview

**Root:** `/home/yuji/Desktop/YujiProject/`

This is a multi-project AI operations workspace. Claude sessions launched from the root can access shared agent instructions, skills, memory, logs, and orchestration files across all projects.

## Structure

```
YujiProject/
├── ai-core/                     # Shared AI infrastructure
│   ├── agents/                  # Workspace-level agents (Director, Tron, Epistem, ...)
│   ├── skills/                  # Consolidated reusable skills
│   ├── configs/                 # Project registry (projects.json) and shared config
│   ├── scripts/                 # Shared automation scripts
│   ├── prompts/                 # Prompt templates and context modes
│   ├── reports/                 # Discovery, migration, and status reports
│   ├── docs/                    # Workspace documentation
│   └── millionaire/             # Autonomous crypto/trading research agent loop
│                                 # (own registry entry — not passive shared infra)
├── _archive/                    # Dated dead-weight archive; see _archive/README.md
├── personal/                    # Personal files not tied to any project
└── <project directories>        # See ai-core/configs/projects.json for the full,
                                  # authoritative list of every project: path, type,
                                  # category, stack, and Ralph status.
```

There is no `projects/` reference-stub directory, no standalone `ralph/` checkout, and
no standalone `everything-claude-code/` checkout in this workspace — earlier versions
of this document described an aspirational structure that never matched disk. See
"What changed" below.

## Key Principles

1. **`ai-core/configs/projects.json` is the single source of truth for the project list.**
   Don't hand-maintain a project table in prose (this file used to, and it drifted
   badly) — read the registry instead, and update it whenever a project is added,
   removed, or moved.
2. **ai-core is shared infrastructure** — workspace-level agents, configs, and docs
   live here. `ai-core/millionaire/` is the one exception worth knowing about: it's a
   full autonomous trading-research agent subsystem with its own cron jobs and state,
   nested inside `ai-core` physically but registered as its own project.
3. **Project source stays in place** — actual code lives in its own top-level
   directory at the workspace root.
4. **The ECC agent/skill library (36 agents, 150 skills) is installed globally**, not
   checked out locally. Invoke by name via the Agent/Skill tools; see
   `ai-core/docs/agent-registry.md` for the registry.
5. **Ralph is the build pattern** for Ralph-enabled projects (see `projects.json` for
   which ones). Its pattern is documented at `ai-core/skills/ralph.md` — there is no
   separate `ralph/` framework checkout.
6. **Read before you write** — always check a project's `CLAUDE.md` and `prd.json`
   before making changes.
7. **Dead weight gets archived, not deleted** — see `_archive/README.md` for the
   convention when retiring something from active use.

## Projects

See `ai-core/configs/projects.json` for the authoritative, current list (path, type,
category, stack, Ralph status, and notes for every project). As of the 2026-08-07
filesystem cleanup it covers 15 projects across five categories: `web-app`,
`trading-bot`, `content-toolkit`, `research`, `agent-subsystem`, and `dormant`.

## What changed (2026-08-07 cleanup)

This document previously described a structure (`ralph/`, `everything-claude-code/`,
`projects/` at the root, a stale `Yuji Project` path with a space) that no longer
matched disk. That cleanup:
- Fixed every path in `projects.json` and added the projects that were missing from it.
- Archived a nested duplicate `YujiProject/YujiProject/`, a stray `superpowers` plugin
  clone, and stale pre-refactor dashboard files into `_archive/2026-08-07-cleanup/`.
- Moved loose personal files (`Profile.pdf`, `bills-card.png`) into `personal/`.
- Rewrote this document and the root `CLAUDE.md` to match reality instead of intent.

See `docs/superpowers/specs/2026-08-07-filesystem-cleanup-design.md` for the full design.
