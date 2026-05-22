#!/usr/bin/env bash
# Read-only Git maintenance health check for Pivot Bot Lab.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

warn=0
fail=0

printf '# Pivot Bot Lab Git health\n\n'
printf 'Boundary: read-only git inspection; no prune, gc, deletion, or push.\n\n'

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  printf '🛑 Not inside a git work tree: %s\n' "$ROOT"
  exit 1
fi
printf '✅ Git work tree detected\n'
printf 'HEAD: `%s`\n\n' "$(git rev-parse --short HEAD 2>/dev/null || printf unknown)"

if [ -f .git/gc.log ]; then
  warn=$((warn+1))
  printf '⚠️  Git auto-gc is blocked by `.git/gc.log`\n\n'
  printf 'gc.log excerpt:\n\n```text\n'
  sed -n '1,80p' .git/gc.log
  printf '\n```\n\n'
  if grep -qi 'too many unreachable loose objects' .git/gc.log; then
    printf 'Detected recurring issue: too many unreachable loose objects.\n\n'
  fi
else
  printf '✅ No .git/gc.log blocker found\n\n'
fi

loose_count="unknown"
if git_dir="$(git rev-parse --git-dir 2>/dev/null)" && [ -d "$git_dir/objects" ]; then
  loose_count="$(find "$git_dir/objects" -path "$git_dir/objects/pack" -prune -o -type f -print 2>/dev/null | wc -l | tr -d ' ')"
fi
printf 'Loose object count estimate: `%s`\n\n' "$loose_count"

if [ "$warn" -gt 0 ]; then
  cat <<'EOF'
Verdict: WARN.
Recommended human-approved maintenance later:
  1. Inspect .git/gc.log
  2. If acceptable, run manual cleanup such as git prune / git gc
  3. Remove .git/gc.log only after root cause is corrected

This check intentionally does not perform cleanup.
EOF
  exit 2
fi

if [ "$fail" -gt 0 ]; then
  printf 'Verdict: FAIL.\n'
  exit 1
fi

printf 'Verdict: PASS.\n'
