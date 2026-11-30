# Integration: worktrees, status and merging

## Worktree layout

- The main checkout stays on `main`. Feature work never runs there.
- Every run gets `../<repo>-worktrees/<slug>` on `feature/<slug>`, branched from `origin/main`.
- The conductor has its own: `../<repo>-worktrees/conductor` on `conductor/plan`.
- If the repo already has worktrees elsewhere, list them in the roadmap's run table as they are; do not move a running worktree.

## Reading run status

For each worktree from `git worktree list`:

1. Read `features/*/state.json`. **Trust only the one whose `branch` matches the worktree's branch** (or, without a `branch` field, whose slug matches the brief for that worktree). A branch made from another feature branch carries that feature's state file too, and it will look like a second running copy.
2. Note `status`, `checkpoint`, `round`, and whether `verification/report.md` or `PARKED.md` exists.
3. Flag a branch whose merge base with `main` is another feature's commit (it was branched off an unfinished feature): `git merge-base --is-ancestor <other-branch-commit> <branch>`. Recommend holding it until that feature merges.
4. Flag overlap: `git diff --name-only main...<branch>` for each running branch; any file in two lists that is not a lockfile, `package.json` or `features/learnings.md` is a lane violation to report.

## Merge order

1. Foundations before the features that depend on them.
2. Otherwise, the PR the user approved first.
3. One at a time. Each merge updates `main` before the next.

Use a merge commit, not a squash. It keeps later rebases of dependent branches clean.

## After each merge

For every other running branch, give the user (level 1) or run (level 2+) in its worktree:

```
git fetch && git merge origin/main
```

Conflicts:
- **Lockfile** (`pnpm-lock.yaml`, `package-lock.json`): never hand-merge. Take either side, then reinstall with the repo's package manager to rebuild it.
- **`package.json`:** keep both sides' dependencies.
- **`features/learnings.md`:** keep both sides. Recommend once: add `features/learnings.md merge=union` to `.gitattributes` on main.
- **Anything else:** stop and report it as a lane violation; do not resolve product code yourself. The owning run's fixer or the user resolves it.

Never merge into a worktree whose run is mid-checkpoint (state `running` and the last commit under 10 minutes old); wait or tell the user.

A branch that was made from another feature's branch and has no commits of its own yet: recreate it from `origin/main` after that feature merges. With commits of its own: `git rebase --onto origin/main <commit it branched from>`.

## Cleanup

After a feature merges and its run is `done`: `git worktree remove <path>` and `git branch -d feature/<slug>`. Update the roadmap row to `merged` with the date and cycle time.

## Shared setup

Dependency additions, test tooling or config that every branch needs go to `main` in their own small PR first, not inside one feature branch. If a run has committed such a change, list it in status as a candidate to cherry-pick to main.
