#!/usr/bin/env bash
# Pivot Bot Lab local doctor check.
# Research-only: inspects local files/tools; does not start trading, containers, or network work.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
SESSION="${BOT_LAB_SESSION:-pivot-bot-lab}"
STRATEGY="$ROOT/freqtrade/user_data/strategies/YujiResearchStrategies.py"
CONFIG="$ROOT/freqtrade/user_data/config-pivot-paper-draft.json"
LOG_TOOL="$ROOT/ai-core/tradepractice/tools/pivot_paper_observation_log.py"
REPORT_TOOL="$ROOT/ai-core/tradepractice/tools/pivot_paper_observation_report.py"
WORKFLOW="$ROOT/ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh"
REFRESH_WRAPPER="$ROOT/ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh"
DASHBOARD_RENDERER="$ROOT/ai-core/millionaire/agents/bot-lab/bin/render-status-html.py"
DASHBOARD_HTML="$ROOT/ai-core/plays/outputs/status/pivot-bot-lab-status.html"
REFRESH_PREFLIGHT="$ROOT/ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh"
AUDIT_SCRIPTS="$ROOT/ai-core/millionaire/agents/bot-lab/bin/audit-scripts.sh"
CONFLUENCE_REPORT="$ROOT/ai-core/plays/outputs/strategy-check/pivot-indicator-orderflow-confluence.md"
REFRESH_RUNBOOK="$ROOT/ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md"
TASK_TOOL="$ROOT/ai-core/millionaire/agents/bot-lab/bin/task.sh"

ok=0
warn=0
fail=0

pass() { printf '✅ %s\n' "$*"; ok=$((ok+1)); }
note() { printf '⚠️  %s\n' "$*"; warn=$((warn+1)); }
bad() { printf '❌ %s\n' "$*"; fail=$((fail+1)); }

check_file() {
  local path="$1" label="$2"
  if [ -f "$path" ]; then pass "$label exists: ${path#$ROOT/}"; else bad "$label missing: ${path#$ROOT/}"; fi
}

printf 'Pivot Bot Lab doctor — research-only local check\n'
printf 'root: %s\n\n' "$ROOT"

check_file "$STRATEGY" "strategy"
check_file "$CONFIG" "paper draft config"
check_file "$LOG_TOOL" "observation logger"
check_file "$REPORT_TOOL" "observation reporter"
check_file "$WORKFLOW" "observation workflow"
check_file "$REFRESH_WRAPPER" "scoped Binance refresh wrapper"
check_file "$DASHBOARD_RENDERER" "HTML status dashboard renderer"
check_file "$REFRESH_PREFLIGHT" "refresh approval preflight"
check_file "$AUDIT_SCRIPTS" "script safety audit"
check_file "$TASK_TOOL" "task helper"
[ -f "$DASHBOARD_HTML" ] && pass "HTML status dashboard exists: ${DASHBOARD_HTML#$ROOT/}" || note "HTML status dashboard missing: ${DASHBOARD_HTML#$ROOT/}"
[ -f "$CONFLUENCE_REPORT" ] && pass "confluence report exists: ${CONFLUENCE_REPORT#$ROOT/}" || note "confluence report missing: ${CONFLUENCE_REPORT#$ROOT/}"
[ -f "$REFRESH_RUNBOOK" ] && pass "data refresh approval runbook exists: ${REFRESH_RUNBOOK#$ROOT/}" || note "data refresh approval runbook missing: ${REFRESH_RUNBOOK#$ROOT/}"

printf '\nStrategy metadata:\n'
if python3 - <<'PY' "$STRATEGY"
import ast, sys
from pathlib import Path
p = Path(sys.argv[1])
tree = ast.parse(p.read_text())
for node in tree.body:
    if isinstance(node, ast.ClassDef) and node.name == 'YujiPivotBreakoutStrategy':
        for stmt in node.body:
            if isinstance(stmt, ast.Assign):
                names = [t.id for t in stmt.targets if isinstance(t, ast.Name)]
                if 'OBSERVATION_PROFILE' in names:
                    profile = ast.literal_eval(stmt.value)
                    assert profile['profile_id'] == 'pivot_breakout_quality_tier_observation_v1'
                    assert profile['paper_timeframe'] == '4h'
                    assert profile['paper_pairs'] == ['BTC/USDT', 'ETH/USDT', 'SOL/USDT']
                    assert profile['tier_usage'] == 'observation_only_not_filtering_or_sizing'
                    assert profile['requires_explicit_paper_approval'] is True
                    print('profile OK:', profile['profile_id'])
                    raise SystemExit(0)
raise SystemExit('OBSERVATION_PROFILE not found')
PY
then pass "PivotBreakout observation profile valid"; else bad "PivotBreakout observation profile invalid"; fi

printf '\nDraft config safety:\n'
if python3 - <<'PY' "$CONFIG"
import json, sys
from pathlib import Path
p = Path(sys.argv[1])
d = json.loads(p.read_text())
assert d['dry_run'] is True
assert d['strategy'] == 'YujiPivotBreakoutStrategy'
assert d['timeframe'] == '4h'
assert d['exchange']['pair_whitelist'] == ['BTC/USDT', 'ETH/USDT', 'SOL/USDT']
assert d['telegram']['enabled'] is False
assert d['api_server']['enabled'] is False
assert d['exchange'].get('key', '') == ''
assert d['exchange'].get('secret', '') == ''
assert d.get('initial_state') == 'stopped'
print('dry-run draft config OK')
PY
then pass "paper draft config remains inert/dry-run"; else bad "paper draft config safety check failed"; fi

