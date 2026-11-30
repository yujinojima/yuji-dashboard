# The five steps

Musk's algorithm, applied to planning a product's features. Run them in this order every time. The most common mistake is doing a later step on something an earlier step should have removed: optimising a feature that should not exist, or automating a process that should have been deleted.

## 1. Question every requirement

Every use case, feature, PRD item and process step must name:

- **Owner:** the person it came from. A real person ("Yuji", "coach Sam", "a first-week client"), never a department or "users". If nobody can be named, it is a candidate for deletion.
- **Reason:** what that person cannot do today, and what changes for them when it ships.
- **Evidence:** a conversation, a complaint, usage data, a lost sale, or "assumption". Assumptions are allowed but labelled.

Question requirements regardless of who gave them, including the user and earlier plans. Requirements from smart people are the most dangerous, because they get questioned least.

Output: a table in `product/use-cases.md` with owner, reason and evidence for every item, and a list of items that failed (no owner, no reason) to feed step 2.

## 2. Delete

Spawn the `skeptic` sub-agent with the step 1 table, the vision draft and the inventory. It proposes cuts. You and the user decide.

What can be deleted:
- Use cases and features that do not serve the next milestone's journey.
- PRD items, old plans and duplicate planning docs. One roadmap replaces them; old PRDs are marked superseded in `deleted.md`, not edited.
- Variants: the second role, the extra filter, the settings page, the export, the edge case nobody hits yet.
- Process steps: gates, reviews, tiers, docs or checks that do not catch anything for this kind of work (for example, a UI-look review on an internal admin screen).

Not code. Deleting code is a feature brief, decided at Gate 0.

Every deletion goes in `product/deleted.md` with the reason and an **add-back trigger**: the observable event that would bring it back ("a coach asks for CSV export twice", "more than 20 clients per coach").

**The 10% rule.** If you are not adding back at least 10% of what you deleted, you did not delete enough. Track the add-back rate in `deleted.md` (items added back / items deleted). In replan: below 10%, delete harder next pass; well above 30%, the cuts are hurting and deserve a look.

## 3. Optimise (simplify)

Only for what survived step 2.

- **Merge overlaps.** Two features that touch the same screens, routes or tables become one, or share a foundation.
- **Pull out foundations.** Anything two or more features in a milestone will touch (schema, roles and auth checks, navigation, shared types, test fixtures) becomes one small foundation brief that merges first. This is what stops parallel branches from colliding.
- **Smallest useful version.** Each feature covers one path through the journey for one owner. Everything else goes back to step 2.
- **Reuse.** Prefer what already exists in the code over new parts. Cite the existing code in the brief.

## 4. Accelerate

Only now, speed up the cycle from idea to merged and used.

- **Milestones are journeys.** Each milestone is one end-to-end user journey written as numbered steps a person can walk through. It is done when the journey works on `main`, not when its branches merge.
- **Dependency order.** Foundations first. A brief starts only when everything it depends on is merged. Never branch a feature off another unfinished feature branch.
- **Parallel lanes.** Features run in parallel only when their allowed files do not overlap. Write each brief's `May touch` and `Must not touch` globs so the overlap is visible.
- **Work-in-progress limit.** Default 3 runs at once, or fewer if the user cannot review that many PRs. The limit is the user's Gate 2 bandwidth, not compute.
- **Brief size cap.** A brief should fit in about 6 checkpoints. Bigger means split it; long runs drift, collide and are hard to review.
- **Merge often.** Every merged brief shortens every other branch's distance from `main`.
- **Measure.** Record each brief's cycle time (Gate 1 approval to merge) in the roadmap, and look at the slowest one first in replan.

## 5. Automate

Last, and only for steps that survived 1-4.

Set the **automation level** in `product/roadmap.md`, chosen by the user at Gate 0:

| Level | The conductor may, without asking |
|---|---|
| 0 Manual | Read and report only |
| 1 Assist (default) | Write briefs, update the roadmap, prepare merges and rebases for the user to run |
| 2 Merge | Merge PRs the user has approved at Gate 2, update other branches with main, remove worktrees |
| 3 Run | Also run `status` on a loop (`/loop 30m /conductor status`) and tell the user only when something needs them |

Never automated at any level: Gate 0, Gate 1, Gate 2, deleting code, production.

Also list **product automation candidates**: manual steps in the use cases that the product itself could do (reminders, data entry, reports). They do not go straight into the roadmap; they enter the next replan at step 1 like any other requirement.
