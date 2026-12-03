#!/bin/bash
# step-lib.sh — shared helpers for the 7-step pipeline.
# Two-phase write (lock → atomic rename) + reaper sweep + structured logging.
# Sourced by agents/steps/*.sh. Config must already be sourced before this.

# Guard: must be sourced, not executed
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  echo "step-lib.sh must be sourced, not executed" >&2
  exit 2
fi

: "${STATE_DIR:?STATE_DIR must be set by config.sh}"
: "${LOG_FILE:?LOG_FILE must be set by config.sh}"

# ── Logging ──
step_log() {
  # step_log <scope> <level> <msg> [<json_extras>]
  local scope="$1" level="$2" msg="$3" extras="${4:-}"
  local ts
  ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  mkdir -p "$(dirname "$LOG_FILE")"
  if [ -n "$extras" ]; then
    printf '{"ts":"%s","scope":"%s","level":"%s","msg":%s,"extras":%s}\n' \
      "$ts" "$scope" "$level" "$(jq -Rs . <<<"$msg")" "$extras" >>"$LOG_FILE"
  else
    printf '{"ts":"%s","scope":"%s","level":"%s","msg":%s}\n' \
      "$ts" "$scope" "$level" "$(jq -Rs . <<<"$msg")" >>"$LOG_FILE"
  fi
}

# ── Two-phase write ──
# Convention: payload is prepared at <target>.lock; on success, atomic-renamed to <target>.
# A crashed step leaves <target>.lock behind, which the reaper sweeps.

step_lock_path() {
  # step_lock_path <final_target_path> → prints the .lock path
  echo "${1}.lock"
}

step_begin_write() {
  # step_begin_write <final_target_path>
  # Creates the .lock file (empty). Caller writes content to it.
  local target="$1"
  local lock
  lock="$(step_lock_path "$target")"
  mkdir -p "$(dirname "$lock")"
  : >"$lock"
  echo "$lock"
}

step_commit_write() {
  # step_commit_write <final_target_path>
  # Atomic rename .lock → final. Succeeds or fails cleanly.
  local target="$1"
  local lock
  lock="$(step_lock_path "$target")"
  if [ ! -f "$lock" ]; then
    step_log "step-lib" "error" "commit failed: missing lock for $target"
    return 1
  fi
  mv "$lock" "$target"
}

step_abort_write() {
  # step_abort_write <final_target_path>
  # Remove the .lock without promoting. Use on handled failure.
  local target="$1"
  local lock
  lock="$(step_lock_path "$target")"
  [ -f "$lock" ] && rm -f "$lock"
}

# ── Reaper ──
# Sweep orphaned .lock files older than 2× the step's expected runtime.
# Default expected runtime: 300s (5 min). Override per step with STEP_EXPECTED_S.

step_reap() {
  # step_reap <inbox_dir> [<expected_runtime_seconds>]
  local dir="$1"
  local expected="${2:-${STEP_EXPECTED_S:-300}}"
  local threshold=$((expected * 2))

  [ -d "$dir" ] || return 0

  local count=0
  while IFS= read -r lockf; do
    [ -z "$lockf" ] && continue
    local age_s
    age_s=$(($(date +%s) - $(stat -c %Y "$lockf" 2>/dev/null || echo 0)))
    if [ "$age_s" -gt "$threshold" ]; then
      step_log "reaper" "warn" "orphan lock swept" \
        "$(jq -n --arg f "$lockf" --argjson age "$age_s" '{file:$f,age_s:$age}')"
      rm -f "$lockf"
      count=$((count + 1))
    fi
  done < <(find "$dir" -maxdepth 3 -name '*.lock' -type f 2>/dev/null)

  [ "$count" -gt 0 ] && step_log "reaper" "info" "swept $count orphan lock(s) in $dir"
  return 0
}

# ── Claude call wrapper ──
# Runs `claude` with a prompt file + injected payload, enforcing TERSE_RULES.
# Returns claude's stdout; logs invocation.

