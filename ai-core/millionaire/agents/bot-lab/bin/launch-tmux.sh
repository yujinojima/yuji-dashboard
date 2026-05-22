#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
D="$ROOT/ai-core/millionaire/agents/bot-lab"
SESSION="${BOT_LAB_SESSION:-pivot-bot-lab}"
CLAUDE_BIN="${CLAUDE_BIN:-claude}"

if tmux has-session -t "$SESSION" 2>/dev/null; then
  echo "Bot lab already running: $SESSION"
  echo "Attach: tmux attach -t $SESSION"
  exit 0
fi

make_window() {
  local name="$1" role="$2"
  tmux new-window -t "$SESSION" -n "$name" "cd '$ROOT' && printf '%s\n' '=== $name ===' && cat '$D/SAFETY.md' '$D/roles/$role.md' && printf '\n---\nStart Claude manually in this pane when ready:\n$CLAUDE_BIN\n\nSuggested first prompt: Read the safety/role text above, inspect the repo, then propose one safe next task. Do not start paper/live trading.\n' && exec bash"
}

tmux new-session -d -s "$SESSION" -n conductor "cd '$ROOT' && printf '%s\n' '=== conductor ===' && cat '$D/SAFETY.md' '$D/roles/conductor.md' && printf '\n---\nStart Claude manually in this pane when ready:\n$CLAUDE_BIN\n\nSuggested first prompt: Coordinate one safe local improvement for PivotBreakout observation tooling.\n' && exec bash"
make_window strategy strategy-engineer
make_window backtest backtest-scientist
make_window risk risk-guardian
make_window observer paper-observer

tmux select-window -t "$SESSION:conductor"
echo "Started tmux session: $SESSION"
echo "Attach: tmux attach -t $SESSION"
echo "Note: Claude is NOT auto-started; panes are prepared for interactive/manual agent work."
