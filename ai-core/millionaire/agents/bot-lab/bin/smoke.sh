#!/usr/bin/env bash
# Pivot Bot Lab local smoke test. Executes no trading/network/container actions.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

STATUS_JSON="ai-core/millionaire/state/bot-lab/status.json"
DASHBOARD="ai-core/plays/outputs/status/pivot-bot-lab-status.html"
TASK_ID="${1:-}"

pass=0
fail=0
warn=0

ok() { printf '✅ %s\n' "$1"; pass=$((pass+1)); }
bad() { printf '🛑 %s\n' "$1"; fail=$((fail+1)); }
soft() { printf '⚠️  %s\n' "$1"; warn=$((warn+1)); }

run_capture() {
  local label="$1"
  local out="$2"
  shift 2
  if "$@" >"$out" 2>&1; then
    ok "$label"
    return 0
  fi
  bad "$label failed; see $out"
  return 1
}

printf '# Pivot Bot Lab smoke test\n\n'
printf 'Boundary: local verification only; no refresh, trading, keys, containers, or network.\n\n'

if bash -n \
  ai-core/millionaire/agents/bot-lab/bin/*.sh; then
  ok 'shell helpers parse'
else
  bad 'shell helper parse failed'
fi

if python3 -m py_compile ai-core/millionaire/agents/bot-lab/bin/*.py; then
  ok 'python helpers compile'
else
  bad 'python helper compile failed'
fi

run_capture 'script safety audit passes' /tmp/pivot-smoke-audit.txt ./ai-core/millionaire/agents/bot-lab/bin/audit-scripts.sh || true
run_capture 'doctor passes' /tmp/pivot-smoke-doctor.txt ./ai-core/millionaire/agents/bot-lab/bin/doctor.sh || true
run_capture 'status JSON writes' /tmp/pivot-smoke-status-json.txt python3 ./ai-core/millionaire/agents/bot-lab/bin/write-status-json.py || true
run_capture 'briefing renders' /tmp/pivot-smoke-briefing.txt ./ai-core/millionaire/agents/bot-lab/bin/briefing.sh || true
run_capture 'next action renders' /tmp/pivot-smoke-next-action.txt ./ai-core/millionaire/agents/bot-lab/bin/next-action.sh || true
run_capture 'status snapshot renders' /tmp/pivot-smoke-snapshot.txt ./ai-core/millionaire/agents/bot-lab/bin/snapshot-status.sh /tmp/pivot-smoke-snapshots || true
run_capture 'snapshot index renders' /tmp/pivot-smoke-snapshot-index.txt ./ai-core/millionaire/agents/bot-lab/bin/snapshot-index.sh /tmp/pivot-smoke-snapshots /tmp/pivot-smoke-snapshots/index.md || true
run_capture 'approval packet renders' /tmp/pivot-smoke-approval-packet.txt ./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh || true
run_capture 'handoff renders' /tmp/pivot-smoke-handoff.txt ./ai-core/millionaire/agents/bot-lab/bin/handoff.sh || true
run_capture 'changelog renders' /tmp/pivot-smoke-changelog.txt ./ai-core/millionaire/agents/bot-lab/bin/changelog.sh || true
set +e
./ai-core/millionaire/agents/bot-lab/bin/git-health.sh >/tmp/pivot-smoke-git-health.txt 2>&1
git_health_rc=$?
set -e
if [ "$git_health_rc" -eq 0 ]; then
  ok 'git maintenance check passes'
elif [ "$git_health_rc" -eq 2 ] && grep -q 'Verdict: WARN' /tmp/pivot-smoke-git-health.txt; then
  soft 'git maintenance check warns as expected; cleanup requires explicit approval'
else
  bad 'git maintenance check failed unexpectedly; see /tmp/pivot-smoke-git-health.txt'
fi
run_capture 'status board renders' /tmp/pivot-smoke-status-board.txt ./ai-core/millionaire/agents/bot-lab/bin/status-board.sh || true
run_capture 'dashboard renders' /tmp/pivot-smoke-dashboard.txt python3 ./ai-core/millionaire/agents/bot-lab/bin/render-status-html.py || true

set +e
./ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh >/tmp/pivot-smoke-readiness.txt 2>&1
readiness_rc=$?
set -e
if [ "$readiness_rc" -eq 0 ]; then
  soft 'paper-readiness gate passes; confirm explicit approval before any launch'
elif grep -q 'confluence data is stale' /tmp/pivot-smoke-readiness.txt; then
  ok 'paper-readiness gate blocks for expected stale-data reason'
else
  bad 'paper-readiness gate blocks for unexpected reason; see /tmp/pivot-smoke-readiness.txt'
fi

if python3 - <<'PY'
import json
from pathlib import Path
p = Path('ai-core/millionaire/state/bot-lab/status.json')
d = json.loads(p.read_text())
assert d['schema_version'] == 'pivot_bot_lab_status.v1'
assert d['safety_boundary']['local_inspection_only'] is True
assert d['safety_boundary']['runs_network_refresh'] is False
assert d['safety_boundary']['starts_trading'] is False
assert d['status'] in {'blocked', 'ready_for_approval_decision'}
assert 'stale_local_ohlcv_confluence' in d.get('blockers', [])
assert 'git_health' in d['checks']
if d['checks']['git_health']['returncode'] == 2:
    assert 'git_maintenance_warn' in d.get('warnings', [])
PY
then
  ok 'status JSON has expected safe blocked state and git health'
else
  bad 'status JSON validation failed'
fi

if grep -q 'approval-packet.sh' "$DASHBOARD" && grep -q 'Status JSON' "$DASHBOARD" && grep -q 'Status warnings' "$DASHBOARD" && grep -q 'Snapshot archive' "$DASHBOARD"; then
  ok 'dashboard includes approval packet, status JSON, warnings, and snapshots'
else
  bad 'dashboard missing approval packet/status JSON/warnings/snapshot references'
fi

if grep -q 'warnings: `git_maintenance_warn`' /tmp/pivot-smoke-status-board.txt; then
  ok 'status board surfaces git maintenance warning'
elif grep -q 'warnings: `none`' /tmp/pivot-smoke-status-board.txt; then
  ok 'status board surfaces no-warning state'
else
  bad 'status board missing warning/no-warning state'
fi

if grep -q 'Pivot Bot Lab next action' /tmp/pivot-smoke-next-action.txt \
  && grep -q 'stale_local_ohlcv_confluence' /tmp/pivot-smoke-next-action.txt \
  && { grep -q 'warnings: git_maintenance_warn' /tmp/pivot-smoke-next-action.txt || grep -q 'warnings: none' /tmp/pivot-smoke-next-action.txt; }; then
  ok 'next action includes blocker and warning/no-warning state'
else
  bad 'next action missing blocker/warning state'
fi

if grep -q 'Wrote JSON:' /tmp/pivot-smoke-snapshot.txt \
  && grep -q 'Updated latest JSON:' /tmp/pivot-smoke-snapshot.txt \
  && find /tmp/pivot-smoke-snapshots -name 'pivot-bot-lab-status-*.json' -print -quit | grep -q . \
  && find /tmp/pivot-smoke-snapshots -name 'pivot-bot-lab-status-*.md' -print -quit | grep -q . \
  && [ -s /tmp/pivot-smoke-snapshots/latest.json ] \
  && [ -s /tmp/pivot-smoke-snapshots/latest.md ]; then
  ok 'status snapshot writes timestamped and latest JSON/Markdown'
else
  bad 'status snapshot missing timestamped/latest JSON/Markdown output'
fi

if grep -q 'Pivot Bot Lab snapshot index' /tmp/pivot-smoke-snapshot-index.txt \
  && grep -q 'Recent snapshots' /tmp/pivot-smoke-snapshots/index.md \
  && grep -q 'stale_local_ohlcv_confluence' /tmp/pivot-smoke-snapshots/index.md; then
  ok 'snapshot index includes recent blocked snapshot'
else
  bad 'snapshot index missing expected snapshot summary'
fi

if grep -q 'Exact approval text' /tmp/pivot-smoke-approval-packet.txt \
  && grep -q 'I approve a network data refresh only for Binance BTC/USDT' /tmp/pivot-smoke-approval-packet.txt \
  && grep -q 'No paper/live launch' /tmp/pivot-smoke-approval-packet.txt; then
  ok 'approval packet includes exact scoped approval text'
else
  bad 'approval packet missing exact approval text'
fi

if grep -q 'Pivot Bot Lab handoff' /tmp/pivot-smoke-handoff.txt \
  && grep -q 'stale_local_ohlcv_confluence' /tmp/pivot-smoke-handoff.txt \
  && grep -q 'quality tiers are observation/context labels only' ai-core/plays/outputs/status/pivot-bot-lab-handoff.md \
  && grep -q 'snapshot index' ai-core/plays/outputs/status/pivot-bot-lab-handoff.md; then
  ok 'handoff includes blocker, boundaries, and snapshots'
else
  bad 'handoff missing blocker/boundaries/snapshots'
fi

if grep -q 'Pivot Bot Lab changelog' /tmp/pivot-smoke-changelog.txt \
  && grep -q 'Current shared state' ai-core/plays/outputs/status/pivot-bot-lab-changelog.md \
  && grep -q 'Snapshot archive' ai-core/plays/outputs/status/pivot-bot-lab-changelog.md \
  && grep -q 'Useful commands' ai-core/plays/outputs/status/pivot-bot-lab-changelog.md; then
  ok 'changelog includes state, snapshots, and commands'
else
  bad 'changelog missing expected sections'
fi

printf '\nSummary: pass=%d warn=%d fail=%d\n' "$pass" "$warn" "$fail"

if [ "$fail" -gt 0 ]; then
  printf 'Verdict: FAIL\n'
  exit 1
fi

if [ -n "$TASK_ID" ]; then
  ./ai-core/millionaire/agents/bot-lab/bin/task.sh status "$TASK_ID" review >/tmp/pivot-smoke-task-status.txt 2>&1 \
    && ok "task moved to review: $TASK_ID" \
    || bad "task status update failed: $TASK_ID"
fi

printf 'Verdict: PASS\n'
