#!/bin/bash
# Step [2] — distill.sh
# In:  state/inbox/scout/raw/*.json
# Out: state/inbox/regime-detector/pending/<prim-id>.json  (ONE pointer per prim, not per source)
#      knowledge/<vertical>/prims/<level>/<prim-id>.md     (prim body persisted)
# Done: moves processed raw to scout/done/
# Retry: 2 attempts, 10s backoff (claude transient failures).

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config.sh"
source "$SCRIPT_DIR/../../lib/step-lib.sh"

STEP_EXPECTED_S=180
SCOPE="distill"

step_log "$SCOPE" "info" "begin"
step_reap "$REGIME_PENDING"

# Process one distillation response: split .prims[] into per-prim pointers +
# persist each prim's .markdown body. Returns count of prims emitted.
process_response() {
  local response="$1" src_id="$2"
  local emitted=0

  # Must be valid JSON with .prims array
  if ! echo "$response" | jq -e '.prims' >/dev/null 2>&1; then
    step_log "$SCOPE" "error" "$src_id: response missing .prims array"
    return 0
  fi

  local verdict
  verdict="$(echo "$response" | jq -r '.verdict // "rejected"')"
  step_log "$SCOPE" "info" "$src_id verdict=$verdict prim_count=$(echo "$response" | jq '.prims | length')"

  # Iterate prims
  local prims_json
  prims_json="$(echo "$response" | jq -c '.prims[]?')"
  while IFS= read -r prim; do
    [ -z "$prim" ] && continue

    local prim_id vertical level markdown
    prim_id="$(echo "$prim" | jq -r '.id // empty')"
    vertical="$(echo "$prim" | jq -r '.vertical // "crypto"')"
    level="$(echo "$prim" | jq -r '.sophistication // "naive"')"
    markdown="$(echo "$prim" | jq -r '.markdown // ""')"

    if [ -z "$prim_id" ]; then
      step_log "$SCOPE" "warn" "$src_id: prim without id skipped"
      continue
    fi

    # Namespace with source to avoid collisions across scrapes
    local full_id="${src_id}--${prim_id}"

    # Persist markdown body
    if [ -n "$markdown" ]; then
      local prim_dir="$KNOWLEDGE_DIR/$vertical/prims/$level"
      mkdir -p "$prim_dir"
      printf '%s\n' "$markdown" >"$prim_dir/${prim_id}.md"
      step_log "$SCOPE" "info" "wrote prim body $prim_dir/${prim_id}.md"
    fi

    # Emit per-prim pointer for regime-stamp
    local pointer="$REGIME_PENDING/${full_id}.json"
    local pointer_content
    pointer_content="$(echo "$prim" | jq -c --arg sid "$src_id" --arg fid "$full_id" \
      '. + {source_id: $sid, full_id: $fid, distilled_at: (now | todate)}')"
    local lock
    lock="$(step_begin_write "$pointer")"
    printf '%s\n' "$pointer_content" >"$lock"
    step_commit_write "$pointer"
    emitted=$((emitted + 1))
    step_log "$SCOPE" "info" "pointer $pointer"
  done <<<"$prims_json"

  echo "$emitted"
}

# Iterate scout raws
processed=0 failed=0 total_prims=0
shopt -s nullglob
for raw in "$SCOUT_RAW"/*.json; do
  [ -f "$raw" ] || continue
  src_id="$(basename "$raw" .json)"

  step_log "$SCOPE" "info" "distilling $src_id"
  scrape_file="$(jq -r '.scrape_file // ""' "$raw")"
  if [ -n "$scrape_file" ] && [ -f "$scrape_file" ]; then
    payload="$(jq --rawfile c "$scrape_file" '. + {content: $c}' "$raw")"
  else
    step_log "$SCOPE" "warn" "$src_id has no readable scrape_file ($scrape_file)"
    payload="$(cat "$raw")"
  fi

  attempt=1 response=""
  while [ "$attempt" -le 2 ]; do
    response="$(call_claude "$MILLIONAIRE_DIR/prompts/distiller.md" "$payload" "$MODEL_DISTILLER" 2>>"$LOG_FILE")" && break
    step_log "$SCOPE" "warn" "attempt $attempt/2 failed for $src_id"
    sleep $((attempt * 10))
    attempt=$((attempt + 1))
    response=""
  done

  if [ -n "$response" ]; then
    n="$(process_response "$response" "$src_id")"
    total_prims=$((total_prims + n))
    mv "$raw" "$SCOUT_DONE/"
    processed=$((processed + 1))
    step_log "$SCOPE" "info" "committed $src_id (prims=$n)"
  else
    step_log "$SCOPE" "error" "distill failed for $src_id"
    failed=$((failed + 1))
  fi
done
shopt -u nullglob

step_log "$SCOPE" "info" "end sources=$processed failed=$failed prims_emitted=$total_prims"
echo "distill: sources=$processed failed=$failed prims=$total_prims"
exit $([ "$failed" -eq 0 ] && echo 0 || echo 1)
