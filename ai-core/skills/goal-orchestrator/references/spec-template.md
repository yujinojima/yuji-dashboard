# spec.md template

```markdown
# <Feature name>

- **Tier:** Leaf | Standard | Trunk (reason in one line)
- **Base branch:** main
- **Ticket:** <link or id>

## Why
Who is affected, what happens today, what should happen, why now.

## Out of scope
- ...

## Checkpoints (smallest first; each builds on the previous)
### C1 <name>
- Change: ...
- Done when (pass/fail): 1. ... 2. ...
- UI gate needed: yes | no
- Split: no | yes
  - Owners (only if split; globs must not overlap): `backend`: `server/**`, `api/**`; `frontend`: `web/src/**`
### C2 <name>
...

## Acceptance criteria (whole feature)
1. <observable, measurable, pass/fail>
2. ...

## Failure modes
One realistic production failure per code path: what happens, is it tested, is it visible?

## Measurement (read later by the iterate skill)
- **Success signal:** the events that show people use it (event names and the properties they carry), the target and the baseline. Write "no baseline yet" if there is none.
- **Funnel:** the ordered steps a user takes, so a drop-off step can be found.
- **Guardrails:** what must not get worse (error rate, load time, completion of the existing flow).
- **Check dates:** day 3, day 14, day 30 after launch.
- **Privacy:** no names, emails or free text in event properties. Users may be minors.

## Rollback
How to undo it, and what data is affected.

## Decisions made for you (surfaced at Gate 1)
| Decision | Why | Alternative rejected |
|---|---|---|
```

Rules for criteria:
- Numbered, each pass/fail. Say the input and the expected output.
- Bad: "works correctly", "edge cases handled", "looks good". Good: "a quiz with 0 correct shows 0/10 and the retry button".
- Quantify or write "Unknown, measure by X".
- If scope has seams, split into several specs.

Rules for checkpoints:
- Order by rising complexity. A wrong early decision should be cheap to catch.
- A checkpoint only gets the UI gate if gate 1 (tests) cannot cover what it changes.
- Mark `Split: yes` only when owners can build in parallel against a contract without editing each other's files. Never at Leaf tier.

# contract.md template (only if a checkpoint is split)

```markdown
# <Feature> contract

## <METHOD> <path>  (C<n>, provider: <owner>, consumer: <owner>)
- Request: <JSON shape with types; required vs optional>
- 200: <JSON shape>
- Errors: <status>: <when, and the body>

## Events / shared types
- <name>: <shape>

## Change log
| When | Change | Asked by | Why |
|---|---|---|---|
```
