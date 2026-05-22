#!/usr/bin/env bash
set -euo pipefail
SESSION="${BOT_LAB_SESSION:-pivot-bot-lab}"
if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "running: $SESSION"
  tmux list-windows -t "$SESSION"
else
  echo "not running: $SESSION"
fi
