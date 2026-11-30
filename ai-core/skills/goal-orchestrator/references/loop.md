# The run loop (Phase B and C)

Spawn sub-agents with the Agent tool: `subagent_type: general-purpose`, the model for the role, and a prompt that begins "Read ~/.claude/skills/goal-orchestrator/agents/<role>.md and follow it." followed by the inputs (slug, checkpoint number, paths). Do not give sub-agents a `name`: with agent teams on, a named Agent call becomes a teammate (only team-mode builders get one, see `references/team-mode.md`). Independent reads and reviews run in parallel, at most 3 at once. Two agents never edit the same files.

## Setup
- Branch `feature/<slug>` in its own worktree off the base branch. Never force push, no version bumps, no changelog edits. Commit messages end with the attribution lines the session requires.
- Write `features/<slug>/state.json`:
  `{"slug":"<slug>","status":"running","tier":"<tier>","base":"<base>","checkpoint":1,"round":0}`
  Update `checkpoint` and `round` after every step.
- Read `spec.md`, `test-plan.md`, `features/learnings.md` and the repo's CLAUDE.md or AGENTS.md. Pass only what each sub-agent needs.

## For each checkpoint, in order
1. **Tests first.** `test-writer` writes the tests from test-plan.md. They must fail for the right reason before any code exists. A regression test is required if existing behavior changes.
2. **Build.** `builder` makes the minimum change that passes the tests. For a checkpoint marked `Split: yes`, build in team mode instead (`references/team-mode.md`).
3. **Checks.** Run tests, typecheck and lint yourself. The output must be from after the last code change; re-run if code changed.
4. **Review round, in parallel and read-only.**
   - `reviewer`: a fresh-context correctness review of the diff against `<base>`, on a different model from the builder. Fail the round if it reports any `[P1]`. If it errors or returns nothing usable, retry once, then tag `[reviewer-unavailable]` in the checkpoint notes and use the critic alone.
   - UI checkpoints only: `ui-look-reviewer` and `ui-behavior-reviewer`. They see only `mock.html` and the design file, not the repo instructions.
5. **Adversarial review**, once step 4 is clean so it sees the post-review diff: `critic` assumes the code is wrong and tries to break it. A separate `fixer` applies fixes. The critic never fixes.
6. **Merge findings.** Each finding has `[P1|P2] (confidence N/10) path:line` and a quoted line. Act on 7+, caveat 5-6, drop below 5. Do not re-raise a finding already fixed or skipped (fingerprint path:line:category).
7. **Fix and repeat.** `fixer` fixes, then back to step 3. The checkpoint passes only when checks are green after the last change, no P1 remains and the critic approves.
8. Write `verification/checkpoint-<n>.md`: tests run, rounds, findings and resolutions, screenshots (375x812 and 1280x720 for UI).

Cap: 5 rounds per checkpoint, then PARK.

## After the last checkpoint
- **Final pass:** `final-pass` marks every acceptance criterion DONE / PARTIAL / NOT DONE / CHANGED with the code or test that proves it. Anything not DONE goes back to the builder and counts toward the cap.
- Open a PR (screenshots, criteria table, report summary). Do not merge.
- Write `verification/report.md`, then set `state.json` status to `done`.

## PARK
Park when a checkpoint hits the cap, needs live data or money, or contradicts the spec. Stop, write `verification/PARKED.md` (what failed, what you tried, the open question), leave the branch as is, open no PR, write `report.md` with `STATUS: PARKED`, set `state.json` status to `parked`.

## report.md
First line `STATUS: PASSED` or `STATUS: PARKED`. Then: checkpoints passed and rounds each took, decisions you made without the user and why, where reviewers disagreed, anything unverified, evidence links, the PR link. Short enough to judge in two minutes.
