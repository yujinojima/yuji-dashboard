#!/bin/bash
# Report library breadth/depth — appended to state/swarm_metrics.jsonl every hour.
set -u
BASE="/home/yuji/Desktop/Yuji Project"
STATE="$BASE/ai-core/state/swarm_metrics.jsonl"
mkdir -p "$(dirname "$STATE")"
TS=$(date -u +%s)
TOTAL_PRIMS=$(find "$BASE/ai-core/tradepractice/knowledge" -path "*/prims/*" -name "*.md" 2>/dev/null | wc -l)
FT_PRIMS=$(find "$BASE/ai-core/tradepractice/knowledge/freqtrade/prims" -name "*.md" 2>/dev/null | wc -l)
PM_PRIMS=$(find "$BASE/ai-core/tradepractice/knowledge/polymarket/prims" -name "*.md" 2>/dev/null | wc -l)
ML_PRIMS=$(find "$BASE/ai-core/millionaire/knowledge" -path "*/prims/*" -name "*.md" 2>/dev/null | wc -l)
REG_ENTRIES=$(python3 -c "import json; print(len(json.load(open('$BASE/ai-core/tradepractice/tools/prim_registry.json'))))" 2>/dev/null || echo 0)
OPPS=$(sqlite3 "$BASE/polymarket-bot/state/learners.sqlite" "SELECT COUNT(*) FROM opportunities WHERE found_ts > $(($TS - 3600))" 2>/dev/null || echo 0)
SCORED=$(sqlite3 "$BASE/polymarket-bot/state/learners.sqlite" "SELECT COUNT(*) FROM scored_signals" 2>/dev/null || echo 0)
WHALES=$(sqlite3 "$BASE/polymarket-bot/state/learners.sqlite" "SELECT COUNT(*) FROM whale_positions WHERE observed_ts > $(($TS - 3600))" 2>/dev/null || echo 0)

printf '{"ts":%d,"total_prims":%d,"ft_prims":%d,"pm_prims":%d,"ml_prims":%d,"registry":%d,"opp_last_hr":%d,"scored":%d,"whale_last_hr":%d}\n' \
    "$TS" "$TOTAL_PRIMS" "$FT_PRIMS" "$PM_PRIMS" "$ML_PRIMS" "$REG_ENTRIES" "$OPPS" "$SCORED" "$WHALES" >> "$STATE"

# Also update a human-readable dashboard
cat > "$BASE/ai-core/state/BREADTH_DASHBOARD.md" <<EOF
# Swarm Breadth Dashboard
Last update: $(date -u +%FT%TZ)

| Metric | Value |
|---|---|
| Total prims (library) | $TOTAL_PRIMS |
| - Freqtrade prims | $FT_PRIMS |
| - Polymarket prims | $PM_PRIMS |
| - Millionaire prims | $ML_PRIMS |
| Registry entries | $REG_ENTRIES |
| Opportunities last hour | $OPPS |
| Total scored signals | $SCORED |
| Whale events last hour | $WHALES |

Recent metrics (last 5 rows of swarm_metrics.jsonl):
\`\`\`
$(tail -5 "$STATE" 2>/dev/null)
\`\`\`
EOF
