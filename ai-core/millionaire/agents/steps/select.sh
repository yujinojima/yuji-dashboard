#!/bin/bash
# Step [4] — select.sh (selection gate)
# In:  state/inbox/conductor/approved/*.json
# Out: state/inbox/implementer/selection.json  ({ selected: [ {...}, ... ] })
# ICE formula: Impact × Confidence × Ease × moat_multiplier
#   moat(polymarket) = MOAT_POLYMARKET  (default 1.75)
#   moat(crypto)     = MOAT_CRYPTO      (default 1.0)
#   moat(equities)   = MOAT_EQUITIES    (default 1.0)
#   moat(<other>)    = 1.0
# Picks TOP-1 per vertical (across all verticals present in the approved pool).

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../config.sh"
source "$SCRIPT_DIR/../../lib/step-lib.sh"

STEP_EXPECTED_S=60
SCOPE="select"
MOAT_CRYPTO="${MOAT_CRYPTO:-1.0}"
MOAT_POLYMARKET="${MOAT_POLYMARKET:-1.75}"
MOAT_EQUITIES="${MOAT_EQUITIES:-1.0}"

step_log "$SCOPE" "info" "begin"
step_reap "$(dirname "$IMPLEMENTER_SELECTION")"

# Collect approved candidates into a single JSON array with ICE scores.
# Each approved file is expected to have: impact, confidence, ease, vertical.
candidates_json="$(
  find "$CONDUCTOR_APPROVED" -maxdepth 1 -name '*.json' -type f 2>/dev/null \
    | while read -r f; do
        jq -c --arg file "$f" \
             --argjson mc "$MOAT_CRYPTO" \
             --argjson mp "$MOAT_POLYMARKET" \
             --argjson me "$MOAT_EQUITIES" '
          . as $d
          | ($d.impact // 0) as $i
          | ($d.confidence // 0) as $c
          | ($d.ease // 0) as $e
          | ($d.vertical // "unknown") as $v
          | ( if   $v == "polymarket" then $mp
              elif $v == "crypto"     then $mc
              elif $v == "equities"   then $me
              else 1.0 end ) as $moat
          | {
              file: $file,
              id: ($d.full_id // $d.id // ($file | split("/") | last | rtrimstr(".json"))),
              vertical: $v,
              impact: $i, confidence: $c, ease: $e,
              moat: $moat,
              ice: (($i * $c * $e) * $moat),
              payload: $d
            }' "$f"
      done | jq -cs '.'
)"

candidate_count="$(echo "$candidates_json" | jq 'length')"
if [ "$candidate_count" -eq 0 ]; then
  step_log "$SCOPE" "warn" "no approved candidates — no selection emitted"
  echo "select: no candidates"
  exit 0
fi

# Group by vertical, pick top-1 per vertical by ICE.
selection_json="$(
  echo "$candidates_json" | jq -c '
    group_by(.vertical)
    | map(sort_by(-.ice) | .[0])
    | {
        selected: map({id, vertical, ice, moat, impact, confidence, ease, payload}),
        total_candidates: length,
        selected_at: (now | todate),
        formula: "ICE = Impact × Confidence × Ease × moat_multiplier"
      }
  '
)"

lock="$(step_begin_write "$IMPLEMENTER_SELECTION")"
printf '%s\n' "$selection_json" >"$lock"
step_commit_write "$IMPLEMENTER_SELECTION"

summary="$(echo "$selection_json" | jq -r '.selected | map("\(.vertical)=\(.id)(ice=\(.ice))") | join(" ")')"
step_log "$SCOPE" "info" "picked $summary"
echo "select: $summary"