printf '\nTool syntax/help:\n'
if python3 -m py_compile "$LOG_TOOL" "$REPORT_TOOL"; then pass "Python tools compile"; else bad "Python tool compile failed"; fi
if bash -n "$WORKFLOW" "$REFRESH_WRAPPER" "$REFRESH_PREFLIGHT" "$AUDIT_SCRIPTS" "$TASK_TOOL"; then pass "Shell helpers parse"; else bad "Shell helper parse failed"; fi
if python3 -m py_compile "$DASHBOARD_RENDERER"; then pass "Dashboard renderer compiles"; else bad "Dashboard renderer compile failed"; fi
if python3 "$LOG_TOOL" --help >/dev/null && python3 "$REPORT_TOOL" --help >/dev/null && "$WORKFLOW" help >/dev/null && "$REFRESH_WRAPPER" --help >/dev/null && "$TASK_TOOL" help >/dev/null; then
  pass "Tool help commands work"
else
  bad "One or more help commands failed"
fi

printf '\nReport profile extraction smoke:\n'
tmpdir="$(mktemp -d)"
cat > "$tmpdir/obs.jsonl" <<'JSONL'
{"observed_at_utc":"2026-05-22T08:50:00Z","pair":"BTC/USDT","timeframe":"4h","quality_tier":"A","pivot_breakout_signal_present":true,"candle_closed":true,"local_proxy_confirmed":true,"research_only":true}
JSONL
if python3 "$REPORT_TOOL" --jsonl "$tmpdir/obs.jsonl" --markdown "$tmpdir/report.md" --csv "$tmpdir/summary.csv" --stale-hours 999999 >/dev/null && grep -q 'pivot_breakout_quality_tier_observation_v1' "$tmpdir/report.md"; then
  pass "report includes strategy observation profile"
else
  bad "report profile extraction failed"
fi
rm -f "$tmpdir/obs.jsonl" "$tmpdir/report.md" "$tmpdir/summary.csv"
rmdir "$tmpdir" 2>/dev/null || true

printf '\nScript safety audit:\n'
if [ -x "$AUDIT_SCRIPTS" ]; then
  if "$AUDIT_SCRIPTS" >/tmp/pivot-doctor-script-audit.log 2>&1; then
    pass "script safety audit passes"
  else
    bad "script safety audit failed; inspect /tmp/pivot-doctor-script-audit.log"
  fi
else
  bad "script safety audit is not executable"
fi

printf '\nRefresh approval preflight:\n'
if [ -x "$REFRESH_PREFLIGHT" ]; then
  if bash -n "$REFRESH_PREFLIGHT" \
    && grep -q 'Exact approval text' "$REFRESH_PREFLIGHT" \
    && grep -q 'pivot_binance_4h_data_refresh.sh --execute' "$REFRESH_PREFLIGHT" \
    && grep -q 'No paper/live launch' "$REFRESH_PREFLIGHT"; then
    pass "refresh approval preflight script is present and statically valid"
  else
    bad "refresh approval preflight static check failed"
  fi
else
  bad "refresh approval preflight is not executable"
fi

printf '\nScoped refresh wrapper:\n'
if [ -x "$REFRESH_WRAPPER" ]; then
  refresh_tmp="$(mktemp)"
  if "$REFRESH_WRAPPER" --dry-run > "$refresh_tmp" \
    && grep -q -- '--exchange binance' "$refresh_tmp" \
    && grep -q -- '--timeframes 4h' "$refresh_tmp" \
    && grep -q 'BTC/USDT' "$refresh_tmp" \
    && grep -q 'ETH/USDT' "$refresh_tmp" \
    && grep -q 'SOL/USDT' "$refresh_tmp" \
    && ! grep -qi 'kraken' "$refresh_tmp"; then
    pass "scoped refresh dry-run is Binance 4h BTC/ETH/SOL only"
  else
    bad "scoped refresh dry-run scope check failed"
  fi
  rm -f "$refresh_tmp"
else
  bad "scoped refresh wrapper is not executable"
fi

printf '\nConfluence freshness:\n'
if [ -f "$CONFLUENCE_REPORT" ]; then
  if grep -q 'stale=`True`\|Stale? |.*True\|OHLCV candles are stale' "$CONFLUENCE_REPORT"; then
    note "confluence report contains stale-data warning; refresh requires explicit approval"
  else
    pass "confluence report does not flag stale local data"
  fi
else
  note "confluence freshness unavailable"
fi

printf '\nBot Lab tmux:\n'
if command -v tmux >/dev/null 2>&1; then
  if tmux has-session -t "$SESSION" 2>/dev/null; then
    pass "tmux session running: $SESSION"
    tmux list-windows -t "$SESSION" | sed 's/^/   /'
  else
    note "tmux session not running: $SESSION"
  fi
else
  note "tmux not installed or unavailable"
fi

printf '\nSafety boundary:\n'
pass "doctor performs local inspection only"
pass "doctor does not start paper/live trading"
pass "doctor does not use keys, containers, network, or active config edits"

printf '\nSummary: pass=%d warn=%d fail=%d\n' "$ok" "$warn" "$fail"
if [ "$fail" -gt 0 ]; then
  exit 1
fi
