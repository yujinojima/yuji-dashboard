#!/bin/bash
# watchdog.sh — DISABLED 2026-04-25 by user directive.
# Replaced by /home/yuji/Desktop/Yuji Project/ai-core/tradepractice/ralph-cron.sh
# (every 3h, MAX_CYCLES=5, no parallel sessions).
#
# If you find yourself looking at this, do NOT re-enable the watchdog. The
# policy is: ralph-cron fires every 3h and owns tradepractice session lifecycle.
LOG="$(dirname "$0")/cron.log"
printf '[%s] WATCHDOG: DISABLED — ralph-cron.sh owns session lifecycle now\n' \
  "$(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG"
exit 0
