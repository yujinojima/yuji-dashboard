#!/usr/bin/env bash
# openclaw-state-aware-allocator-loop.sh — Drive state-aware allocator prototype play via Codex-backed OpenClaw.

set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-20-state-aware-allocator-prototype.md"
SESSION_ID="state-aware-allocator-prototype-2026-05-20"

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
You are Codex implementer for the state-aware-allocator-prototype play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-20-state-aware-allocator-prototype.md

Execute STAGE 1 only: Strategy/prim mapping contract.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/plays/notes/2026-05-20-allocator-readiness-checkpoint.md.
- Read ai-core/plays/notes/2026-05-20-prim-state-performance-summary.md.

Requirements:
- Create ai-core/plays/outputs/allocator/strategy_prim_map.json.
- Create ai-core/plays/notes/2026-05-20-allocator-mapping.md.
- Include at least YujiPivotBreakoutStrategy and YujiSwarmStrategy.
- Link each strategy to prim/proxy, timeframe, candidate state boosters/filters, score-row status, current evidence source, and caveats.
- If score row is missing, mark UNSCORED/TEST. Do not invent final_score.
- Research-only. No network, no secrets, no trading actions.
- Validate JSON.
- Commit exactly: chore(allocator): map strategies to prim proxies

STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-20-state-aware-allocator-prototype.md.

Build ai-core/tradepractice/tools/state_aware_allocator.py.

Requirements:
- Offline CLI only. It must not place trades or change containers.
- Load latest/current market-state labels, prim-state-performance.csv, data/primitive_scores.csv, and strategy_prim_map.json.
- Emit explainable allocator decisions in JSON and markdown.
- Handle missing score rows as UNSCORED/TEST.
- Include allow/boost/down-weight/block/research-only decisions, confidence, state match, low-n caveats, and no-promotion boundary.
- Run python syntax check and --help.
- Commit exactly: feat(allocator): add research-only state gate

STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-20-state-aware-allocator-prototype.md.

Run the allocator tool for current/latest Binance 4h and 1h labels.

Outputs:
- ai-core/plays/outputs/allocator/state-aware-allocator-decisions.json
- ai-core/plays/notes/2026-05-20-state-aware-allocator-report.md

Requirements:
- Report allow/boost/down-weight/block recommendations with reasons and confidence.
- Explicitly research-only/no trade.
- No network, no secrets, no container changes.
- Commit exactly: test(allocator): generate state-aware recommendations

STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-20-state-aware-allocator-prototype.md.

Design, but do not integrate live, a backtest/dry-run gate wrapper for the allocator.

Output:
- ai-core/plays/notes/2026-05-20-allocator-gate-wrapper-design.md

Requirements:
- Conservative integration options.
- Logging requirements.
- Kill-switch fields.
- Approval boundaries before paper/live.
- No live code integration into trading strategy unless clearly research-only and inert.
- Commit exactly: chore(allocator): design gate wrapper integration

STOP after commit. Do not push. Do not start Stage 5.
PROMPT
      ;;
    5) cat <<'PROMPT'
Stage 5 is Claude/OpenClaw's allocator prototype checkpoint, not Codex's. Do not dispatch.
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
