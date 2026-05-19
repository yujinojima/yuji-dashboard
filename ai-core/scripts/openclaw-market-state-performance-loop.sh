#!/usr/bin/env bash
# openclaw-market-state-performance-loop.sh — Drive market-state performance matrix play via Codex-backed OpenClaw.

set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-20-market-state-performance-matrix.md"
SESSION_ID="market-state-performance-matrix-2026-05-20"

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
You are Codex implementer for the market-state-performance-matrix play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-20-market-state-performance-matrix.md

Execute STAGE 1 only: Generate 1h state labels + performance matrix scaffold.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/plays/notes/2026-05-19-yujistrategy-allocator-design.md.
- Use existing ai-core/tradepractice/tools/market_state_report.py.

Requirements:
- Generate Binance 1h state labels for BTC/USDT, ETH/USDT, SOL/USDT using local data only.
- Write outputs:
  - ai-core/plays/outputs/market-state/market-state-binance-1h.csv
  - ai-core/plays/outputs/market-state/market-state-binance-1h.md
  - ai-core/plays/notes/2026-05-20-market-state-performance-schema.md
- Document the normalized performance matrix schema for later grouped backtests.
- Include score-builder-compatible fields and explicit not_available markers for unavailable exit diagnostics.
- No network, no secrets, no live container reconfiguration.
- Run relevant syntax/tool checks.
- Commit exactly: feat(market-state): add 1h labels and performance schema

STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-20-market-state-performance-matrix.md.

Run/group YujiPivotBreakoutStrategy over multiple Binance 4h windows and aggregate state-bucket metrics.

Outputs:
- ai-core/plays/outputs/market-state-performance/pivot-breakout-4h-state-performance.csv
- ai-core/plays/outputs/market-state-performance/pivot-breakout-4h-state-performance.md

Requirements:
- Use local Binance data and existing helper(s) where possible.
- No network/secrets/live config changes.
- Document low-n buckets and approximations.
- Commit exactly: test(market-state): aggregate pivot breakout by state

STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-20-market-state-performance-matrix.md.

Run/group one implemented 1h strategy, preferring YujiSwarmStrategy; fall back to YujiSmartMoneyStrategy if no trades or execution blocker.

Outputs:
- ai-core/plays/outputs/market-state-performance/one-hour-state-performance.csv
- ai-core/plays/outputs/market-state-performance/one-hour-state-performance.md

Requirements:
- Use local Binance BTC/ETH/SOL common 1h data.
- If no trades, document honestly; do not tune thresholds just to pass.
- No network/secrets/live config changes.
- Commit exactly: test(market-state): group 1h strategy by state

STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-20-market-state-performance-matrix.md.

Consolidate Stage 2/3 outputs into normalized prim-state performance matrix.

Outputs:
- ai-core/plays/outputs/market-state-performance/prim-state-performance.csv
- ai-core/plays/notes/2026-05-20-prim-state-performance-summary.md

Requirements:
- Identify candidate state filters/boosters, low-confidence buckets, blocked data needs, and next allocator design steps.
- Do not promote anything.
- Commit exactly: chore(market-state): consolidate prim performance matrix

STOP after commit. Do not push. Do not start Stage 5.
PROMPT
      ;;
    5) cat <<'PROMPT'
Stage 5 is Claude/OpenClaw's allocator readiness checkpoint, not Codex's. Do not dispatch.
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
