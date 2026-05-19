#!/usr/bin/env bash
# openclaw-historical-data-loop.sh — Drive the historical data backfill play via Codex-backed OpenClaw.

set -euo pipefail

WORKSPACE="/home/yuji/Desktop/YujiProject"
PLAY="$WORKSPACE/ai-core/plays/2026-05-19-historical-data-backfill.md"
NOTES_DIR="$WORKSPACE/ai-core/plays/notes"
SESSION_ID="historical-data-backfill-2026-05-19"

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
You are Codex implementer for the historical-data-backfill play.

Workspace: /home/yuji/Desktop/YujiProject
Play: ai-core/plays/2026-05-19-historical-data-backfill.md

Execute STAGE 1 only: Inventory current data + config matrix.

Requirements:
- Inspect freqtrade/user_data/config*.json and freqtrade/user_data/data.
- Do not print secrets, API keys, env values, exchange keys, wallet keys, or full config dumps.
- Produce ai-core/plays/notes/2026-05-19-data-inventory.md.
- Report every relevant config filename, configured pairs, configured timeframes if present, exchange/dry-run/live mode where safe to state, available local data coverage, missing coverage, and minimum recommended backfill set.
- If config parsing is blocked by invalid JSON or secret references, document only the blocker and safe filenames.
- Commit exactly: chore(data): inventory freqtrade historical coverage

STOP after the commit. Do not push. Do not start Stage 2.
PROMPT
      ;;
    2) cat <<'PROMPT'
Execute STAGE 2 only of ai-core/plays/2026-05-19-historical-data-backfill.md.

Create ai-core/tradepractice/tools/freqtrade_data_backfill.sh.

Requirements:
- Dry-run by default; --dry-run prints commands only.
- Refuse live execution unless --execute is passed.
- Print exact freqtrade download-data commands needed from Stage 1 inventory, grouped by config/exchange/timeframe/pairs where practical.
- Never print secrets or env values.
- Never restart live trading containers.
- Include basic usage/help.
- Run a shell syntax check.
- Commit exactly: feat(data): add safe freqtrade backfill runner

STOP after commit. Do not push. Do not start Stage 3.
PROMPT
      ;;
    3) cat <<'PROMPT'
Execute STAGE 3 only of ai-core/plays/2026-05-19-historical-data-backfill.md.

Add ai-core/tradepractice/tools/freqtrade_data_report.py.

Requirements:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first and obey it.
- Scan local Freqtrade OHLCV data files without network or secrets.
- Reconcile canonical data dir /home/yuji/Desktop/YujiProject/freqtrade/user_data/data against duplicate/suspect dir /home/yuji/Desktop/YujiProject/YujiProject/freqtrade/user_data/data before recommending downloads.
- Summarize pair/timeframe, first candle, last candle, candle count, and gap warnings where feasible.
- Include a dataset reconciliation section: which dir is newer/larger, overlapping files, unique files, and whether the existing 4-year Binance history is usable.
- Write ai-core/plays/notes/2026-05-19-data-freshness.md.
- Deterministic markdown output.
- Run python syntax check and the tool once.
- Commit exactly: feat(data): report freqtrade historical freshness

STOP after commit. Do not push. Do not start Stage 4.
PROMPT
      ;;
    4) cat <<'PROMPT'
Execute STAGE 4 only of ai-core/plays/2026-05-19-historical-data-backfill.md.

Add ai-core/tradepractice/tools/capture_market_context.sh.

Requirements:
- Read ai-core/millionaire/knowledge/crypto/PROJECT-MEMORY.md first and obey it.
- Couple TradingView/market-context capture to the data reports.
- Treat TradingView as market-state scout/hypothesis generator; Freqtrade remains the final validator.
- Support --dry-run when MCP is unavailable, recording the symbols/timeframes and market-state labels that would be requested.
- Write or append ai-core/plays/notes/2026-05-19-market-context.md.
- Do not require secrets.
- Run a shell syntax check and dry-run.
- Commit exactly: feat(tradeview): couple market context to data reports

STOP after commit. Do not push. Do not start Stage 5.
PROMPT
      ;;
    5) cat <<'PROMPT'
Stage 5 is Claude/OpenClaw's checkpoint, not Codex's. Do not dispatch.
PROMPT
      ;;
    6) cat <<'PROMPT'
Execute STAGE 6 only if Stage 5 approved execution or documented that existing data is sufficient.

Run one walk-forward smoke after data backfill/current data sufficiency.
Record valid-window count and comparison against the previous failed baseline.
Commit exactly: test(walk-forward): smoke after data backfill

STOP after commit. Do not push.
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
