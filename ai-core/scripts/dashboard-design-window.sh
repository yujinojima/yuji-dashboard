#!/usr/bin/env bash
# Dashboard design loop — bounded time window.
# Runs ai-core/scripts/dashboard-design-loop.sh repeatedly until the window
# expires. Designed for hand-triggered "work on this for N minutes" sessions.
#
# Usage:
#   dashboard-design-window.sh [duration_seconds] [cadence_seconds]
#   (defaults: 1800s window, 900s cadence — 2 cycles in 30 min)
#
#   delayed start:
#   nohup bash -c 'sleep 1500 && /abs/path/dashboard-design-window.sh' \
#         >> /abs/path/window.log 2>&1 &

set -u

REPO="/home/yuji/Desktop/Yuji Project"
SCRIPT="$REPO/ai-core/scripts/dashboard-design-loop.sh"
LOG="$REPO/ai-core/logs/dashboard-design-window.log"

DURATION=${1:-1800}
CADENCE=${2:-900}

START=$(date +%s)
END=$(( START + DURATION ))
CYCLE=0

mkdir -p "$(dirname "$LOG")"
{
  echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] window start duration=${DURATION}s cadence=${CADENCE}s"
} >> "$LOG"

while :; do
  NOW=$(date +%s)
  if [ "$NOW" -ge "$END" ]; then break; fi
  CYCLE=$(( CYCLE + 1 ))
  echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] cycle #$CYCLE invoking loop" >> "$LOG"
  "$SCRIPT" >> "$LOG" 2>&1
  NOW=$(date +%s)
  REMAINING=$(( END - NOW ))
  if [ "$REMAINING" -le 60 ]; then break; fi  # not enough time for another cycle
  if [ "$REMAINING" -le "$CADENCE" ]; then
    echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] ${REMAINING}s left, below cadence — stopping" >> "$LOG"
    break
  fi
  sleep "$CADENCE"
done

echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] window done ran=$CYCLE cycles" >> "$LOG"
