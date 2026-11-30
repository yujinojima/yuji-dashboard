# Team mode (split checkpoints)

A checkpoint runs in team mode when its spec entry has `Split: yes`. It then has two or more owners, each with file globs that do not overlap, and an interface in `features/<slug>/contract.md`. Everything else in `loop.md` still applies; this file replaces step 2 (Build) and adds rules around it.

Use team mode only when the work splits cleanly: a new endpoint plus the screen that calls it, a worker plus its queue producer. Never at Leaf tier. A team costs several times the tokens of one builder, so a checkpoint that two owners would mostly wait on each other for stays single-builder.

## Rules
1. **Contract before code.** `contract.md` is written by the checkpoint-planner and approved at Gate 1. It holds exact endpoints, request and response shapes, status codes, events and shared types. Builders build against it; neither side reads the other's code to guess.
2. **File ownership.** Each builder edits only files matching its owner globs. Tests belong to the test-writer, `contract.md` belongs to you (the orchestrator). A builder that needs a file outside its globs says so in its report instead of editing it.
3. **Contract changes go through you.** A builder that finds the contract wrong or incomplete sends you the proposed change and the reason. You edit `contract.md`, tell every owner, and record it as a decision in the report. If the change contradicts an acceptance criterion, PARK.
4. **You do not code.** Not even a one-line fix during a team build. Route it to the owner.

## Tests (step 1, in addition)
The test-writer also writes contract tests: for each contract entry, one test on the provider side (the response matches the shape and status) and one on the consumer side (the caller handles the documented responses, including errors, against a stub built from the contract).

## Build (replaces step 2)
**If agent teams are on** (`CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1` and an interactive session; with `-p` or the Agent SDK, teammates silently run as ordinary sub-agents):
- The session already has its one team; you cannot create another. Add one teammate per owner by calling the Agent tool with a `name` of `<owner>-c<n>` (for example `backend-c2`), the build model, and no `isolation`. Prompt: "Read ~/.claude/skills/goal-orchestrator/agents/builder.md and follow it. Team mode." plus the slug, checkpoint, owner name, the other owners' names, owner globs, and the paths to `contract.md` and the failing tests. Teammates do not see your conversation, so the prompt must hold everything they need.
- Teammates may `SendMessage` each other about timing and contract questions, but contract changes still come to you (rule 3).
- When every owner reports done, send each a shutdown request and wait for it to exit. The next checkpoint gets new teammates so each starts with a fresh context.
- Teammates can stop after an error instead of recovering. If one goes quiet without reporting, message it once; if it still does not report, shut it down and re-run that owner as a sub-agent.

**Otherwise**, spawn one `builder` sub-agent per owner in parallel with the same prompt. They cannot talk to each other, so contract questions come back in their reports. Resolve them (rule 3) and re-run only the owners affected.

**Only team-mode builders get a `name`.** While teams are on, any Agent call with a `name` becomes a teammate, so spawn every other role (test-writer, reviewer, critic, fixer, final-pass, UI reviewers) without one.

**After a reset or compaction**, in-process teammates are gone and cannot be resumed. If `state.json` shows a split checkpoint mid-build, discard nothing: re-run the build step for that checkpoint with new teammates, who start from the files already on disk.

In both cases builders do not commit in team mode. Once all owners are done, you check ownership and commit:
- `git status --porcelain` (this checkpoint's uncommitted changes, including untracked files): every changed file must match exactly one owner's globs, or be a test file or `contract.md`.
- A file outside every glob, or one an owner did not list in its report, goes back to the owner it belongs to as a P1 finding. It counts as a round.
- Then commit once with the attribution lines the session requires, and continue at step 3 (Checks).

## Review and fix
- `reviewer`, `critic` and `final-pass` also get `contract.md`, and check both sides against it: shapes, status codes, error cases.
- The `fixer` gets one owner's globs per finding and stays inside them. A finding that needs changes on both sides becomes two fixer runs, one after the other, never in parallel.

## Verification note
`verification/checkpoint-<n>.md` also records: team or parallel-subagent fallback, the owners and their files, contract changes made during the build, and any ownership violations.
