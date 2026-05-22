# PivotBreakout paper observation workflow — 2026-05-22

Status: local research-only workflow. No paper/live bot launched.

## Purpose

Make the observation tooling easy to use from the local Linux project and from Bot Lab observer panes.

Best-case upside:

```text
manual TradingView/current-chart observation
→ validated JSON entry
→ append local JSONL/CSV
→ regenerate A+/A/B/C/D summary
→ review whether tier quality persists forward before changing execution
```

## Commands

From repo root:

```bash
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh help
```

Create a blank manual observation template:

```bash
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh template
```

Append one observation JSON:

```bash
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh append path/to/observation.json
```

Regenerate review report:

```bash
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh report
```

Show current local status:

```bash
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh status
```

Seed sample rows for smoke testing only:

```bash
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh sample
```

## Outputs

```text
ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl
ai-core/plays/outputs/paper/pivot-paper-signals.csv
ai-core/plays/outputs/paper/pivot-paper-observation-review.md
ai-core/plays/outputs/paper/pivot-paper-quality-tier-summary.csv
ai-core/plays/outputs/paper/samples/
```

## Safety boundary

The workflow is intentionally local and inert:

- does not start Freqtrade
- does not start paper/live trading
- does not touch active configs
- does not use exchange/API keys
- does not fetch network data
- does not push remotely

Quality tiers remain observation labels only. They are not execution approval, sizing controls, or a replacement for locked `final_score` promotion/ranking.

## Bot Lab observer instruction

The `observer` pane should use this workflow for manual/chart observations and then ask the `risk` pane to review the generated report before any paper-launch recommendation.
