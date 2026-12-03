#!/bin/bash
# scout-loop.sh — Project Millionaire research ralph loop
# Runs the 3 scrapers, then posts one pointer per new scrape to state/inbox/scout/raw/
# Idempotent: skips sources already fetched today.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.sh"

DATE="$(date -u +%Y-%m-%d)"
CYCLE_ID="${CYCLE_ID:-$(date -u +%Y%m%dT%H%M%SZ)}"
mkdir -p "$SCOUT_RAW" "$SCOUT_DONE" "$(dirname "$LOG_FILE")"

log() {
  printf '{"ts":"%s","cycle":"%s","scope":"scout-loop","msg":%s}\n' \
    "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$CYCLE_ID" "$(jq -Rs . <<<"$1")" \
    >>"$LOG_FILE"
}

run_scraper() {
  local name="$1" script="$2" category="$3"
  local out_dir="$KNOWLEDGE_DIR/raw-research/$category"
  local out_file="$out_dir/$DATE.md"
  local pointer="$SCOUT_RAW/${DATE}-${name}.json"
  local done_marker="$SCOUT_DONE/${DATE}-${name}.json"

  # If we've already emitted a pointer today (either still in raw/ or moved to done/), skip.
  if [ -f "$pointer" ] || [ -f "$done_marker" ]; then
    log "skip $name — pointer already emitted today"
    return 0
  fi

  # Scrape only if the scrape file doesn't already exist today.
  if [ ! -f "$out_file" ]; then
    log "run $name"
    if ! bash "$script"; then
      log "fail $name (exit $?)"
      return 1
    fi
    log "done $name → $out_file"
  else
    log "reuse existing scrape $out_file"
  fi

  # Emit pointer from the scrape file (whether fresh or existing).
  cat >"$pointer" <<EOF
{
  "id": "${DATE}-${name}",
  "source": "$name",
  "category": "$category",
  "scrape_file": "$out_file",
  "date_scraped": "$DATE",
  "cycle_id": "$CYCLE_ID",
  "status": "pending-distillation"
}
EOF
  log "pointer $pointer"
}

main() {
  log "scout-loop start cycle=$CYCLE_ID"

  run_scraper "pro-traders" "$MILLIONAIRE_DIR/research/scrape-pro-traders.sh" "pro-traders"
  run_scraper "github-strategies" "$MILLIONAIRE_DIR/research/scrape-github-strategies.sh" "github"
  run_scraper "academic" "$MILLIONAIRE_DIR/research/scrape-academic.sh" "academic"

  local pointer_count
  pointer_count=$(find "$SCOUT_RAW" -name "${DATE}-*.json" -type f 2>/dev/null | wc -l)
  log "scout-loop end pointers_today=$pointer_count"
  echo "scout-loop: $pointer_count pointer(s) in $SCOUT_RAW"
}

main "$@"
