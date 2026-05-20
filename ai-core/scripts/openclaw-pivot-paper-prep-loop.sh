#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md"
SESSION_ID="pivot-breakout-paper-prep-2026-05-21"
cmd="${1:-status}"

current_stage() {
  awk '/^- Stage [0-9]+ — pending/ {match($0, /Stage [0-9]+/); print substr($0, RSTART+6, RLENGTH-6); exit}' "$PLAY"
}

stage_prompt() {
  local n="$1"
  case "$n" in
    1) cat <<'PROMPT'
You are Codex implementer for the pivot-breakout-paper-prep play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md

Execute STAGE 1 only: Paper setup requirements and approval checklist.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md.
- Read ai-core/plays/notes/2026-05-21-pivot-quality-tier-checkpoint.md.
- Read ai-core/plays/notes/2026-05-20-pivot-gate-checkpoint.md.

Task:
Define exact paper-prep requirements, approval checklist, safety boundaries, and the recommended first paper posture for PivotBreakout 4h.

Output:
- ai-core/plays/notes/2026-05-21-pivot-paper-requirements.md

Acceptance:
- Includes what Yuji must approve before launch.
- Clearly states no paper/live launch in this stage.
- Includes strategy/timeframe/pairs, observation-only tiering posture, kill-switch categories, and prohibited actions.

Commit exactly: docs(paper): define pivot approval checklist
STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md.

Inspect existing Freqtrade config and draft a safe paper/dry-run config plan or non-active config copy.

Outputs:
- ai-core/plays/notes/2026-05-21-pivot-paper-config-plan.md
- Only if safe and no secrets are copied: freqtrade/user_data/config-pivot-paper-draft.json

Acceptance:
- Do not touch active config.
- Omit secrets; never print secrets/env values.
- dry_run true.
- Conservative stake/wallet assumptions documented.
- No container start/restart.

Commit exactly: docs(paper): draft pivot dry-run config
STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md.

Design observation logging for paper/dry-run if later approved.

Output:
- ai-core/plays/notes/2026-05-21-pivot-paper-observation-logging.md

Acceptance:
- Defines files/fields/review cadence.
- Integrates quality tiers and TradingView/manual observation template.
- No execution, no paper/live launch.

Commit exactly: docs(paper): design quality-tier logging
STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md.

Produce an operator runbook and rollback plan for later-approved dry-run launch.

Output:
- ai-core/plays/notes/2026-05-21-pivot-paper-runbook.md

Acceptance:
- Commands are explicit, reversible, dry-run only, and separated from approval.
- Includes status/log review, stop/rollback, kill-switch rules.
- Do not execute start/stop commands.

Commit exactly: docs(paper): write pivot dry-run runbook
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
