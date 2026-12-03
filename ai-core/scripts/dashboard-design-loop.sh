#!/usr/bin/env bash
# Dashboard Design Loop — one cycle.
#
# Creates a proposal branch, invokes `claude -p` with the orchestration prompt,
# commits any changes on the branch (never on main), writes a report, and
# returns the worktree to the original branch. Designed to be run by cron
# every 15 min.
#
# Usage:
#   ai-core/scripts/dashboard-design-loop.sh          # one cycle
#   LOOP_DRY_RUN=1 ai-core/scripts/dashboard-design-loop.sh  # print plan only

set -uo pipefail

REPO="/home/yuji/Desktop/Yuji Project"
cd "$REPO" || exit 1

TS=$(date -u +%Y%m%dT%H%M%SZ)
BRANCH="design-loop/$TS"
REPORT_DIR="$REPO/ai-core/reports/dashboard-design"
REPORT="$REPORT_DIR/$TS.md"
LOG="$REPO/ai-core/logs/dashboard-design-loop.log"
PROMPT="$REPO/ai-core/prompts/dashboard-design-loop.md"
LOCKFILE="/tmp/yuji-dashboard-design-loop.lock"

mkdir -p "$REPORT_DIR" "$(dirname "$LOG")"

# Single-instance lock — skip if previous cycle still running.
if [[ -f "$LOCKFILE" ]]; then
  PID=$(cat "$LOCKFILE" 2>/dev/null || echo "")
  if [[ -n "$PID" ]] && kill -0 "$PID" 2>/dev/null; then
    echo "[$TS] previous cycle (pid=$PID) still running, skipping" >> "$LOG"
    exit 0
  fi
fi
echo $$ > "$LOCKFILE"
trap 'rm -f "$LOCKFILE"' EXIT

echo "[$TS] === cycle start ===" >> "$LOG"

# Preconditions: clean tracked files in yujidashboard/. Untracked files are OK.
# We only block on modified/added/deleted tracked content (M, A, D, R, C).
DIRTY=$(git status --porcelain yujidashboard/ 2>/dev/null | grep -E '^[MADRC]' | wc -l)
if [[ "$DIRTY" -gt 0 ]]; then
  echo "[$TS] yujidashboard/ has modified tracked files — skipping cycle" >> "$LOG"
  exit 0
fi

ORIG_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main")

if [[ "${LOOP_DRY_RUN:-0}" == "1" ]]; then
  echo "[DRY] would create branch: $BRANCH"
  echo "[DRY] would invoke: claude -p < $PROMPT"
  echo "[DRY] would write report: $REPORT"
  exit 0
fi

git checkout -b "$BRANCH" >/dev/null 2>&1 || {
  echo "[$TS] failed to create branch $BRANCH" >> "$LOG"; exit 1;
}

# Build the cycle-specific prompt header with context.
RECENT_COMMITS=$(git log --oneline -5 main -- yujidashboard/ 2>/dev/null)
DASHBOARD_LINES=$(wc -l < "$REPO/yujidashboard/dashboard.html")
LAYOUT_JSON=$(cat "$REPO/yujidashboard/layout.json" 2>/dev/null)
LAST_REPORTS=$(ls -t "$REPORT_DIR" 2>/dev/null | head -3)

CYCLE_PROMPT=$(mktemp)
{
  cat "$PROMPT"
  echo ""
  echo "## Cycle context (auto-inserted)"
  echo ""
  echo "- Timestamp: $TS"
  echo "- Branch: $BRANCH"
  echo "- dashboard.html lines: $DASHBOARD_LINES"
  echo "- Report target: $REPORT"
  echo ""
  echo "### Recent dashboard commits on main"
  echo '```'
  echo "$RECENT_COMMITS"
  echo '```'
  echo ""
  echo "### Current layout.json"
  echo '```json'
  echo "$LAYOUT_JSON"
  echo '```'
  echo ""
  echo "### Last 3 design-loop reports"
  echo '```'
  echo "$LAST_REPORTS"
  echo '```'
} > "$CYCLE_PROMPT"

# Invoke Claude non-interactively with minimum required permissions.
# The prompt instructs Claude to Edit the dashboard, commit, and write the report.
claude -p \
  --permission-mode acceptEdits \
  --allowed-tools "Read,Edit,Write,Grep,Glob,Bash(git:*)" \
  < "$CYCLE_PROMPT" \
  >> "$LOG" 2>&1

CLAUDE_EXIT=$?
rm -f "$CYCLE_PROMPT"

CHANGES=$(git status --porcelain 2>/dev/null | wc -l)
if [[ "$CHANGES" -eq 0 ]]; then
  echo "[$TS] no changes produced (claude exit=$CLAUDE_EXIT) — deleting empty branch" >> "$LOG"
  git checkout "$ORIG_BRANCH" >/dev/null 2>&1
  git branch -D "$BRANCH" >/dev/null 2>&1
  exit 0
fi

# If Claude didn't commit itself, commit any staged/unstaged work as a fallback.
UNCOMMITTED=$(git status --porcelain 2>/dev/null | wc -l)
if [[ "$UNCOMMITTED" -gt 0 ]]; then
  git add -A yujidashboard/ ai-core/reports/dashboard-design/ 2>/dev/null
  git commit -m "design-loop: $TS (auto-commit fallback)" >/dev/null 2>&1 || true
fi

COMMIT=$(git rev-parse --short HEAD 2>/dev/null)
echo "[$TS] branch=$BRANCH commit=$COMMIT" >> "$LOG"

# Back to the branch the user was on.
git checkout "$ORIG_BRANCH" >/dev/null 2>&1

echo "[$TS] === cycle done ===" >> "$LOG"
