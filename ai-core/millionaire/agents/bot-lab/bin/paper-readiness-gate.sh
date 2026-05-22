#!/usr/bin/env bash
# PivotBreakout paper-readiness gate.
# Local inspection only. Does not start trading, containers, network downloads, or use keys.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
DOCTOR="$ROOT/ai-core/millionaire/agents/bot-lab/bin/doctor.sh"
CONFIG="$ROOT/freqtrade/user_data/config-pivot-paper-draft.json"
STRATEGY="$ROOT/freqtrade/user_data/strategies/YujiResearchStrategies.py"
CONFLUENCE_REPORT="$ROOT/ai-core/plays/outputs/strategy-check/pivot-indicator-orderflow-confluence.md"
CONFLUENCE_CSV="$ROOT/ai-core/plays/outputs/strategy-check/pivot-indicator-orderflow-confluence.csv"
REFRESH_RUNBOOK="$ROOT/ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md"

status="pass"
pass_count=0
warn_count=0
block_count=0

pass() { printf '✅ %s\n' "$*"; pass_count=$((pass_count+1)); }
warn() { printf '⚠️  %s\n' "$*"; warn_count=$((warn_count+1)); }
block() { printf '🛑 %s\n' "$*"; block_count=$((block_count+1)); status="blocked"; }

printf 'PivotBreakout paper-readiness gate\n'
printf 'root: %s\n\n' "$ROOT"

printf '1) Doctor baseline\n'
if "$DOCTOR" >/tmp/pivot-paper-readiness-doctor.log; then
  pass "doctor passes local safety checks"
else
  block "doctor failed; inspect /tmp/pivot-paper-readiness-doctor.log"
fi
if grep -q 'warn=0' /tmp/pivot-paper-readiness-doctor.log; then
  pass "doctor has no warnings"
else
  warn "doctor has warnings; continuing to classify blockers"
fi

printf '\n2) Draft config safety\n'
if python3 - <<'PY' "$CONFIG"
import json, sys
from pathlib import Path
p = Path(sys.argv[1])
d = json.loads(p.read_text())
assert d['dry_run'] is True
assert d.get('initial_state') == 'stopped'
assert d['strategy'] == 'YujiPivotBreakoutStrategy'
assert d['timeframe'] == '4h'
assert d['exchange']['pair_whitelist'] == ['BTC/USDT', 'ETH/USDT', 'SOL/USDT']
assert d['telegram']['enabled'] is False
assert d['api_server']['enabled'] is False
assert d['exchange'].get('key', '') == ''
assert d['exchange'].get('secret', '') == ''
PY
then
  pass "draft config is inert dry-run only"
else
  block "draft config safety check failed"
fi

printf '\n3) Strategy observation profile\n'
if python3 - <<'PY' "$STRATEGY"
import ast, sys
from pathlib import Path
p = Path(sys.argv[1])
tree = ast.parse(p.read_text())
for node in tree.body:
    if isinstance(node, ast.ClassDef) and node.name == 'YujiPivotBreakoutStrategy':
        for stmt in node.body:
            if isinstance(stmt, ast.Assign) and any(getattr(t, 'id', None) == 'OBSERVATION_PROFILE' for t in stmt.targets):
                profile = ast.literal_eval(stmt.value)
                assert profile['requires_explicit_paper_approval'] is True
                assert profile['tier_usage'] == 'observation_only_not_filtering_or_sizing'
                raise SystemExit(0)
raise SystemExit(1)
PY
then
  pass "strategy profile requires approval and observation-only tiers"
else
  block "strategy observation profile missing or unsafe"
fi

printf '\n4) Confluence freshness\n'
if [ ! -f "$CONFLUENCE_REPORT" ] || [ ! -f "$CONFLUENCE_CSV" ]; then
  block "confluence report/CSV missing"
elif grep -q 'stale=`True`\|Stale? |.*True\|OHLCV candles are stale' "$CONFLUENCE_REPORT"; then
  block "confluence data is stale; refresh approval/runbook required before current-market paper readiness"
  [ -f "$REFRESH_RUNBOOK" ] && pass "refresh approval runbook exists" || warn "refresh approval runbook missing"
else
  pass "confluence report does not flag stale data"
fi

printf '\n5) Approval boundary\n'
pass "this gate does not approve or launch paper trading"
pass "paper launch still requires explicit Yuji approval"

printf '\nResult: %s (pass=%d warn=%d block=%d)\n' "$status" "$pass_count" "$warn_count" "$block_count"
if [ "$block_count" -gt 0 ]; then
  cat <<'EOF'

Recommended next move:
- Do not ask for paper launch yet.
- Either approve the scoped Binance 4h data refresh, or continue research/observation-only with stale-data caveats.
EOF
  exit 1
fi

cat <<'EOF'

Recommended next move:
- Paper-readiness inputs pass local checks.
- If Yuji wants, prepare/ask for explicit paper dry-run launch approval.
EOF
