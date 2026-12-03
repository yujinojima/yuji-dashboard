# Agent Logging

> **This file replaces the 2026-04-07 logging/review protocol, which was deleted on 2026-04-24 after 17 days of zero compliance.** See `ai-core/reports/agent-efficiency-audit-2026-04-24.md` for rationale.

## One rule

**Logging is automatic from commits.** Agents do not write log entries. A git post-commit hook appends one JSON line per commit to `ai-core/logs/commits.jsonl`:

```json
{"ts":"...","project":"...","branch":"...","sha":"...","subject":"...","author":"...","files_changed":N,"agent_hint":"feat","pattern_refs":["frontend-builder/allok8r/modal-contract"]}
```

The only agent-side responsibility is **commit-message discipline**:

- Use conventional prefix: `feat:`, `fix:`, `refactor:`, `docs:`, `chore:`, `perf:`, `test:`, `ci:`.
- When an agent consulted a p-prim, cite it in the commit body: `p-prim:frontend-builder/allok8r/modal-contract`. The hook extracts these into `pattern_refs`.
- One-line subject, imperative mood, scope if relevant (`feat(events):`).

That's the full logging spec. No JSONL ceremony, no review chain, no per-action events.

## Review is done by reviewer agents, not by a protocol

Code review happens when the Router dispatches a reviewer agent (`typescript-reviewer`, `security-reviewer`, `database-reviewer`). Their output goes directly to the operator. No separate JSONL review channel.

Security review is **mandatory** for diffs touching: authentication, payments, PII, file uploads. The Router enforces this — not this rule.

## Installation (per project)

Once per project, from the project root:

```bash
cp "ai-core/hooks/post-commit-log.sh" .git/hooks/post-commit
chmod +x .git/hooks/post-commit
```

Or symlink (preferred — updates propagate automatically):

```bash
ln -sf "$(realpath ai-core/hooks/post-commit-log.sh)" .git/hooks/post-commit
```

## What was deleted (2026-04-24)

- `ai-core/logs/agent-events.jsonl` (had 1 seed line)
- `ai-core/logs/review-events.jsonl` (had 1 seed line, still `awaiting_review` after 17 days)
- `ai-core/logs/behaviour-audits.log` (0 bytes)
- `ai-core/logs/regressions.jsonl` (0 bytes)
- `ai-core/logs/score-adjustments.jsonl` (0 bytes)
- `ai-core/configs/logging-review-directive.json` — no longer referenced

Kept:
- `ai-core/logs/decisions.jsonl` — Director-only channel for cross-project calls (3 entries, low-volume, high-signal).
- `ai-core/logs/commits.jsonl` — the new single source of truth.

## Behaviour Manager's role

Reads `commits.jsonl` + each project's `progress.txt` weekly. Produces the operator report (see `ai-core/reports/user-behaviour-YYYY-MM-DD.md` for the template already in use). Tracks:

- handoffs-per-story
- agents-invoked-per-commit
- p-prim activation rate (how often `pattern_refs` is non-empty)
- loop closure ratio (projects touched vs projects committing)
- share of requests bucketed as `ideate` vs historical `general`

If a naive pattern recurs 3+ times in a rolling 7-day window, Behaviour Manager emits a defusion prompt pointing at the relevant p-prim file. See `ai-core/patterns/README.md` for the Third-Wave (defusion) mechanism.
