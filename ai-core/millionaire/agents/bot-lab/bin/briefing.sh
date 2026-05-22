#!/usr/bin/env bash
# Pivot Bot Lab agent briefing. Local inspection only.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
GATE="$ROOT/ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh"
STATUS="$ROOT/ai-core/millionaire/agents/bot-lab/bin/status-board.sh"
DASHBOARD="$ROOT/ai-core/plays/outputs/status/pivot-bot-lab-status.html"

set +e
GATE_OUT="$($GATE 2>&1)"
GATE_RC=$?
set -e

if [ "$GATE_RC" -eq 0 ]; then
  BLOCKER="none — paper-readiness gate currently passes"
  NEXT="prepare explicit paper dry-run approval packet"
else
  BLOCKER="stale local Binance 4h OHLCV/confluence data"
  NEXT="run refresh preflight, ask Yuji for scoped Binance 4h refresh approval, then post-refresh pipeline"
fi

cat <<EOF
# Pivot Bot Lab agent briefing

Root:
  $ROOT

Mission:
  Build a safer, better PivotBreakout/Freqtrade research → paper → evidence system.

Current blocker:
  $BLOCKER

Recommended next move:
  $NEXT

Agent responsibilities now:

  Kairo / conductor
    - Keep work scoped to one safe next step.
    - Ask for explicit approval before any network refresh or paper launch.

  Mika / strategy engineer
    - Maintain local tools and wrappers.
    - Do not touch active configs or start containers.

  Rook / backtest scientist
    - Treat current confluence as stale historical context until refresh.
    - Validate refreshed data with reports before paper-readiness claims.

  Vega / risk guardian
    - Block paper/live launch, keys, active config edits, containers, or network refresh without approval.
    - Confirm local proxy is described as OHLCV-derived, not true orderflow.

  Iris / paper observer
    - Keep dashboard, observations, and paper reports reproducible.
    - Use observation workflow only; no trading.

Safe commands:
  ./ai-core/millionaire/agents/bot-lab/bin/commands.sh
  ./ai-core/millionaire/agents/bot-lab/bin/status-board.sh
  ./ai-core/millionaire/agents/bot-lab/bin/open-dashboard.sh --print
  ./ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh

Dashboard:
  $DASHBOARD

Readiness gate summary:
EOF

printf '%s\n' "$GATE_OUT" | grep -E 'Result:|confluence data is stale|paper launch still requires|doctor passes|draft config|strategy profile' || true

cat <<'EOF'

Hard boundaries:
  - no paper/live launch without explicit Yuji approval
  - no exchange/API keys
  - no active config swaps
  - no container start/stop/restart
  - no network refresh/backfill without explicit approval
  - no remote push

EOF
