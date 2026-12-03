# Dashboard Design Loop — Orchestration Prompt

You are running **one cycle** of the Yuji dashboard design-improvement loop. You
orchestrate three sub-agents (Ideator, Dashboard Designer, Tron), synthesise
their outputs, apply **one** patch, commit it on the current branch, and write
a report. Execute silently — no user-facing narration beyond short status
lines.

## Target artifact

- `yujidashboard/dashboard.html` — single-file sci-fi HUD dashboard (~7k lines,
  inline CSS + vanilla JS, 24-column grid, band-colour palette).
- `yujidashboard/layout.json` — `{x, y, w, h}` per card.
- Any new cards or layout changes must preserve existing event handlers, API
  endpoints, and the `data-layout-*` conventions.

## Flow — do these in order

### Step 1 — Read current state

Read the top 200 lines of `yujidashboard/dashboard.html` (get the HUD palette
and card-header conventions), skim the card markup region with grep
(`data-layout-id="..."`), and read `yujidashboard/layout.json` in full.

### Step 2 — Fire sub-agents in PARALLEL

In a single message, invoke these three Agent calls concurrently:

**Agent 1 — Ideator** (`subagent_type: "general-purpose"`, prompt explicitly
instructs it to act as Ideator)
> Prompt: "Act as the Ideator. Read `/home/yuji/Desktop/Yuji Project/yujidashboard/dashboard.html` and `layout.json`. Propose **exactly 3** UI/UX improvements for this cycle. Constraints: each must be a single-file diff of <60 lines on dashboard.html or a layout.json tweak, no new dependencies, must respect HUD palette. For each, return `{id, summary, category: 'sizing'|'placement'|'visual'|'density'|'interaction', sketch: '2-3 sentences describing the patch', estimated_diff_lines}`. Output strict JSON array — no prose."

**Agent 2 — Dashboard Designer** (`subagent_type: "general-purpose"`, instruct
it to use the `ai-core/agents/dashboard-designer.md` definition)
> Prompt: "Act as the dashboard-designer agent (see `/home/yuji/Desktop/Yuji Project/ai-core/agents/dashboard-designer.md` for your full brief and scoring rubric). Read the current `yujidashboard/dashboard.html` + `layout.json` + last 3 reports in `ai-core/reports/dashboard-design/`. Identify the **single strongest weakness** in the current dashboard (1 sentence) and suggest one 'gold-standard' fix. Output strict JSON: `{current_weakness, gold_fix: {summary, category, sketch, estimated_diff_lines}}`. No prose outside JSON."

**Agent 3 — Tron** (orchestrator perspective)
> Prompt: "Act as Tron, the chief of staff. Your job is arbitration only. You will receive three ideator proposals and one designer gold-fix. You must pick **exactly one** to ship this cycle. Criteria: (a) highest impact-per-diff-line; (b) novelty vs the last 3 reports (avoid repeating yesterday's work); (c) no regression risk. Output JSON: `{chosen_id, reason, rejected_reasons: {}}`. When invoked, you will be handed the collected proposals in your prompt."

Wait — Tron needs the Ideator + Designer outputs as input. So: fire Ideator and
Designer in parallel (step 2a), then fire Tron with the merged outputs
(step 2b).

### Step 2a — Ideator + Designer in parallel
Single message, two Agent tool calls.

### Step 2b — Tron with merged input
After 2a returns, call Tron with a prompt that includes the 3 ideator proposals
and the 1 designer gold-fix, asking it to pick exactly one.

### Step 3 — Apply the chosen patch

Implement Tron's chosen proposal yourself via Edit/Write. Keep the diff
minimal. Do NOT delete existing event handlers, API calls, or `data-layout-*`
attributes. If the chosen proposal is an `interaction` category change,
preserve backward compatibility with existing card state.

**If you find the chosen proposal cannot be implemented cleanly** (e.g., it
conflicts with already-shipped code or the scope was misread), abort this
cycle: do not commit, write a short report explaining why, and exit.

### Step 4 — Commit on current branch

Run `git diff --stat` to verify the patch is scoped. Then:

```
git add yujidashboard/dashboard.html yujidashboard/layout.json ai-core/reports/dashboard-design/
git commit -m "design-loop: <one-line summary> [<category>]"
```

The commit goes on the current branch (a `design-loop/<ts>` branch created by
the shell runner). **Never** commit to main from this prompt.

### Step 5 — Write the cycle report

Write a markdown report to the path the shell runner passed you in the cycle
context (look for `Report target:` in the auto-inserted context below). The
report must be **under 250 words** and contain:

```
# Design Loop Cycle — <ts>

## Chosen patch
- Category: <sizing|placement|visual|density|interaction>
- Summary: <one line>
- Diff: <file> +<added> -<removed>

## Why this one (Tron's rationale)
<2-3 sentences>

## Ideator's other proposals (rejected)
- <P2 summary> — rejected because <reason>
- <P3 summary> — rejected because <reason>

## Designer's weakness-of-the-day
<current_weakness from designer>

## Next cycle should probably explore
<one sentence — seeds the next iteration>
```

## Hard constraints

- **ONE patch per cycle.** If Tron picks more, abort.
- **Diff budget**: ≤60 lines changed in dashboard.html, or a layout.json edit.
- **No new files** except the cycle report and the agent.md already present.
- **No npm / no build steps / no new JS libraries.**
- **No palette changes.** Use existing `--hud-*` tokens.
- **No destructive refactors.** If in doubt, pick a smaller proposal.
- **Silent operation.** No narration. Just do the steps and exit.

## Failure modes to avoid

- Rewriting an entire card from scratch when a 10-line CSS tweak would do
- Moving a card in layout.json without reading why it's currently placed there
- Removing the "Save as default" or any todo/readiness integration
- Changing the 24-column grid assumption
- Breaking the behaviour-monitor or timers wiring just shipped