call_claude() {
  # call_claude <prompt_path> <payload_string> [<model>]
  local prompt_path="$1" payload="$2" model="${3:-sonnet}"

  if [ ! -f "$prompt_path" ]; then
    step_log "claude" "error" "prompt not found: $prompt_path"
    return 2
  fi

  if [ "${DRY:-0}" = "1" ]; then
    step_log "claude" "info" "DRY — stub for $(basename "$prompt_path")"
    # Emit prompt-appropriate stub JSON so downstream steps can parse.
    local pname
    pname="$(basename "$prompt_path")"
    case "$pname" in
      distiller.md)
        echo "$payload" | jq -c '. + {distilled:true, level:"naive", dry_stub:true}'
        ;;
      regime-detector.md)
        local vertical
        vertical="$(echo "$payload" | jq -r '.vertical // "crypto"' 2>/dev/null || echo crypto)"
        jq -nc --arg v "$vertical" '{
          route:"approved", vertical:$v,
          impact:3, confidence:3, ease:3,
          regime_stamp:{expected:"ranging", current:"ranging", match:3},
          dry_stub:true
        }'
        ;;
      polymarket-edge-finder.md)
        jq -nc '{route:"approved", vertical:"polymarket", impact:4, confidence:3, ease:4, dry_stub:true}'
        ;;
      implementer.md)
        jq -nc '{code_path:"DRY/stub.py", config_path:"DRY/stub.json", test_cmd:"true", expected_pass_criteria:"none", dry_stub:true}'
        ;;
      validator.md)
        jq -nc '{verdict:"approved", walk_forward_sharpe:1.4, mc_pass_rate:0.88, max_dd:0.18, trades:42, kill_switch:"DRY: never auto-activate", dry_stub:true}'
        ;;
      *)
        jq -nc --arg p "$pname" '{prompt:$p, output:"DRY_RUN_OUTPUT", dry_stub:true}'
        ;;
    esac
    return 0
  fi

  local prompt_body
  prompt_body="$(cat "$prompt_path")"
  # Build the full prompt via printf to avoid heredoc quirks (the literal triple-backtick in
  # the "no code fences" rule gets parsed as command substitution inside an unquoted heredoc).
  local fence_rule="IMPORTANT: You have no tools available. You CANNOT read or write files. The orchestration layer will inline any source content you need into the payload below. Return ONLY a raw JSON object on stdout — no markdown code fences, no prose before or after, no triple-backtick blocks. Start with { and end with }."
  local full_prompt
  full_prompt="$(printf '%s\n\n%s\n\n%s\n\n---\n\n## Payload\n\n%s\n' \
    "$TERSE_RULES" "$fence_rule" "$prompt_body" "$payload")"

  step_log "claude" "info" "invoking $model via $(basename "$prompt_path")"
  local envelope result is_error
  envelope="$("$CLAUDE_BIN" -p \
    --tools "" \
    --output-format json \
    --exclude-dynamic-system-prompt-sections \
    --model "$model" \
    "$full_prompt" 2>>"$LOG_FILE")"
  if [ -z "$envelope" ]; then
    step_log "claude" "error" "empty envelope from CLI"
    return 1
  fi
  is_error="$(echo "$envelope" | jq -r '.is_error // false' 2>/dev/null)"
  if [ "$is_error" = "true" ]; then
    step_log "claude" "error" "CLI reported is_error" "$(echo "$envelope" | jq -c '{subtype,result,api_error_status}')"
    return 1
  fi
  result="$(echo "$envelope" | jq -r '.result // ""' 2>/dev/null)"
  if [ -z "$result" ]; then
    step_log "claude" "error" "empty .result in envelope"
    return 1
  fi
  # Defensively strip markdown fences if the model ignored the "no fences" rule.
  result="$(printf '%s' "$result" | sed -E 's/^[[:space:]]*```[a-zA-Z]*[[:space:]]*//; s/```[[:space:]]*$//' | awk '
    BEGIN{in_block=0}
    /^```/ { in_block=!in_block; next }
    { print }
  ')"
  echo "$result"
}

# ── Retry wrapper ──
# step_retry <max_attempts> <backoff_base_s> <cmd...>
step_retry() {
  local max="$1" base="$2"; shift 2
  local attempt=1 rc=0
  while [ "$attempt" -le "$max" ]; do
    "$@"
    rc=$?
    if [ "$rc" -eq 0 ]; then return 0; fi
    step_log "retry" "warn" "attempt $attempt/$max failed (rc=$rc), backing off"
    sleep $((base * attempt))
    attempt=$((attempt + 1))
  done
  return "$rc"
}

# Export helpers so they're callable inside `bash -c` subshells invoked by step_retry.
export -f step_log step_lock_path step_begin_write step_commit_write step_abort_write \
          step_reap call_claude step_retry
