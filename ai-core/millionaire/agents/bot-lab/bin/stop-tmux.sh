#!/usr/bin/env bash
set -euo pipefail
SESSION="${BOT_LAB_SESSION:-pivot-bot-lab}"
if tmux has-session -t "$SESSION" 2>/dev/null; then
  tmux kill-session -t "$SESSION"
  echo "stopped: $SESSION"
else
  echo "not running: $SESSION"
fi
