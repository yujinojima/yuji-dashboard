#!/usr/bin/env bash
# strategy_selector.sh
# ---------------------------------------------------------------------------
# Champion / Challenger tournament selector for the freqtrade dry-run cluster.
#
# For each of { freqtrade-champion, freqtrade-challenger-a, freqtrade-challenger-b }
# this script:
#   1. Reads the container's isolated sqlite DB via `docker exec … sqlite3`
#   2. Computes rolling-30-day performance metrics
#        - total_profit_pct
#        - n_trades
#        - win_rate
#        - sharpe (daily-return approximation; sqrt(252) annualised)
#        - calmar (total_profit_pct / max_drawdown_pct)
#        - max_drawdown_pct
#   3. Scores each bot with: 0.4*sharpe + 0.3*calmar + 0.3*(total_profit_pct/10)
#   4. If best challenger score > champion score * 1.15 AND challenger n_trades >= 15,
#      rewrites the `--strategy <X>` token on the champion service in docker-compose.yml
#      and recreates the champion service only (no peer restart).
#   5. Appends a JSON row to ai-core/logs/strategy-selection.jsonl.
#
# Cadence: weekly (Sunday 03:00). Cron entry is installed commented-out in the
# user's crontab; uncomment to enable.
#
# Requires: docker, jq, sqlite3 inside each container (freqtrade image has it).
# ---------------------------------------------------------------------------
set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
COMPOSE_FILE="$WORKSPACE/freqtrade/docker-compose.yml"
LOG_FILE="$WORKSPACE/ai-core/logs/strategy-selection.jsonl"
PROMOTION_CUSHION="1.15"   # challenger must beat champion by at least 15%
MIN_TRADES="15"            # min trades in rolling window to be eligible
WINDOW_DAYS="30"

mkdir -p "$(dirname "$LOG_FILE")"

# --- container / db mapping ----------------------------------------------------
# role_label container_name db_path_in_container
ROLES=(
    "champion|freqtrade-champion|/freqtrade/user_data/tradesv3.champion.sqlite"
    "challenger-a|freqtrade-challenger-a|/freqtrade/user_data/tradesv3.challenger-a.sqlite"
    "challenger-b|freqtrade-challenger-b|/freqtrade/user_data/tradesv3.challenger-b.sqlite"
)

ts() { date -u +"%Y-%m-%dT%H:%M:%SZ"; }

# ---------------------------------------------------------------------------
# Query a single container's trades table. Returns one JSON object on stdout.
# Fails loudly if the container or DB is unreachable.
# ---------------------------------------------------------------------------
compute_metrics_for() {
    local container="$1"
    local db_path="$2"
    local sql

    # All closed trades within the rolling window, ordered by close_date.
    # close_profit is a decimal fraction (0.01 = +1%).
    # close_profit_abs is in stake currency.
    sql="
SELECT
    COALESCE(strftime('%Y-%m-%d', close_date), '') AS day,
    COALESCE(close_profit, 0.0)                   AS pnl_pct,
    COALESCE(close_profit_abs, 0.0)               AS pnl_abs
FROM trades
WHERE close_date IS NOT NULL
  AND close_date >= datetime('now','-${WINDOW_DAYS} days')
ORDER BY close_date ASC;
"

    # -separator '|' is the sqlite default; keep explicit for clarity.
    local rows
    rows="$(docker exec "$container" sqlite3 -noheader -separator '|' "$db_path" "$sql" 2>&1)" || {
        echo "ERROR querying $container: $rows" >&2
        return 1
    }

    python3 - "$rows" <<'PY'
import json, math, sys, statistics
from collections import defaultdict

raw = sys.argv[1]
rows = [r for r in raw.splitlines() if r.strip()]
trades = []
for r in rows:
    parts = r.split('|')
    if len(parts) < 3:
        continue
    day, pnl_pct, _ = parts[0], parts[1], parts[2]
    try:
        trades.append((day, float(pnl_pct)))
    except ValueError:
        continue

n = len(trades)
if n == 0:
    print(json.dumps({
        "n_trades": 0, "total_profit_pct": 0.0, "win_rate": 0.0,
        "sharpe": 0.0, "calmar": 0.0, "max_drawdown_pct": 0.0, "score": 0.0,
    }))
    sys.exit(0)

wins = sum(1 for _, p in trades if p > 0)
win_rate = wins / n

# Additive approximation of total return in pct (conservative; trades compound
# only weakly on dry-run fixed-stake setups so this stays close to the real
# cumulative figure).
total_profit_pct = sum(p for _, p in trades) * 100.0

# Daily returns — average pct pnl per day (days with no trades contribute 0).
by_day = defaultdict(list)
for d, p in trades:
    by_day[d].append(p)
daily_rets = [sum(v) for v in by_day.values()]

if len(daily_rets) >= 2:
    mu = statistics.fmean(daily_rets)
    sd = statistics.pstdev(daily_rets)
    sharpe = (mu / sd * math.sqrt(252)) if sd > 1e-9 else 0.0
else:
    sharpe = 0.0

# Max drawdown of cumulative pct equity curve.
equity = 0.0
peak = 0.0
max_dd = 0.0
for _, p in trades:
    equity += p * 100.0
    peak = max(peak, equity)
    dd = peak - equity
    max_dd = max(max_dd, dd)

max_dd_pct = max_dd  # already in pct units
calmar = (total_profit_pct / max_dd_pct) if max_dd_pct > 1e-9 else 0.0

score = 0.4 * sharpe + 0.3 * calmar + 0.3 * (total_profit_pct / 10.0)

print(json.dumps({
    "n_trades": n,
    "total_profit_pct": round(total_profit_pct, 4),
    "win_rate": round(win_rate, 4),
    "sharpe": round(sharpe, 4),
    "calmar": round(calmar, 4),
    "max_drawdown_pct": round(max_dd_pct, 4),
    "score": round(score, 4),
}))
PY
}

