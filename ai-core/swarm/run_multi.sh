#!/bin/bash
# Spawn N concurrent tradepractice sessions (different tmux names), for speed.
# Each runs independently alternating freqtrade/polymarket cycles.
set -u
BASE="/home/yuji/Desktop/Yuji Project"
N="${1:-2}"  # default 2 concurrent instances
for i in $(seq 1 "$N"); do
  NAME="tradepractice-$i"
  if tmux has-session -t "$NAME" 2>/dev/null; then
    echo "skip: $NAME already running"
    continue
  fi
  # Launch with unique session name
  ( cd "$BASE/ai-core/tradepractice" && \
    MAX_CYCLES=3 MODEL_ANALYST=sonnet MODEL_IMPLEMENTER=sonnet \
    SESSION_NAME_OVERRIDE="$NAME" \
    bash launch.sh >> "$BASE/ai-core/state/swarm_$NAME.log" 2>&1 ) &
  disown
  echo "launched: $NAME"
  sleep 3
done
