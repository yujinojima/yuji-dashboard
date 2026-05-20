#!/usr/bin/env bash
set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-20-local-orderflow-proxy-features.md"
SESSION_ID="local-orderflow-proxy-features-2026-05-20"
cmd="${1:-status}"

current_stage() {
  awk '/^- Stage [0-9]+ — pending/ {match($0, /Stage [0-9]+/); print substr($0, RSTART+6, RLENGTH-6); exit}' "$PLAY"
}

stage_prompt() {
  local n="$1"
  case "$n" in
    1) cat <<'PROMPT'
You are Codex implementer for the local-orderflow-proxy-features play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-20-local-orderflow-proxy-features.md

Execute STAGE 1 only: Local data inventory and feature definitions.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/plays/2026-05-20-local-orderflow-proxy-features.md.
- Read ai-core/plays/notes/2026-05-20-orderflow-research-checkpoint.md.
- Read ai-core/plays/notes/2026-05-20-orderflow-data-feasibility.md.
- Read ai-core/plays/notes/2026-05-20-allocator-replay-checkpoint.md.

Task:
Inventory available local Binance 4h OHLCV files for BTC/USDT, ETH/USDT, SOL/USDT and define exact formulas for v0 local orderflow proxy features.

Output:
- ai-core/plays/notes/2026-05-20-local-orderflow-proxy-definitions.md

Include:
- available input files/columns/date ranges
- formulas for volume_impulse_zscore, close_location_value, profile_acceptance, profile_rejection, distance_to_poc_pct, value_area_position, absorption_support_proxy, absorption_resistance_proxy, sweep_reclaim_volume_confirmed, late_volume_climax_proxy
- lookbacks and thresholds
- join keys
- caveats that these are local OHLCV proxies, not true orderflow

Research-only. No network/API/secrets/trading/container changes.
Commit exactly: docs(orderflow): define local proxy formulas
STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-20-local-orderflow-proxy-features.md.

Build:
- ai-core/tradepractice/tools/local_orderflow_proxy_features.py

Requirements:
- Offline CLI.
- Reads local OHLCV for Binance 4h BTC/ETH/SOL or user-specified pairs/timeframe.
- Computes v0 local/proxy features from Stage 1 definitions.
- Emits CSV compatible with ai-core/plays/outputs/orderflow/orderflow_feature_schema.json where practical.
- No network/API/secrets/trading/container changes.
- Run python3 -m py_compile and --help.
Commit exactly: feat(orderflow): generate local proxy features
STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-20-local-orderflow-proxy-features.md.

Run the generator for Binance 4h BTC/ETH/SOL.

Outputs:
- ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv
- ai-core/plays/notes/2026-05-20-local-orderflow-proxy-generation.md

Requirements:
- Report row counts, pair coverage, date range, feature distributions, missing values, and caveats.
- Validate CSV has expected feature names and join keys.
- Research-only; no network/API/secrets/trading/container changes.
Commit exactly: test(orderflow): generate local proxy features
STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-20-local-orderflow-proxy-features.md.

Join generated local proxy features to PivotBreakout replay trades.

Inputs:
- ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv
- ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv

Outputs:
- ai-core/plays/outputs/orderflow/pivot-breakout-orderflow-proxy-replay.csv
- ai-core/plays/notes/2026-05-20-pivot-breakout-orderflow-proxy-replay.md

Requirements:
- Compare allocator-only allowed/boosted vs allocator+proxy-confirmed groups.
- Include PF proxy, drawdown proxy, win rate, trade count, winner retention, and caveats.
- Do not overclaim; proxies are not true orderflow.
Commit exactly: test(orderflow): replay pivot breakout proxies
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
