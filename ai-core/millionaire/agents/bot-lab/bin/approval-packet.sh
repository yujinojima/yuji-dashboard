#!/usr/bin/env bash
# Print the Pivot refresh approval packet. Local rendering only.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
STATUS_JSON_WRITER="$ROOT/ai-core/millionaire/agents/bot-lab/bin/write-status-json.py"
STATUS_JSON="$ROOT/ai-core/millionaire/state/bot-lab/status.json"
PREFLIGHT="$ROOT/ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh"
RUNBOOK="$ROOT/ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md"

python3 "$STATUS_JSON_WRITER" --output "$STATUS_JSON" >/tmp/pivot-approval-status-json.log 2>&1

python3 - <<'PY' "$STATUS_JSON" "$ROOT" "$RUNBOOK"
import json
import sys
from pathlib import Path

status_path = Path(sys.argv[1])
root = Path(sys.argv[2])
runbook = Path(sys.argv[3])
d = json.loads(status_path.read_text())
blockers = d.get("blockers") or []
print("# Pivot refresh approval packet")
print()
print("Boundary: local packet rendering only; no network refresh, no trading, no keys, no containers.")
print()
print("## Shared status")
print()
print(f"- status: `{d.get('status', 'unknown')}`")
print(f"- blockers: `{', '.join(blockers) if blockers else 'none'}`")
print(f"- next_action: {d.get('next_action', 'unknown')}")
print(f"- status_json: `{status_path.relative_to(root)}`")
print(f"- runbook: `{runbook.relative_to(root)}`")
print()
print("## Scope to approve")
print()
print("- Exchange: Binance")
print("- Pairs: BTC/USDT, ETH/USDT, SOL/USDT")
print("- Timeframe: 4h")
print("- Timerange: 20220101-")
print("- Purpose: research/confluence checks only")
print("- Excluded: Kraken, paper/live launch, exchange keys, active config edits, container start/stop/restart")
print()
print("## Exact approval text")
print()
print("```text")
print("I approve a network data refresh only for Binance BTC/USDT, ETH/USDT, SOL/USDT 4h OHLCV using the scoped Pivot refresh wrapper, for research/confluence checks only. No paper/live launch, no exchange keys, no active config edits, no container start/stop/restart.")
print("```")
PY

cat <<EOF

## Commands after explicit approval only

\`\`\`bash
cd $ROOT
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute
./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute
\`\`\`

## Preflight

Run or inspect the full preflight any time:

\`\`\`bash
./ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh
\`\`\`
EOF

# Static sanity: keep the full preflight command available and valid, but do not execute refresh.
if [ ! -x "$PREFLIGHT" ]; then
  echo "WARN: refresh approval preflight missing or not executable: ${PREFLIGHT#$ROOT/}" >&2
fi
