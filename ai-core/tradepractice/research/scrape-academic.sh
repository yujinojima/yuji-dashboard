#!/bin/bash
# scrape-academic.sh — weekly scrape of arXiv q-fin.ST + q-fin.TR new submissions.
# Writes a Markdown brief to knowledge/raw-research/academic/<YYYY-MM-DD>.md
# Uses only curl + xmllint — no MCP hard dependency.

set -euo pipefail

BASE="/home/yuji/Desktop/Yuji Project/ai-core/tradepractice"
KNOWLEDGE_DIR="$BASE/knowledge"
OUT_DIR="$KNOWLEDGE_DIR/raw-research/academic"
LOG="/home/yuji/Desktop/Yuji Project/ai-core/logs/research-scrape.log"
DATE="$(date -u +%Y-%m-%d)"
OUT_FILE="$OUT_DIR/$DATE.md"
LAST7=$(find "$OUT_DIR" -name '*.md' -mtime -7 -not -name "$DATE.md" 2>/dev/null || true)
mkdir -p "$OUT_DIR" "$(dirname "$LOG")"

log() { echo "[$(date -u +%FT%TZ)] [academic] $*" | tee -a "$LOG" >&2; }

QUERY='cat:q-fin.ST+OR+cat:q-fin.TR'
URL="http://export.arxiv.org/api/query?search_query=${QUERY}&sortBy=submittedDate&sortOrder=descending&max_results=15"

{
  echo "# arXiv q-fin Scrape — $DATE"
  echo
  echo "**Cadence:** weekly   **Categories:** q-fin.ST (statistical finance), q-fin.TR (trading & microstructure)"
  echo "**Query:** \`$QUERY\`"
  echo
} > "$OUT_FILE"

log "fetching $URL"
TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT

if ! curl -fsSL --max-time 30 -A 'tradepractice-research/1.0' "$URL" -o "$TMP" 2>>"$LOG"; then
  log "ERROR: arXiv fetch failed"
  echo "## FAILURE" >> "$OUT_FILE"
  echo "- arXiv Atom feed fetch failed at $(date -u +%FT%TZ). See $LOG." >> "$OUT_FILE"
  exit 0
fi

# Parse Atom with xmllint + xpath-style queries
# The arXiv Atom namespace is http://www.w3.org/2005/Atom
entry_count=$(xmllint --xpath 'count(//*[local-name()="entry"])' "$TMP" 2>/dev/null || echo 0)
log "parsed $entry_count entries"

{
  echo "## Recent submissions ($entry_count returned)"
  echo
} >> "$OUT_FILE"

# Build list of yesterday/earlier URLs for dedupe
SEEN_URLS=""
if [[ -n "$LAST7" ]]; then
  SEEN_URLS=$(grep -hoE 'https?://arxiv\.org/abs/[^ )]+' $LAST7 2>/dev/null | sort -u || true)
fi

dedup_skipped=0
written=0

for i in $(seq 1 "$entry_count"); do
  title=$(xmllint --xpath "string(//*[local-name()='entry'][$i]/*[local-name()='title'])" "$TMP" 2>/dev/null | tr '\n' ' ' | sed 's/  */ /g' | sed 's/^ *//;s/ *$//')
  link=$(xmllint --xpath "string(//*[local-name()='entry'][$i]/*[local-name()='id'])" "$TMP" 2>/dev/null | tr -d '\n')
  published=$(xmllint --xpath "string(//*[local-name()='entry'][$i]/*[local-name()='published'])" "$TMP" 2>/dev/null | cut -c1-10)
  summary=$(xmllint --xpath "string(//*[local-name()='entry'][$i]/*[local-name()='summary'])" "$TMP" 2>/dev/null | tr '\n' ' ' | sed 's/  */ /g' | sed 's/^ *//;s/ *$//')
  authors=$(xmllint --xpath "//*[local-name()='entry'][$i]/*[local-name()='author']/*[local-name()='name']/text()" "$TMP" 2>/dev/null | tr '\n' ';' | sed 's/;$//' | sed 's/;/, /g')

  # Dedupe
  if [[ -n "$SEEN_URLS" ]] && echo "$SEEN_URLS" | grep -qF "$link"; then
    dedup_skipped=$((dedup_skipped+1))
    continue
  fi

  summary_excerpt=$(echo "$summary" | cut -c1-500)

  {
    echo "### $title"
    echo
    echo "- **Published:** $published"
    echo "- **Authors:** ${authors:-unknown}"
    echo "- **Link:** $link"
    echo
    echo "**Abstract (first 500 chars):** $summary_excerpt"
    echo
  } >> "$OUT_FILE"
  written=$((written+1))
done

{
  echo "---"
  echo "_$written new entries written; $dedup_skipped skipped as duplicates of last 7 days._"
} >> "$OUT_FILE"

log "wrote $OUT_FILE (new=$written, dedup=$dedup_skipped)"
echo "$OUT_FILE"
