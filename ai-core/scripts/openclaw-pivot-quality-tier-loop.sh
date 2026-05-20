#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md"
SESSION_ID="pivot-quality-tier-observation-2026-05-21"
cmd="${1:-status}"

current_stage() {
  awk '/^- Stage [0-9]+ — pending/ {match($0, /Stage [0-9]+/); print substr($0, RSTART+6, RLENGTH-6); exit}' "$PLAY"
}

stage_prompt() {
  local n="$1"
  case "$n" in
    1) cat <<'PROMPT'
You are Codex implementer for the pivot-breakout-quality-tier-observation play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md

Execute STAGE 1 only: Define quality-tier contract.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md.
- Read ai-core/plays/notes/2026-05-20-pivot-gate-checkpoint.md.
- Read ai-core/plays/notes/2026-05-20-pivot-gate-variant-results.md.
- Read ai-core/plays/notes/2026-05-20-local-orderflow-proxy-checkpoint.md.

Task:
Define exact deterministic non-blocking quality-tier rules from state allocator decision and local proxy confirmation/danger fields.

Output:
- ai-core/plays/notes/2026-05-21-pivot-quality-tier-contract.md

Acceptance:
- Defines A+, A, B, C, D tiers.
- Includes formula, reason codes, tie-breakers, caveats, and examples.
- Explicitly non-blocking/research-only/no paper-live.
- Preserves final_score boundary and local-proxy caveats.

Commit exactly: docs(observation): define pivot quality tiers
STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md.

Build:
- ai-core/tradepractice/tools/pivot_quality_tiers.py

Requirements:
- Offline CLI.
- Join PivotBreakout replay trades with state/proxy artifacts and assign quality tiers from Stage 1.
- Output CSV/JSON/markdown paths via args.
- No network/API/secrets/trading/container changes.
- Run python3 -m py_compile and --help.

Commit exactly: feat(observation): add pivot quality tier tool
STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md.

Run the tier tool over PivotBreakout historical trades/replay artifacts.

Outputs:
- ai-core/plays/outputs/observation/pivot-quality-tier-history.csv
- ai-core/plays/notes/2026-05-21-pivot-quality-tier-history.md

Acceptance:
- Compares A+/A/B/C/D by trade count, profit, PF proxy, win rate, drawdown proxy, winner retention, monthly distribution.
- Explicitly research-only and non-blocking.

Commit exactly: test(observation): report pivot quality tiers
STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md.

Produce a research-only TradingView/live observation template/report for BTC/ETH/SOL 4h using latest state/proxy context.

Outputs:
- ai-core/plays/outputs/observation/pivot-live-observation-template.json
- ai-core/plays/notes/2026-05-21-pivot-live-observation-format.md

Acceptance:
- Shows how current TradingView/manual observations map into quality tiers.
- No trade/paper launch.
- Includes exact fields to log and approval boundary.

Commit exactly: docs(observation): define pivot live observation format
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
