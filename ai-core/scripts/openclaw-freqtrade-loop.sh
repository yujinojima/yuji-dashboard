#!/usr/bin/env bash
# openclaw-freqtrade-loop.sh — Drive the freqtrade+MCP play via OpenClaw's main (Codex-backed) agent.
#
# Usage:
#   ./openclaw-freqtrade-loop.sh status              # show stage state
#   ./openclaw-freqtrade-loop.sh run                 # dispatch the next pending stage to OpenClaw
#   ./openclaw-freqtrade-loop.sh run <N>             # dispatch a specific stage (1-6)
#   ./openclaw-freqtrade-loop.sh accept              # mark current stage accepted, advance pointer
#   ./openclaw-freqtrade-loop.sh reject "<reason>"   # mark stage as needs-redo with a reason
#   ./openclaw-freqtrade-loop.sh open                # open the play file in $EDITOR
#
# This script never pushes to git and never auto-advances past a checkpoint.
# It assumes:
#   - openclaw CLI installed and the "main" agent is Codex-backed
#   - You will run `openclaw agent` synchronously; for long runs use --local
#   - The play file lives at $PLAY

set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-19-freqtrade-mcp-loop.md"
NOTES_DIR="$WORKSPACE/ai-core/plays/notes"
SESSION_ID="freqtrade-mcp-loop-2026-05-19"

if [[ ! -f "$PLAY" ]]; then
  echo "Play file missing: $PLAY" >&2
  exit 1
fi

if ! command -v openclaw >/dev/null 2>&1; then
  echo "openclaw CLI not on PATH" >&2
  exit 1
fi

cmd="${1:-status}"

current_stage() {
  # Returns the lowest stage number whose status is "pending".
  awk '
    /^- Stage [0-9]+ — pending/ {
      match($0, /Stage [0-9]+/);
      n = substr($0, RSTART + 6, RLENGTH - 6);
      print n;
      exit
    }
  ' "$PLAY"
}

stage_prompt() {
  local n="$1"
  case "$n" in
    1) cat <<'PROMPT'
You are working as the Codex implementer on the freqtrade+MCP play.

Workspace: /home/yuji/Desktop/YujiProject
Plan: ai-core/plays/2026-05-19-freqtrade-mcp-loop.md

Execute STAGE 1 only:
- Run a single backtest with --export trades for YujiFluidStrategy and YujiSmartMoneyStrategy
- Identify why entry/exit signals never fire (threshold? indicator math? data shape?)
- Write findings to ai-core/plays/notes/2026-05-19-stage1-diagnosis.md (one paragraph per strategy)
- Commit with: chore(freqtrade): diagnose placeholder strategy signal silence

STOP after the commit. Do not push. Do not advance to Stage 2.
If you hit a decision you cannot make, append to ai-core/plays/notes/questions.md and stop.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-19-freqtrade-mcp-loop.md.

- Create ai-core/tradepractice/tools/capture_morning_brief.sh that calls the TradingView MCP `morning_brief` tool
- Parse output and write ai-core/tradepractice/briefs/2026-05-19.md with: chart symbol, bias, key levels, invalidation level, suggested timeframe
- Run the script once to produce today's brief
- Commit: feat(tradepractice): capture daily morning brief from TradingView MCP

STOP after the commit. Do not push.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only.

Read ai-core/tradepractice/briefs/2026-05-19.md and pick ONE bias.
Add a single strategy class Yuji<BiasName>Strategy to freqtrade/user_data/strategies/YujiResearchStrategies.py that encodes only that bias.
Stop loss + take profit derived from the brief's invalidation level.
Register the primitive in ai-core/tradepractice/tools/prim_registry.json with status "hypothesis".
Smoke-backtest must produce ≥1 trade on the 2026-03-20 → 2026-04-01 window.
Commit: feat(strategies): add <BiasName> hypothesis from 2026-05-19 brief

STOP after the commit.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only.

Run ai-core/tradepractice/tools/walk_forward.sh <BiasName> over the historical window.
Append the row to walk_forward_results.csv.
Write a numeric summary into ai-core/tradepractice/briefs/2026-05-19.md under a "## Walk-forward results" section, listing all six gate criteria.
Commit: test(walk-forward): run <BiasName> over historical window

STOP after the commit. Do NOT decide pass/fail — that's Claude's job in Stage 5.
PROMPT
      ;;
    5) cat <<'PROMPT'
Stage 5 is Claude's gate decision, not Codex's. This message should not be dispatched.
PROMPT
      ;;
    6) cat <<'PROMPT'
Execute STAGE 6 only (conditional — only run if Claude marked Stage 5 as PASS).

Update freqtrade/user_data/config-challenger-a.json to point at the new strategy class.
Restart the challenger-a container.
Run ai-core/tradepractice/tools/freqtrade_mcp_health.sh and confirm all three lines return OK.
Commit: feat(freqtrade): swap challenger-a to <BiasName>

STOP after the commit.
PROMPT
      ;;
    *)
      echo "Unknown stage: $n" >&2
      return 1
      ;;
  esac
}

case "$cmd" in
  status)
    echo "Play: $PLAY"
    echo
    awk '/^## Status/{flag=1; next} flag && /^## /{flag=0} flag' "$PLAY"
    next=$(current_stage)
    echo
    if [[ -n "$next" ]]; then
      echo "Next pending stage: $next"
    else
      echo "All stages complete (or none pending)."
    fi
    ;;

  run)
    n="${2:-$(current_stage)}"
    if [[ -z "$n" ]]; then
      echo "No pending stage." >&2
      exit 0
    fi
    if [[ "$n" == "5" ]]; then
      echo "Stage 5 is the Claude gate decision — not for Codex. Run this manually." >&2
      exit 2
    fi
    prompt=$(stage_prompt "$n")
    echo "==> Dispatching Stage $n to OpenClaw (session: $SESSION_ID)"
    echo "----- prompt -----"
    echo "$prompt"
    echo "------------------"
    openclaw agent \
      --agent main \
      --session-id "$SESSION_ID" \
      --message "$prompt"
    echo
    echo "==> Stage $n dispatched. When Codex finishes and you've reviewed the commit:"
    echo "    $0 accept     # to mark Stage $n accepted and advance"
    echo "    $0 reject \"<reason>\"   # if it needs redo"
    ;;

  accept)
    n=$(current_stage)
    if [[ -z "$n" ]]; then
      echo "No pending stage to accept." >&2
      exit 0
    fi
    today=$(date +%Y-%m-%d)
    sed -i "s/^- Stage $n — pending/- Stage $n — ✅ accepted by Claude on $today/" "$PLAY"
    echo "Stage $n marked accepted on $today."
    "$0" status
    ;;

  reject)
    n=$(current_stage)
    reason="${2:-no reason given}"
    if [[ -z "$n" ]]; then
      echo "No pending stage to reject." >&2
      exit 0
    fi
    today=$(date +%Y-%m-%d)
    sed -i "s|^- Stage $n — pending|- Stage $n — ❌ needs redo ($today): $reason|" "$PLAY"
    echo "Stage $n flagged needs-redo: $reason"
    ;;

  open)
    "${EDITOR:-vi}" "$PLAY"
    ;;

  *)
    grep -E '^#' "$0" | sed 's/^# \{0,1\}//' | head -20
    exit 1
    ;;
esac
