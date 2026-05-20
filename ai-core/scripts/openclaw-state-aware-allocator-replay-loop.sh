#!/usr/bin/env bash
# openclaw-state-aware-allocator-replay-loop.sh — Drive historical allocator replay play via Codex-backed OpenClaw.

set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-20-state-aware-allocator-replay.md"
SESSION_ID="state-aware-allocator-replay-2026-05-20"

if [[ ! -f "$PLAY" ]]; then
  echo "Play file missing: $PLAY" >&2
  exit 1
fi

cmd="${1:-status}"

current_stage() {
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
You are Codex implementer for the state-aware-allocator-replay play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-20-state-aware-allocator-replay.md

Execute STAGE 1 only: Replay data inventory and schema.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/plays/notes/2026-05-20-allocator-prototype-checkpoint.md.
- Read ai-core/plays/notes/2026-05-20-state-aware-allocator-report.md.
- Read ai-core/plays/outputs/allocator/strategy_prim_map.json.

Requirements:
- Inventory local exported trade files / backtest result files usable for YujiPivotBreakoutStrategy 4h and YujiSwarmStrategy 1h.
- Inventory available historical market-state label files for 4h and 1h.
- Define replay schema for per-trade allocator decisions.
- Document timestamp alignment method, pair/timeframe assumptions, and blockers.
- Output: ai-core/plays/notes/2026-05-20-allocator-replay-inventory.md
- Research-only. No network, no secrets, no trading actions, no container changes.
- Commit exactly: chore(allocator): inventory replay inputs

STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-20-state-aware-allocator-replay.md.

Build ai-core/tradepractice/tools/state_aware_allocator_replay.py.

Requirements:
- Offline research-only CLI.
- Load exported trade data/backtest artifacts, historical market-state labels, strategy_prim_map.json, prim-state-performance.csv, and data/primitive_scores.csv.
- Join each trade open timestamp to the nearest non-future state label for its pair/timeframe.
- Emit per-trade CSV and JSON with allocator replay fields: allocator_replay_decision, would_have_blocked, would_have_down_weighted, boost_match_count, filter_match_count, confidence, state labels, actual profit/outcome.
- No trading actions, no exchange calls, no network, no container changes.
- Run python syntax check and --help.
- Commit exactly: feat(allocator): add historical replay tool

STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-20-state-aware-allocator-replay.md.

Run historical replay for available YujiPivotBreakoutStrategy 4h exported trades.

Outputs:
- ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv
- ai-core/plays/notes/2026-05-20-replay-pivot-breakout-4h.md

Requirements:
- Compare baseline all trades vs allocator-allowed vs allocator-blocked/down-weighted groups.
- Include profit, win rate, profit factor proxy, trade count, winner retention, and drawdown proxy if available/derivable.
- Explicitly research-only/no trade.
- Commit exactly: test(allocator): replay pivot breakout state gate

STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-20-state-aware-allocator-replay.md.

Run historical replay for available YujiSwarmStrategy 1h exported trades.

Outputs:
- ai-core/plays/outputs/allocator/replay-swarm-1h.csv
- ai-core/plays/notes/2026-05-20-replay-swarm-1h.md

Requirements:
- Compare baseline all trades vs allocator-allowed vs allocator-blocked/down-weighted groups.
- Include low-n and single-window limitations.
- Explicitly research-only/no trade.
- Commit exactly: test(allocator): replay swarm state gate

STOP after commit. Do not push. Do not start Stage 5.
PROMPT
      ;;
    5) cat <<'PROMPT'
Stage 5 is Claude/OpenClaw's replay checkpoint, not Codex's. Do not dispatch.
PROMPT
      ;;
    *) echo "Unknown stage: $n" >&2; return 1 ;;
  esac
}

case "$cmd" in
  status)
    echo "Play: $PLAY"
    echo
    awk '/^## Status/{flag=1; next} flag && /^## /{flag=0} flag' "$PLAY"
    next=$(current_stage)
    echo
    if [[ -n "$next" ]]; then echo "Next pending stage: $next"; else echo "All stages complete (or none pending)."; fi
    ;;
  run)
    n="${2:-$(current_stage)}"
    if [[ -z "$n" ]]; then echo "No pending stage." >&2; exit 0; fi
    if [[ "$n" == "5" ]]; then echo "Stage 5 is a Claude/OpenClaw checkpoint — not for Codex." >&2; exit 2; fi
    prompt=$(stage_prompt "$n")
    echo "==> Dispatching Stage $n to OpenClaw/Codex (session: $SESSION_ID)"
    openclaw agent --agent main --session-id "$SESSION_ID" --message "$prompt"
    echo "==> Stage $n dispatched. Review commit, then run accept or reject."
    ;;
  accept)
    n=$(current_stage)
    if [[ -z "$n" ]]; then echo "No pending stage to accept." >&2; exit 0; fi
    today=$(date +%Y-%m-%d)
    sed -i "s/^- Stage $n — pending/- Stage $n — ✅ accepted by Claude\/OpenClaw on $today/" "$PLAY"
    echo "Stage $n accepted."
    "$0" status
    ;;
  reject)
    n=$(current_stage)
    reason="${2:-no reason given}"
    if [[ -z "$n" ]]; then echo "No pending stage to reject." >&2; exit 0; fi
    today=$(date +%Y-%m-%d)
    sed -i "s|^- Stage $n — pending|- Stage $n — ❌ needs redo ($today): $reason|" "$PLAY"
    echo "Stage $n rejected: $reason"
    ;;
  open)
    "${EDITOR:-vi}" "$PLAY"
    ;;
  *)
    echo "Usage: $0 {status|run [N]|accept|reject <reason>|open}" >&2
    exit 1
    ;;
esac
