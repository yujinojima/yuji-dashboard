# Templates

Keep every doc short enough to read in two minutes. Link, don't repeat.

## product/vision.md

```markdown
# <Product> vision

**For:** <who, as named people or concrete personas>
**Who need to:** <the job they are trying to get done>
**Today they:** <what they do now, and what hurts>
**With <product> they:** <what changes>
**We are not:** <what the product deliberately won't be>

## Current milestone
<one-line journey name> — see roadmap.md
```

## product/use-cases.md

```markdown
# Use cases

| # | Owner (named) | Needs to | Reason / what changes | Evidence | Milestone | Status |
|---|---|---|---|---|---|---|
| U1 | <person> | <verb + outcome> | ... | conversation / data / assumption | M1 | planned / live / deleted |
```

## product/roadmap.md

```markdown
# Roadmap

**Automation level:** 1 Assist
**Work-in-progress limit:** 3

## M1: <journey name>
Done when someone can walk through, on main:
1. <step: who does what, and what they see>
2. ...

Use cases served: U1, U3, U4

### Dependency graph
foundation-<x> ──> feature-a
               └─> feature-b ──> feature-c

### Briefs
| Slug | Serves | Depends on | Lane (may touch) | Status | Gate 1 | Merged | Cycle time |
|---|---|---|---|---|---|---|---|
| foundation-roles | U1-U4 | — | server/utils/**, types/** | merged | 10-20 | 10-22 | 2d |

### Runs in flight
| Slug | Worktree | Branch | state.json | Checkpoint | Note |
|---|---|---|---|---|---|

## M2: <journey name> (one line until M1 is near done)
## Later (one line each)

## Plan changes
| Date | Change | Why |
|---|---|---|
```

## product/deleted.md

```markdown
# Deleted

Add-back rate: <added back> / <deleted> = <n>%  (target: at least 10%)

| Date | Item | Kind (use case / feature / PRD item / process step) | Why deleted | Add back if | Added back? |
|---|---|---|---|---|---|

## Superseded plans
| File | Superseded by | Date |
|---|---|---|
```

## product/briefs/<slug>.md

This is the ticket a goal-orchestrator run starts from. Write it so its interview has little left to ask.

```markdown
# <Feature name>

- **Milestone:** M1, journey steps <n-m>
- **Serves:** U1, U3
- **Suggested tier:** Leaf | Standard | Trunk (reason)
- **Depends on (must be merged first):** <slugs or "none">
- **Runs alongside:** <slugs in parallel, so it knows what not to touch>

## Why
<owner> needs to <outcome>. Today <what happens>. After this, <what changes>.

## Done when (pass/fail, observable)
1. <input → expected result>
2. ...

## Smallest version
<the one path, one owner this covers>

## Out of scope
- ...

## Deleted (do not re-add)
- <item> — see deleted.md

## Allowed files
- May touch: <globs>
- Must not touch: <globs owned by other lanes or the foundation>
- Reuse: <existing code to build on, path:line>

## Open questions for the orchestrator's interview
- ...
```

## product/conductor.json

```json
{"mode":"plan","phase":"interview|gate0|executing|replan","milestone":"M1","worktree":"<path>","updatedAt":"YYYY-MM-DD"}
```
