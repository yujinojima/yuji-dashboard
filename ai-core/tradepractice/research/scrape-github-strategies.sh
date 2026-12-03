#!/bin/bash
# scrape-github-strategies.sh — daily scrape of freqtrade strategy repos on GitHub.
# Writes a Markdown brief to knowledge/raw-research/github/<YYYY-MM-DD>.md
# Uses gh CLI if available; falls back to unauth'd REST API via curl.
# No secrets required. GITHUB_TOKEN env var used if set (raises rate limit 60→5000/hr).

set -euo pipefail

BASE="/home/yuji/Desktop/Yuji Project/ai-core/tradepractice"
KNOWLEDGE_DIR="$BASE/knowledge"
OUT_DIR="$KNOWLEDGE_DIR/raw-research/github"
LOG="/home/yuji/Desktop/Yuji Project/ai-core/logs/research-scrape.log"
DATE="$(date -u +%Y-%m-%d)"
OUT_FILE="$OUT_DIR/$DATE.md"
YESTERDAY_FILE="$OUT_DIR/$(date -u -d 'yesterday' +%Y-%m-%d).md"
mkdir -p "$OUT_DIR" "$(dirname "$LOG")"

log() { echo "[$(date -u +%FT%TZ)] [github] $*" | tee -a "$LOG" >&2; }

AUTH_HEADER=()
if [[ -n "${GITHUB_TOKEN:-}" ]]; then
  AUTH_HEADER=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi

api() {
  # usage: api <path-with-query>
  curl -fsSL -H "Accept: application/vnd.github+json" "${AUTH_HEADER[@]}" \
    "https://api.github.com/$1" 2>>"$LOG" || return 1
}

# --- Build the brief ---
{
  echo "# GitHub Strategy Scrape — $DATE"
  echo
  echo "**Cadence:** daily   **Source:** github.com   **Mode:** REST API"
  echo
} > "$OUT_FILE"

log "starting daily scrape"

# 1. Top freqtrade strategy repos, sorted by recent activity
REPOS_JSON="$(api "search/repositories?q=freqtrade+strategy+language:python&sort=updated&order=desc&per_page=20" || echo '{}')"
REPO_COUNT=$(echo "$REPOS_JSON" | jq -r '.items // [] | length')
log "fetched $REPO_COUNT candidate repos"

{
  echo "## Recent freqtrade strategy repositories (top 20 by updated_at)"
  echo
  echo "| Stars | Repo | Updated | Description |"
  echo "|------:|------|---------|-------------|"
  echo "$REPOS_JSON" | jq -r '.items[]? | "| \(.stargazers_count) | [\(.full_name)](\(.html_url)) | \(.updated_at | .[0:10]) | \((.description // "—") | gsub("\\|"; "\\|") | .[0:120]) |"'
  echo
} >> "$OUT_FILE"

# 2. Recent IStrategy subclass code search
CODE_JSON="$(api "search/code?q=class+extends:IStrategy+language:python&per_page=30" 2>/dev/null || echo '{}')"
CODE_COUNT=$(echo "$CODE_JSON" | jq -r '.items // [] | length')
log "fetched $CODE_COUNT IStrategy code hits (may be 0 if unauthenticated — code search requires auth)"

if [[ "$CODE_COUNT" -gt 0 ]]; then
  {
    echo "## IStrategy subclass code hits ($CODE_COUNT)"
    echo
    echo "$CODE_JSON" | jq -r '.items[]? | "- [\(.repository.full_name)/\(.path)](\(.html_url))"' | head -30
    echo
  } >> "$OUT_FILE"
else
  echo "## IStrategy code search: skipped (unauthenticated code search returns 0; set GITHUB_TOKEN to enable)" >> "$OUT_FILE"
  echo >> "$OUT_FILE"
fi

# 3. Deep-dive the top 3 starred repos — fetch README + first strategy file
TOP3=$(echo "$REPOS_JSON" | jq -r '[.items // [] | sort_by(-.stargazers_count)] | .[0] | .[0:3] | .[]? | "\(.full_name)"')

{
  echo "## Top-3 deep-dives (README excerpt + strategy file listing)"
  echo
} >> "$OUT_FILE"

while IFS= read -r repo; do
  [[ -z "$repo" ]] && continue
  log "deep-dive: $repo"
  readme_json=$(api "repos/$repo/readme" 2>/dev/null || echo '{}')
  readme_text=$(echo "$readme_json" | jq -r '.content // ""' | base64 -d 2>/dev/null | head -40 || echo "(readme fetch failed)")
  contents_json=$(api "repos/$repo/contents/user_data/strategies" 2>/dev/null || api "repos/$repo/contents" 2>/dev/null || echo '[]')
  strat_files=$(echo "$contents_json" | jq -r '.[]? | select(.name|test("\\.py$")) | "- \(.name): \(.html_url)"' | head -5)

  {
    echo "### $repo"
    echo
    echo "**Strategy files (first 5 .py):**"
    echo "${strat_files:-none found at standard paths}"
    echo
    echo "**README excerpt:**"
    echo '```'
    echo "$readme_text" | head -30
    echo '```'
    echo
  } >> "$OUT_FILE"
done <<< "$TOP3"

# 4. Dedupe against yesterday — strip URLs that also appeared yesterday
if [[ -f "$YESTERDAY_FILE" ]]; then
  dupes=$(grep -oE 'https://github.com/[^) ]+' "$YESTERDAY_FILE" 2>/dev/null | sort -u)
  if [[ -n "$dupes" ]]; then
    seen=$(comm -12 <(grep -oE 'https://github.com/[^) ]+' "$OUT_FILE" | sort -u) <(echo "$dupes") | wc -l)
    echo "" >> "$OUT_FILE"
    echo "_Dedup note: $seen URL(s) also appeared in $(basename "$YESTERDAY_FILE")._" >> "$OUT_FILE"
  fi
fi

log "wrote $OUT_FILE ($(wc -l < "$OUT_FILE") lines)"
echo "$OUT_FILE"
