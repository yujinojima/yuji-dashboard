#!/bin/bash
# Stop hook: keep the orchestrator going while a run is "running" and has no report.md.
# Blocks stopping (exit 2) at most 40 times per run so a bad run cannot loop forever.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
for state in features/*/state.json; do
  [ -f "$state" ] || continue
  grep -Eq '"status"[[:space:]]*:[[:space:]]*"running"' "$state" || continue
  dir=$(dirname "$state")
  [ -f "$dir/verification/report.md" ] && continue
  count_file="$dir/.stop-count"
  count=$(cat "$count_file" 2>/dev/null || echo 0)
  [ "$count" -ge 40 ] && continue
  echo $((count + 1)) > "$count_file"
  echo "goal-orchestrator: $dir is still running and has no verification/report.md. Read $state and continue from the current checkpoint. Do not stop or ask the user until the report exists (STATUS: PASSED or PARKED)." >&2
  exit 2
done
exit 0
