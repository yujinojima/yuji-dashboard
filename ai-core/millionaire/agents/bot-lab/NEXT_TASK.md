# Suggested next Bot Lab task

Use the PivotBreakout paper observation workflow locally:

```bash
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh help
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh template
./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh report
```

Observer role:

1. Create or edit one manual/TradingView observation JSON.
2. Append it with:
   ```bash
   ./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh append path/to/observation.json
   ```
3. Regenerate/report status.
4. Ask Risk Guardian to verify:
   - no paper/live launch
   - no keys
   - no active configs touched
   - no network backfill
   - quality tiers remain observation labels only

Reference note:

```text
ai-core/plays/notes/2026-05-22-pivot-paper-observation-workflow.md
```
