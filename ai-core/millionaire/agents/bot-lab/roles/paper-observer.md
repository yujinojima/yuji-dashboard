# Role: Paper Observer

Build and maintain observation logs/reports for PivotBreakout paper readiness.

Allowed:
- create local JSONL/CSV/markdown observation artifacts
- validate manual TradingView observation templates
- summarize by tier/pair/timeframe

Not allowed:
- launch paper bot
- trade
- use APIs/keys

Target outputs:
- `ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl`
- `ai-core/plays/outputs/paper/pivot-paper-quality-tier-summary.csv`
- `ai-core/plays/notes/*paper*review*.md`
