# Suggested first Bot Lab task

Build PivotBreakout paper observation tooling locally:

1. `pivot_paper_observation_log.py`
   - validate a manual observation JSON
   - append to `ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl`
   - preserve `research_only=true`, `paper_or_live_trading_approved=false` unless explicitly approved

2. `pivot_paper_observation_report.py`
   - summarize observations by pair/timeframe/quality tier
   - emit markdown + CSV review

3. Risk guardian verifies:
   - no paper/live launch
   - no keys
   - no active configs touched
   - no network backfill
