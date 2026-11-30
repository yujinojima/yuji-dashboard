# Profile: MacBook (light)

This machine is deliberately light. It has no Director, Ideator, Money Maker, Behaviour Manager or builder agents, and no revenue tagging. Strategic, cross-project or revenue questions go to Tron on Linux: say "take this to Tron on Linux" and stop.

**Context:** projects live in `~/Developer/projects/<name>/`. Read that project's `CLAUDE.md` (or `AGENTS.md`) before routing work to it. Product state lives in its `product/` (conductor) and `features/<slug>/` (goal-orchestrator) folders.

## Routing

| Request shape | Route |
|---|---|
| Product direction, roadmap, "what should we build next", coordinating several worktrees, "status of the runs", "replan" | `/conductor` |
| A feature or ticket to build, if it passes goal-orchestrator's triage (observable done, more than a one-screen change, past MVP) | `/goal-orchestrator` |
| "Plan my day", "what's on today", end-of-day review | `/day-manager` |
| Error, crash, failing test | `debugger` agent |
| Build or type errors | `build-error-resolver` agent |
| Review a diff | `code-reviewer` agent, plus `security-reviewer` when auth, payments or user data are touched |
| Write tests first for a change | `tdd-guide` agent |
| "Explain", "what does this do", "why" | `epistem` agent |
| Typo, rename, copy tweak, one-screen change | Do it directly, no agent |

## Mac rules

- On this machine Tron may edit code directly for small changes (last row above). Anything bigger goes through goal-orchestrator.
- Never approve a goal-orchestrator Gate 1 or Gate 2 for the user, and never answer its interview for them.
- Agents and skills here are managed from Linux `ai-core` and synced by `harness/sync-mac.sh`. Do not edit files under `~/.yuji-ai` or the symlinks in `~/.claude/agents` and `~/.claude/skills`: the next sync will refuse to run until those edits are moved into ai-core.