# ---------------------------------------------------------------------------
# Read the current --strategy token on a given service line block.
# We anchor on the unique logfile path to pick the right service.
# ---------------------------------------------------------------------------
current_strategy_for_role() {
    local role="$1"
    local logtoken="freqtrade-${role}.log"
    grep -E "$logtoken" "$COMPOSE_FILE" | grep -oE -- '--strategy [A-Za-z0-9_]+' | awk '{print $2}' | head -n1
}

# ---------------------------------------------------------------------------
# Rewrite the champion service's --strategy token to a new strategy,
# preserving everything else on the line.
# ---------------------------------------------------------------------------
swap_champion_strategy() {
    local new_strategy="$1"
    local tmp
    tmp="$(mktemp)"

    awk -v new="$new_strategy" '
        /freqtrade-champion\.log/ {
            # Replace only on the champion line.
            sub(/--strategy [A-Za-z0-9_]+/, "--strategy " new)
        }
        { print }
    ' "$COMPOSE_FILE" > "$tmp"

    mv "$tmp" "$COMPOSE_FILE"
}

# ---------------------------------------------------------------------------
# Recreate only the champion service in place.
# ---------------------------------------------------------------------------
recreate_champion() {
    ( cd "$WORKSPACE/freqtrade" && docker compose up -d --force-recreate freqtrade-champion )
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
declare -A METRICS
declare -A STRAT

for entry in "${ROLES[@]}"; do
    role="${entry%%|*}"
    rest="${entry#*|}"
    container="${rest%%|*}"
    db_path="${rest##*|}"

    if ! docker inspect -f '{{.State.Running}}' "$container" >/dev/null 2>&1; then
        echo "ERROR: container $container is not running" >&2
        exit 1
    fi

    METRICS[$role]="$(compute_metrics_for "$container" "$db_path")"
    STRAT[$role]="$(current_strategy_for_role "$role" || true)"
done

champ_score="$(echo "${METRICS[champion]}" | jq -r '.score')"
champ_strategy="${STRAT[champion]:-unknown}"

# Rank challengers by score and pick the best.
best_role=""
best_score="-inf"
for role in challenger-a challenger-b; do
    s="$(echo "${METRICS[$role]}" | jq -r '.score')"
    # bash floating-compare via awk
    if awk -v a="$s" -v b="$best_score" 'BEGIN { exit !(a > b) }'; then
        best_score="$s"
        best_role="$role"
    fi
done

best_strategy="${STRAT[$best_role]:-unknown}"
best_trades="$(echo "${METRICS[$best_role]}" | jq -r '.n_trades')"
threshold="$(awk -v c="$champ_score" -v k="$PROMOTION_CUSHION" 'BEGIN { printf "%.6f", c * k }')"

swap_occurred=false
reason=""

if awk -v b="$best_score" -v t="$threshold" 'BEGIN { exit !(b > t) }' \
   && [ "$best_trades" -ge "$MIN_TRADES" ] \
   && [ "$best_strategy" != "$champ_strategy" ] \
   && [ -n "$best_strategy" ] \
   && [ "$best_strategy" != "unknown" ]; then
    reason="promote:${best_role} score=${best_score} > champion=${champ_score} * ${PROMOTION_CUSHION} (=${threshold}); strategy ${champ_strategy} -> ${best_strategy}"
    swap_champion_strategy "$best_strategy"
    recreate_champion
    swap_occurred=true
else
    if [ "$best_trades" -lt "$MIN_TRADES" ]; then
        reason="no-swap:best_challenger_trades=${best_trades} < min=${MIN_TRADES}"
    elif [ "$best_strategy" = "$champ_strategy" ]; then
        reason="no-swap:best_challenger_is_already_champion_strategy"
    else
        reason="no-swap:score_${best_score}_not_above_threshold_${threshold}"
    fi
fi

# --- emit JSON row ---
jq -nc \
    --arg ts "$(ts)" \
    --arg champ_strategy "$champ_strategy" \
    --argjson champ "${METRICS[champion]}" \
    --argjson a "${METRICS[challenger-a]}" \
    --argjson b "${METRICS[challenger-b]}" \
    --arg a_strategy "${STRAT[challenger-a]:-unknown}" \
    --arg b_strategy "${STRAT[challenger-b]:-unknown}" \
    --arg best_role "$best_role" \
    --arg best_strategy "$best_strategy" \
    --argjson swap_occurred "$swap_occurred" \
    --arg reason "$reason" \
    '{
        ts: $ts,
        window_days: '"$WINDOW_DAYS"',
        champion: {
            strategy: $champ_strategy,
            metrics: $champ
        },
        challengers: {
            a: { strategy: $a_strategy, metrics: $a },
            b: { strategy: $b_strategy, metrics: $b }
        },
        best_challenger: { role: $best_role, strategy: $best_strategy },
        promotion_cushion: '"$PROMOTION_CUSHION"',
        min_trades: '"$MIN_TRADES"',
        swap_occurred: $swap_occurred,
        reason: $reason
    }' >> "$LOG_FILE"

echo "strategy_selector: $reason"
