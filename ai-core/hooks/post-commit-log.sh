#!/usr/bin/env bash
# Post-commit hook — appends one structured line to commits.jsonl.
# Replaces the 2026-04-07 logging protocol (deleted 2026-04-24).
#
# Install per repo:
#   ln -sf "$(pwd)/../../ai-core/hooks/post-commit-log.sh" .git/hooks/post-commit
#
# Or via a one-off from each project root:
#   cp /path/to/ai-core/hooks/post-commit-log.sh .git/hooks/post-commit
#   chmod +x .git/hooks/post-commit
#
# One line per commit. No review chain. Behaviour Manager reads this weekly.

set -euo pipefail

LOG_FILE="${AI_CORE_COMMITS_LOG:-/home/yuji/Desktop/Yuji Project/ai-core/logs/commits.jsonl}"

mkdir -p "$(dirname "$LOG_FILE")"

# Commit metadata
SHA=$(git rev-parse HEAD)
BRANCH=$(git rev-parse --abbrev-ref HEAD)
TS=$(git show -s --format=%cI HEAD)        # ISO 8601 committer date
SUBJECT=$(git show -s --format=%s HEAD | sed 's/"/\\"/g')
AUTHOR=$(git show -s --format=%ae HEAD)
FILES_CHANGED=$(git show --name-only --format="" HEAD | grep -c . || echo 0)

# Project: last path segment of top-level dir (e.g. ALLOK8R, The-Life-Experiment)
PROJECT=$(basename "$(git rev-parse --show-toplevel)")

# Agent hint: conventional commit prefix (feat, fix, refactor, docs, chore) or "unknown"
AGENT_HINT=$(echo "$SUBJECT" | grep -oE '^[a-z]+(\([^)]+\))?:' | sed 's/[:(].*//' || echo "unknown")

# Pattern refs: if the commit message contains "p-prim:<name>" references, extract them.
# Convention: agents that activated p-prims cite them in the commit body as "p-prim:<pattern>".
PATTERN_REFS=$(git show -s --format=%B HEAD | grep -oE 'p-prim:[a-z0-9/-]+' | sed 's/p-prim://' | jq -Rs 'split("\n")|map(select(length>0))' 2>/dev/null || echo "[]")

# Emit JSONL line
jq -nc \
  --arg ts "$TS" \
  --arg project "$PROJECT" \
  --arg branch "$BRANCH" \
  --arg sha "$SHA" \
  --arg subject "$SUBJECT" \
  --arg author "$AUTHOR" \
  --argjson files_changed "$FILES_CHANGED" \
  --arg agent_hint "$AGENT_HINT" \
  --argjson pattern_refs "$PATTERN_REFS" \
  '{ts:$ts,project:$project,branch:$branch,sha:$sha,subject:$subject,author:$author,files_changed:$files_changed,agent_hint:$agent_hint,pattern_refs:$pattern_refs}' \
  >> "$LOG_FILE"

# Silent on success. Failure goes to stderr but never blocks the commit.
