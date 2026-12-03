#!/bin/bash
# scrape-pro-traders.sh — 3x/week scrape of curated pro-trader RSS/Atom feeds.
# Source list: pro-trader-sources.txt (name|url|category).
# Output: knowledge/raw-research/pro-traders/<YYYY-MM-DD>.md

set -euo pipefail

BASE="/home/yuji/Desktop/Yuji Project/ai-core/tradepractice"
OUT_DIR="$BASE/knowledge/raw-research/pro-traders"
LOG="/home/yuji/Desktop/Yuji Project/ai-core/logs/research-scrape.log"
SOURCES="$BASE/research/pro-trader-sources.txt"
DATE="$(date -u +%Y-%m-%d)"
OUT_FILE="$OUT_DIR/$DATE.md"
LAST7=$(find "$OUT_DIR" -name '*.md' -mtime -7 -not -name "$DATE.md" 2>/dev/null || true)
mkdir -p "$OUT_DIR" "$(dirname "$LOG")"

log() { echo "[$(date -u +%FT%TZ)] [pro-traders] $*" | tee -a "$LOG" >&2; }
[[ -f "$SOURCES" ]] || { log "ERROR: missing $SOURCES"; exit 1; }

SEEN_URLS=""
[[ -n "$LAST7" ]] && SEEN_URLS=$(grep -hoE 'https?://[^ )]+' $LAST7 2>/dev/null | sort -u || true)

{
  echo "# Pro-trader Blog Scrape — $DATE"
  echo
  echo "**Cadence:** Mon/Wed/Fri   **Sources:** $SOURCES"
  echo
} > "$OUT_FILE"

total_posts=0; total_failed=0; total_dedup=0

extract() {
  # extract <tmp> <is_atom> <i> <field>
  local tmp=$1 atom=$2 idx=$3 field=$4
  if [[ "$atom" == "1" ]]; then
    case "$field" in
      title) xmllint --xpath "string(//*[local-name()='entry'][$idx]/*[local-name()='title'])" "$tmp" 2>/dev/null ;;
      link)  xmllint --xpath "string(//*[local-name()='entry'][$idx]/*[local-name()='link']/@href)" "$tmp" 2>/dev/null ;;
      desc)  xmllint --xpath "string(//*[local-name()='entry'][$idx]/*[local-name()='summary'])" "$tmp" 2>/dev/null ;;
      pub)   xmllint --xpath "string(//*[local-name()='entry'][$idx]/*[local-name()='updated'])" "$tmp" 2>/dev/null | cut -c1-10 ;;
    esac
  else
    case "$field" in
      title) xmllint --xpath "string(//channel/item[$idx]/title)" "$tmp" 2>/dev/null ;;
      link)  xmllint --xpath "string(//channel/item[$idx]/link)" "$tmp" 2>/dev/null ;;
      desc)  xmllint --xpath "string(//channel/item[$idx]/description)" "$tmp" 2>/dev/null ;;
      pub)   xmllint --xpath "string(//channel/item[$idx]/pubDate)" "$tmp" 2>/dev/null | cut -c1-16 ;;
    esac
  fi
}

while IFS='|' read -r name url category; do
  [[ -z "${name:-}" || "${name:0:1}" == "#" ]] && continue
  name="$(echo "$name" | sed 's/^ *//;s/ *$//')"
  url="$(echo "${url:-}" | sed 's/^ *//;s/ *$//')"
  category="$(echo "${category:-uncategorised}" | sed 's/^ *//;s/ *$//')"
  [[ -z "$url" ]] && continue

  log "fetching: $name"
  TMP=$(mktemp)
  if ! curl -fsSL --max-time 20 -A 'tradepractice-research/1.0' "$url" -o "$TMP" 2>>"$LOG"; then
    log "FAIL: $name"
    { echo "## $name ($category)"; echo "- **Source:** $url"; echo "- **Status:** FAILED (fetch error). Skipped."; echo; } >> "$OUT_FILE"
    total_failed=$((total_failed+1)); rm -f "$TMP"; continue
  fi

  item_count=$(xmllint --xpath 'count(//item)' "$TMP" 2>/dev/null || echo 0)
  is_atom=0
  if [[ "$item_count" == "0" ]]; then
    item_count=$(xmllint --xpath 'count(//*[local-name()="entry"])' "$TMP" 2>/dev/null || echo 0)
    is_atom=1
  fi

  if [[ "$item_count" == "0" ]]; then
    log "WARN: $name 0 items"
    { echo "## $name ($category)"; echo "- **Source:** $url"; echo "- **Status:** Fetched but 0 items (malformed/unsupported)."; echo; } >> "$OUT_FILE"
    total_failed=$((total_failed+1)); rm -f "$TMP"; continue
  fi

  cap=$item_count; [[ "$cap" -gt 5 ]] && cap=5

  { echo "## $name ($category)"; echo; echo "- **Feed:** $url"; echo "- **Items returned:** $item_count (showing top $cap)"; echo; } >> "$OUT_FILE"

  for i in $(seq 1 "$cap"); do
    title=$(extract "$TMP" "$is_atom" "$i" title | tr '\n' ' ' | sed 's/  */ /g')
    link=$(extract "$TMP" "$is_atom" "$i" link | tr -d '\n')
    desc=$(extract "$TMP" "$is_atom" "$i" desc | tr '\n' ' ' | sed 's/  */ /g')
    pub=$(extract "$TMP" "$is_atom" "$i" pub)

    desc_clean=$(echo "$desc" | sed 's/<[^>]*>//g; s/&nbsp;/ /g; s/&amp;/\&/g; s/&quot;/"/g; s/&#39;/'\''/g; s/&lt;/</g; s/&gt;/>/g' | cut -c1-500)

    if [[ -n "$SEEN_URLS" && -n "$link" ]] && echo "$SEEN_URLS" | grep -qF "$link"; then
      total_dedup=$((total_dedup+1)); continue
    fi

    { echo "### ${title:-(untitled)}"; echo "- **Date:** ${pub:-unknown}"; echo "- **Link:** ${link:-n/a}"; echo; echo "${desc_clean:-(no description)}"; echo; } >> "$OUT_FILE"
    total_posts=$((total_posts+1))
  done
  rm -f "$TMP"
done < "$SOURCES"

echo "---" >> "$OUT_FILE"
echo "_Totals: $total_posts new posts, $total_failed source failures, $total_dedup duplicates of last 7 days._" >> "$OUT_FILE"

log "wrote $OUT_FILE (posts=$total_posts, failed=$total_failed, dedup=$total_dedup)"
echo "$OUT_FILE"
