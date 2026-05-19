#!/usr/bin/env bash
# openclaw-market-state-prim-loop.sh — Drive market-state prim allocation play via Codex-backed OpenClaw.

set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-19-market-state-prim-allocation.md"
SESSION_ID="market-state-prim-allocation-2026-05-19"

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
You are Codex implementer for the market-state-prim-allocation play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-19-market-state-prim-allocation.md

Execute STAGE 1 only: Prim inventory + state hypothesis map.

Mandatory context:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Read ai-core/tradepractice/charter.md for the locked weighted score / score buckets.
- Use data/primitive_scores.csv as the current score-driven control layer.

Requirements:
- Inspect crypto/Freqtrade prims, implemented Freqtrade strategy files, data/primitive_scores.csv, and recent play outputs.
- Produce ai-core/plays/notes/2026-05-19-prim-state-inventory.md.
- Clearly separate researched prims from implemented Freqtrade strategies.
- Include likely market-state labels for each candidate: trend/range, volatility compression/expansion, relative strength, liquidity sweep/fakeout proxy, reclaim/breakdown, BTC-led/correlation where relevant.
- Identify which candidates are testable now with existing local Binance data and which are blocked.
- Do not create a new promotion model. Cite the existing final_score formula and score buckets as the promotion/ranking layer.
- Do not run network downloads. Do not print secrets/env/config dumps. Do not touch live containers.
- Commit exactly: chore(prims): inventory market-state candidates

STOP after commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-19-market-state-prim-allocation.md.

Create ai-core/tradepractice/tools/market_state_report.py and ai-core/plays/notes/2026-05-19-market-state-schema.md.

Requirements:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first.
- Use local OHLCV only; no network/secrets.
- Implement deterministic labels/proxies where feasible: trend_vs_range, volatility_compression_expansion, relative_strength_vs_btc_eth, reclaim_breakdown, liquidity_sweep_fakeout_proxy.
- Run offline against existing Binance data.
- Emit markdown and/or CSV suitable for later prim × state backtest grouping.
- Document limitations honestly.
- Run python syntax check and the tool once.
- Commit exactly: feat(market-state): label local crypto regimes

STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-19-market-state-prim-allocation.md.

Create ai-core/plays/notes/2026-05-19-prim-state-test-matrix.md.

Requirements:
- Map implemented Freqtrade strategies/prims to market-state labels and local-data test windows.
- Prefer existing Freqtrade configs/scripts. Do not create a competing scoring system.
- Name exact strategies/configs/timeframes/timeranges and expected score-builder fields.
- Identify blockers for untestable prims.
- No network, no secrets, no live container reconfiguration.
- Commit exactly: chore(backtest): plan prim-state test matrix

STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-19-market-state-prim-allocation.md.

Run or script a small local-data prim/state smoke.

Requirements:
- Use local Binance data only.
- Group at least one strategy's backtest windows by market-state label.
- Record profit, drawdown, Sharpe, profit factor, trades/month where feasible.
- Results are not a promotion gate; they are validation-path evidence.
- No network, no secrets, no live container reconfiguration.
- Commit exactly: test(market-state): smoke prim performance by state

STOP after commit. Do not push. Do not start Stage 5.
PROMPT
      ;;
    5) cat <<'PROMPT'
Stage 5 is Claude/OpenClaw's allocator design checkpoint, not Codex's. Do not dispatch.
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
