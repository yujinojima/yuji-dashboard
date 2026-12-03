#!/usr/bin/env bash
# generate-images.sh — generate product & scene images for a Verandah Goods prototype.
#
# Usage:
#   FAL_KEY=sk-... ./generate-images.sh                 # fal.ai Nano Banana (default)
#   PROVIDER=openai OPENAI_API_KEY=sk-... ./generate-images.sh
#   PROVIDER=replicate REPLICATE_API_TOKEN=r8_... ./generate-images.sh
#
# Reads prompts from ./prompts.json, writes to the filenames listed in each prompt.
# Skips prompts whose output file already exists unless FORCE=1.
#
# Replication note: this script is portable — drop into any future store's
# prototype/ directory alongside prompts.json (edited for that brand) and run.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROMPTS="${HERE}/prompts.json"
PROVIDER="${PROVIDER:-fal}"
FORCE="${FORCE:-0}"

if [[ ! -f "$PROMPTS" ]]; then
  echo "error: prompts.json not found at $PROMPTS" >&2
  exit 1
fi
if ! command -v jq >/dev/null; then
  echo "error: jq is required. Install with: sudo apt install jq" >&2
  exit 1
fi
if ! command -v curl >/dev/null; then
  echo "error: curl is required" >&2
  exit 1
fi

# ---- provider check ----
case "$PROVIDER" in
  fal)
    : "${FAL_KEY:?set FAL_KEY=sk-...  (get one at https://fal.ai/dashboard/keys)}"
    ;;
  openai)
    : "${OPENAI_API_KEY:?set OPENAI_API_KEY=sk-...}"
    ;;
  replicate)
    : "${REPLICATE_API_TOKEN:?set REPLICATE_API_TOKEN=r8_...}"
    ;;
  *)
    echo "unknown PROVIDER: $PROVIDER (use fal | openai | replicate)" >&2
    exit 1
    ;;
esac

gen_fal() {
  # fal-ai Nano Banana (fast text-to-image)
  local prompt="$1" negative="$2" aspect="$3" out="$4"
  local ar_w=1 ar_h=1
  case "$aspect" in
    "4:5") ar_w=4; ar_h=5 ;;
    "1:1") ar_w=1; ar_h=1 ;;
    "16:9") ar_w=16; ar_h=9 ;;
  esac
  local body
  body=$(jq -n \
    --arg p "$prompt" \
    --arg n "$negative" \
    --argjson w "$ar_w" --argjson h "$ar_h" \
    '{prompt:$p, negative_prompt:$n, image_size:{width:($w*256), height:($h*256)}, num_inference_steps:28, guidance_scale:7.5}')

  local submit
  submit=$(curl -sS -X POST "https://fal.run/fal-ai/nano-banana" \
    -H "Authorization: Key ${FAL_KEY}" \
    -H "Content-Type: application/json" \
    -d "$body")

  local url
  url=$(echo "$submit" | jq -r '.images[0].url // .image.url // empty')
  if [[ -z "$url" ]]; then
    echo "fal response did not include image URL: $submit" >&2
    return 1
  fi
  curl -sSL "$url" -o "$out"
}

gen_openai() {
  # OpenAI gpt-image-1 / dall-e-3
  local prompt="$1" negative="$2" aspect="$3" out="$4"
  # OpenAI doesn't take a negative prompt directly — fold into main prompt.
  local full="${prompt}. Avoid: ${negative}."
  local size
  case "$aspect" in
    "4:5") size="1024x1536" ;;
    "1:1") size="1024x1024" ;;
    *)     size="1024x1024" ;;
  esac
  local body
  body=$(jq -n --arg p "$full" --arg s "$size" \
    '{model:"gpt-image-1", prompt:$p, n:1, size:$s, response_format:"url"}')

  local resp
  resp=$(curl -sS -X POST "https://api.openai.com/v1/images/generations" \
    -H "Authorization: Bearer ${OPENAI_API_KEY}" \
    -H "Content-Type: application/json" \
    -d "$body")

  local url
  url=$(echo "$resp" | jq -r '.data[0].url // empty')
  if [[ -z "$url" ]]; then
    echo "openai response did not include image URL: $resp" >&2
    return 1
  fi
  curl -sSL "$url" -o "$out"
}

gen_replicate() {
  # Replicate — SDXL / Flux-schnell (fast, cheap)
  local prompt="$1" negative="$2" aspect="$3" out="$4"
  local ar="1:1"
  [[ "$aspect" == "4:5" ]] && ar="4:5"
  local body
  body=$(jq -n \
    --arg p "$prompt" \
    --arg n "$negative" \
    --arg a "$ar" \
    '{input:{prompt:$p, negative_prompt:$n, aspect_ratio:$a, num_inference_steps:4, output_format:"jpg", output_quality:90}}')

  local create
  create=$(curl -sS -X POST \
    "https://api.replicate.com/v1/models/black-forest-labs/flux-schnell/predictions" \
    -H "Authorization: Bearer ${REPLICATE_API_TOKEN}" \
    -H "Content-Type: application/json" \
    -H "Prefer: wait" \
    -d "$body")

  local url
  url=$(echo "$create" | jq -r '.output[0] // empty')
  if [[ -z "$url" ]]; then
    echo "replicate response did not include image URL: $create" >&2
    return 1
  fi
  curl -sSL "$url" -o "$out"
}

# ---- main loop ----
style_anchor=$(jq -r '.brand_style_anchor' "$PROMPTS")
total=$(jq '.images | length' "$PROMPTS")
echo "verandah goods image pipeline — provider=$PROVIDER, $total prompts"

count=0
for i in $(seq 0 $((total-1))); do
  id=$(jq -r ".images[$i].id" "$PROMPTS")
  aspect=$(jq -r ".images[$i].aspect" "$PROMPTS")
  prompt=$(jq -r ".images[$i].prompt" "$PROMPTS")
  negative=$(jq -r ".images[$i].negative" "$PROMPTS")
  fname=$(jq -r ".images[$i].filename" "$PROMPTS")
  out="${HERE}/${fname}"
  mkdir -p "$(dirname "$out")"

  if [[ -f "$out" && "$FORCE" != "1" ]]; then
    echo "  [skip] $id  (exists: $fname)"
    continue
  fi

  full_prompt="${style_anchor} ${prompt}"
  echo "  [${PROVIDER}] $id  →  $fname"
  case "$PROVIDER" in
    fal)       gen_fal       "$full_prompt" "$negative" "$aspect" "$out" ;;
    openai)    gen_openai    "$full_prompt" "$negative" "$aspect" "$out" ;;
    replicate) gen_replicate "$full_prompt" "$negative" "$aspect" "$out" ;;
  esac
  count=$((count+1))
  sleep 1  # light rate-limit buffer
done

echo "done. $count new image(s) generated."
echo "review each against brand rules before committing: no AI humans unless labelled; no studio white; no medical framing."
