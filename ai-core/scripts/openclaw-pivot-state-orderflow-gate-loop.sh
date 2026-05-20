#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md"
SESSION_ID="pivot-state-orderflow-backtest-gate-2026-05-20"
cmd="${1:-status}"

current_stage() {
  awk '/^- Stage [0-9]+ — pending/ {match($0, /Stage [0-9]+/); print substr($0, RSTART+6, RLENGTH-6); exit}' "$PLAY"
}

stage_prompt() {
  local n="$1"
  case "$n" in
    1) cat <<'PROMPT'
You are Codex implementer for the pivot-breakout-state-orderflow-backtest-gate play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md

Execute STAGE 1 only: Backtest gate design and safe mode contract.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md.
- Read ai-core/plays/notes/2026-05-20-local-orderflow-proxy-checkpoint.md.
- Read ai-core/plays/notes/2026-05-20-allocator-replay-checkpoint.md.
- Inspect existing YujiPivotBreakoutStrategy file(s) but do not change code in Stage 1.

Task:
Design the backtest-only gate/wrapper approach, exact mode flags, safety guards, artifacts, and experiment commands before implementation.

Output:
- ai-core/plays/notes/2026-05-20-pivot-backtest-gate-design.md

Acceptance:
- Defines modes: off, annotation_only, state_block_only, state_block_plus_proxy_danger.
- Defaults to off/no behavior change.
- Uses local CSV artifacts only.
- Explicitly backtest-only; no paper/live/active bot changes.
- Uses throwaway command only: docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting
- Defines exact metrics/comparison plan and rejected-winner/avoided-loser attribution.

Research-only. No network/API/secrets/trading/container changes.
Commit exactly: docs(backtest): design pivot state-orderflow gate
STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md.

Implement a research-only backtest wrapper/mixin or derived strategy class for YujiPivotBreakoutStrategy that can annotate/block entries using historical state/proxy artifacts.

Requirements:
- Defaults to off/no behavior change.
- Explicit mode flags: off, annotation_only, state_block_only, state_block_plus_proxy_danger.
- Backtest-only guard; must refuse/disable in live/dry-run unless explicitly set for research and still no live/paper approval.
- Load only local CSV artifacts.
- Preserve original strategy file if safer; prefer derived strategy class to avoid mutating active strategy.
- Syntax checks pass.
- No network/API/secrets/trading/container changes.
Commit exactly: feat(backtest): add pivot state-orderflow gate
STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md.

Run baseline unchanged and annotation-only variant across selected PivotBreakout 4h windows using throwaway Freqtrade backtest command only.

Output:
- ai-core/plays/notes/2026-05-20-pivot-gate-baseline-annotation.md

Acceptance:
- Baseline and annotation-only metrics reported using Freqtrade-native outputs where available.
- Annotation-only should not materially change entries/results; if it does, explain/block.
- No paper/live/active bot changes.
Commit exactly: test(backtest): compare pivot annotation baseline
STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md.

Run gated variants across same windows:
- state_block_only
- state_block_plus_proxy_danger

Output:
- ai-core/plays/notes/2026-05-20-pivot-gate-variant-results.md

Acceptance:
- Compare to baseline with Freqtrade-native metrics where available.
- Include rejected winners / avoided losers attribution.
- Preserve caveats and no-paper/live boundary.
Commit exactly: test(backtest): evaluate pivot state-orderflow gate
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
