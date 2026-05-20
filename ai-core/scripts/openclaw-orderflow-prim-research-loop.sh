#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-20-orderflow-prim-research.md"
SESSION_ID="orderflow-prim-research-2026-05-20"
cmd="${1:-status}"

current_stage() {
  awk '/^- Stage [0-9]+ — pending/ {match($0, /Stage [0-9]+/); print substr($0, RSTART+6, RLENGTH-6); exit}' "$PLAY"
}

stage_prompt() {
  local n="$1"
  case "$n" in
    1) cat <<'PROMPT'
You are Codex/research implementer for the orderflow-prim-research play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-20-orderflow-prim-research.md

Execute STAGE 1 only: Orderflow primitive taxonomy.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/plays/2026-05-20-orderflow-prim-research.md.
- Read ai-core/plays/notes/2026-05-20-allocator-prototype-checkpoint.md.
- Read ai-core/plays/notes/2026-05-20-replay-pivot-breakout-4h.md if present.

Task:
Research and define major crypto orderflow primitives in implementation-ready terms. Use local reasoning and available docs/files first; web research is allowed for conceptual grounding only. Do not require API keys or paid access.

Output:
- ai-core/plays/notes/2026-05-20-orderflow-prim-taxonomy.md

For each primitive include:
- definition
- required raw data
- feasible source types (local/free/manual/API/paid)
- expected edge / spectacular best-case use
- failure mode
- timeframe fit
- interaction with PivotBreakout and Swarm
- role: confirmation, filter, standalone, exit aid, or scoring modifier

Research-only. No trading, no exchange/API key use, no network backfills, no secrets.
Commit exactly: docs(orderflow): define primitive taxonomy
STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-20-orderflow-prim-research.md.

Create:
- ai-core/plays/outputs/orderflow/orderflow-indicator-interaction-matrix.csv
- ai-core/plays/notes/2026-05-20-orderflow-interaction-matrix.md

Map orderflow primitives against existing market-state labels and strategy families. Include best-case combinations and danger combinations, especially:
- trend_up + normal_vol + rising CVD
- breakout + OI expansion
- pullback + sell-delta exhaustion/absorption
- expansion + funding crowding as danger
- underperform + negative delta as filter

Research-only. Commit exactly: docs(orderflow): map primitive interactions
STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-20-orderflow-prim-research.md.

Create:
- ai-core/plays/notes/2026-05-20-orderflow-data-feasibility.md
- ai-core/plays/outputs/orderflow/orderflow_feature_schema.json

Separate what can be built now from local/free/manual sources vs what needs approved external APIs/paid sources. Define minimal v0 feature schema.
No keys, no backfills. Commit exactly: docs(orderflow): define data feasibility and schema
STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-20-orderflow-prim-research.md.

Create:
- ai-core/plays/notes/2026-05-20-orderflow-scoring-allocator-design.md

Design how orderflow features feed the existing scoring/allocator stack without replacing final_score. Include confirmation/filter/quality multiplier roles and evidence gates before use.
Commit exactly: docs(orderflow): design allocator integration
STOP after commit. Do not push. Do not start Stage 5.
PROMPT
      ;;
    5) echo "Stage 5 is Claude/OpenClaw checkpoint, not Codex." ;;
    *) echo "Unknown stage $n" >&2; return 1 ;;
  esac
}

case "$cmd" in
  status)
    echo "Play: $PLAY"; echo
    awk '/^## Status/{flag=1; next} flag && /^## /{flag=0} flag' "$PLAY"
    next=$(current_stage); echo
    [[ -n "$next" ]] && echo "Next pending stage: $next" || echo "All stages complete (or none pending)."
    ;;
  run)
    n="${2:-$(current_stage)}"
    [[ -z "$n" ]] && { echo "No pending stage."; exit 0; }
    [[ "$n" == "5" ]] && { echo "Stage 5 is Claude/OpenClaw checkpoint — not dispatching."; exit 2; }
    prompt=$(stage_prompt "$n")
    echo "==> Dispatching Stage $n to OpenClaw/Codex (session: $SESSION_ID)"
    openclaw agent --agent main --session-id "$SESSION_ID" --message "$prompt"
    echo "==> Stage $n dispatched. Review commit, then run accept or reject."
    ;;
  accept)
    n=$(current_stage); [[ -z "$n" ]] && { echo "No pending stage to accept."; exit 0; }
    today=$(date +%Y-%m-%d)
    sed -i "s/^- Stage $n — pending/- Stage $n — ✅ accepted by Claude\/OpenClaw on $today/" "$PLAY"
    echo "Stage $n accepted."; "$0" status
    ;;
  reject)
    n=$(current_stage); reason="${2:-no reason given}"
    [[ -z "$n" ]] && { echo "No pending stage to reject."; exit 0; }
    today=$(date +%Y-%m-%d)
    sed -i "s|^- Stage $n — pending|- Stage $n — ❌ needs redo ($today): $reason|" "$PLAY"
    echo "Stage $n rejected: $reason"
    ;;
  *) echo "Usage: $0 {status|run [N]|accept|reject <reason>}" >&2; exit 1 ;;
esac
