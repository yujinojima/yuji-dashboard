#!/usr/bin/env bash
# Install the lean agent workflow hooks in a git project.
#
# Usage: from the project root:
#   bash /home/yuji/Desktop/Yuji\ Project/ai-core/scripts/install-in-project.sh
#
# Or pass the target repo:
#   bash .../install-in-project.sh /path/to/repo
#
# Idempotent: re-running updates symlinks, doesn't duplicate.

set -euo pipefail

AI_CORE="$(cd "$(dirname "$0")/.." && pwd)"
TARGET="${1:-$(pwd)}"

if [ ! -d "$TARGET/.git" ]; then
  echo "[install] $TARGET is not a git repo (no .git directory). Aborting."
  exit 1
fi

echo "[install] ai-core: $AI_CORE"
echo "[install] target:  $TARGET"

# 1. Post-commit hook for structured commit logging
HOOK_SRC="$AI_CORE/hooks/post-commit-log.sh"
HOOK_DST="$TARGET/.git/hooks/post-commit"

if [ ! -f "$HOOK_SRC" ]; then
  echo "[install] missing hook source: $HOOK_SRC"
  exit 1
fi

if [ -L "$HOOK_DST" ]; then
  echo "[install] post-commit hook already symlinked, updating target"
  rm -f "$HOOK_DST"
elif [ -f "$HOOK_DST" ]; then
  echo "[install] EXISTING post-commit hook is a regular file — backing up to .bak"
  mv "$HOOK_DST" "$HOOK_DST.bak"
fi

ln -s "$HOOK_SRC" "$HOOK_DST"
chmod +x "$HOOK_DST"
echo "[install] post-commit hook installed: $HOOK_DST -> $HOOK_SRC"

# 2. Smoke test the activation helper can see the bank from this repo's cwd
echo "[install] verifying activation helper can read the p-prim bank..."
if node "$AI_CORE/scripts/activate-patterns.mjs" --paths="test.tsx" --format=json >/dev/null 2>&1; then
  BANK_SIZE=$(node "$AI_CORE/scripts/activate-patterns.mjs" --paths="test.tsx" --format=json | grep -oE '"bank_size":\s*[0-9]+' | grep -oE '[0-9]+')
  echo "[install] activation helper OK. Bank size: $BANK_SIZE patterns."
else
  echo "[install] WARNING: activation helper failed. Patterns bank may be missing or malformed."
fi

# 3. Write a CLAUDE.md note if one doesn't already mention p-prims
CLAUDE_MD="$TARGET/CLAUDE.md"
if [ -f "$CLAUDE_MD" ]; then
  if ! grep -q "ai-core/patterns" "$CLAUDE_MD"; then
    echo ""
    echo "[install] CLAUDE.md does not reference the p-prim bank."
    echo "[install] Consider adding this section (not done automatically):"
    echo ""
    cat <<'CLAUDE_SUGGEST'
## P-Prim Bank (Agent Context)

This project's domain-specific patterns live in `ai-core/patterns/<agent>/<project-slug>/`.
Before writing code, check activated p-prims for the file you're touching:

  node ai-core/scripts/activate-patterns.mjs --paths="<your-file>" --agent=frontend-builder

When you ship, cite activated p-prims in the commit body:
  p-prim:frontend-builder/allok8r/modal-contract
CLAUDE_SUGGEST
    echo ""
  else
    echo "[install] CLAUDE.md already references ai-core/patterns — skipping suggestion."
  fi
fi

# 4. Verify a test commit would log (without actually committing)
echo "[install] verifying commit logger dependencies..."
for cmd in git jq; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "[install] WARNING: '$cmd' not installed. Hook will fail silently."
  fi
done

echo ""
echo "[install] DONE. Next commit in this repo will log to:"
echo "  $AI_CORE/logs/commits.jsonl"
echo ""
echo "  Weekly: node $AI_CORE/scripts/defusion-scan.mjs"
echo "  Ad-hoc: node $AI_CORE/scripts/activate-patterns.mjs --paths=\"<file>\""
