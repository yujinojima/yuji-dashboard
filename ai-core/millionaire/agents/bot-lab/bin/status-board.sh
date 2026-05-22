#!/usr/bin/env bash
# Pivot Bot Lab status board. Local inspection only.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
DOCTOR="$ROOT/ai-core/millionaire/agents/bot-lab/bin/doctor.sh"
GATE="$ROOT/ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh"
AUDIT_SCRIPTS="$ROOT/ai-core/millionaire/agents/bot-lab/bin/audit-scripts.sh"
SMOKE="$ROOT/ai-core/millionaire/agents/bot-lab/bin/smoke.sh"
HANDOFF="$ROOT/ai-core/millionaire/agents/bot-lab/bin/handoff.sh"
CHANGELOG="$ROOT/ai-core/millionaire/agents/bot-lab/bin/changelog.sh"
GIT_HEALTH="$ROOT/ai-core/millionaire/agents/bot-lab/bin/git-health.sh"
STATUS_JSON_WRITER="$ROOT/ai-core/millionaire/agents/bot-lab/bin/write-status-json.py"
STATUS_JSON="$ROOT/ai-core/millionaire/state/bot-lab/status.json"
CONFLUENCE_MD="$ROOT/ai-core/plays/outputs/strategy-check/pivot-indicator-orderflow-confluence.md"
CONFLUENCE_CSV="$ROOT/ai-core/plays/outputs/strategy-check/pivot-indicator-orderflow-confluence.csv"
REFRESH_WRAPPER="$ROOT/ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh"
POST_REFRESH="$ROOT/ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh"
DASHBOARD_RENDERER="$ROOT/ai-core/millionaire/agents/bot-lab/bin/render-status-html.py"
DASHBOARD_HTML="$ROOT/ai-core/plays/outputs/status/pivot-bot-lab-status.html"
REFRESH_PREFLIGHT="$ROOT/ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh"
BRIEFING="$ROOT/ai-core/millionaire/agents/bot-lab/bin/briefing.sh"
NEXT_ACTION="$ROOT/ai-core/millionaire/agents/bot-lab/bin/next-action.sh"
SNAPSHOT_STATUS="$ROOT/ai-core/millionaire/agents/bot-lab/bin/snapshot-status.sh"
SNAPSHOT_INDEX="$ROOT/ai-core/millionaire/agents/bot-lab/bin/snapshot-index.sh"
APPROVAL_PACKET="$ROOT/ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh"
RUNBOOK="$ROOT/ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md"
SESSION="${BOT_LAB_SESSION:-pivot-bot-lab}"

run_status() {
  local label="$1"; shift
  set +e
  "$@" >/tmp/pivot-status-board.out 2>&1
  local rc=$?
  set -e
  if [ "$rc" -eq 0 ]; then
    printf '✅ %s\n' "$label"
  else
    printf '🛑 %s (rc=%s)\n' "$label" "$rc"
  fi
  return 0
}

printf '# Pivot Bot Lab status board\n\n'
printf -- '- Root: `%s`\n' "$ROOT"
printf -- '- Generated UTC: `%s`\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
printf -- '- Boundary: local inspection only; no trading, keys, containers, network, or active config edits.\n\n'

printf '## Latest commits\n\n```text\n'
(cd "$ROOT" && git log --oneline -8)
printf '```\n\n'

printf '## Start here\n\n'
printf 'Agent briefing:\n\n```bash\n%s\n```\n\n' "${BRIEFING#$ROOT/}"

printf '## Machine-readable status\n\n'
if [ -x "$STATUS_JSON_WRITER" ]; then
  if python3 "$STATUS_JSON_WRITER" --output "$STATUS_JSON" >/tmp/pivot-status-json-write.log 2>&1; then
    printf '✅ Status JSON written: `%s`\n' "${STATUS_JSON#$ROOT/}"
    python3 - <<'PY' "$STATUS_JSON"
import json, sys
from pathlib import Path
d = json.loads(Path(sys.argv[1]).read_text())
print(f"- status: `{d.get('status')}`")
print(f"- blockers: `{', '.join(d.get('blockers') or ['none'])}`")
print(f"- warnings: `{', '.join(d.get('warnings') or ['none'])}`")
print(f"- next_action: {d.get('next_action')}")
PY
    printf '\n'
  else
    printf '⚠️ Status JSON write failed; see `/tmp/pivot-status-json-write.log`\n\n'
  fi
else
  printf '⚠️ Status JSON writer missing: `%s`\n\n' "${STATUS_JSON_WRITER#$ROOT/}"
fi

printf '## Dashboard\n\n'
if [ -x "$DASHBOARD_RENDERER" ]; then
  if python3 "$DASHBOARD_RENDERER" --output "$DASHBOARD_HTML" >/tmp/pivot-status-dashboard-render.log 2>&1; then
    printf '✅ HTML dashboard rendered: `%s`\n\n' "${DASHBOARD_HTML#$ROOT/}"
  else
    printf '⚠️ HTML dashboard render failed; see `/tmp/pivot-status-dashboard-render.log`\n\n'
  fi
else
  printf '⚠️ HTML dashboard renderer missing: `%s`\n\n' "${DASHBOARD_RENDERER#$ROOT/}"
fi

printf '## Bot Lab session\n\n'
if command -v tmux >/dev/null 2>&1 && tmux has-session -t "$SESSION" 2>/dev/null; then
  printf '✅ tmux session running: `%s`\n\n' "$SESSION"
  tmux list-windows -t "$SESSION" | sed 's/^/- /'
else
  printf '⚠️ tmux session not running: `%s`\n' "$SESSION"
fi
printf '\n'

printf '## Health gates\n\n'
run_status "Doctor passes" "$DOCTOR"
run_status "Script safety audit" "$AUDIT_SCRIPTS"
run_status "Git maintenance check" "$GIT_HEALTH"
run_status "Paper-readiness gate" "$GATE"
printf '\n'

printf '## Current confluence snapshot\n\n'
if [ -f "$CONFLUENCE_MD" ]; then
  sed -n '/## Summary/,/## Freshness warning/p' "$CONFLUENCE_MD" | sed -n '1,22p'
else
  printf '⚠️ Missing confluence markdown: `%s`\n' "${CONFLUENCE_MD#$ROOT/}"
fi
printf '\n'

if [ -f "$CONFLUENCE_MD" ] && grep -q 'OHLCV candles are stale\|stale=`True`\|Stale? |.*True' "$CONFLUENCE_MD"; then
  cat <<EOF
## Current blocker

🛑 Current-market paper readiness is blocked by stale local OHLCV/confluence data.

Recommended next move:
1. Run the approval preflight:
   \`./ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh\`
2. Ask Yuji whether to approve the scoped Binance 4h data refresh.
3. If approved, run:
   \`./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute\`
4. Then run:
   \`./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute\`

Approval runbook:
\`${RUNBOOK#$ROOT/}\`

EOF
else
  cat <<EOF
## Current blocker

✅ No stale confluence blocker detected. If doctor/readiness pass, next move is to prepare explicit paper dry-run approval.

EOF
fi

printf '## Safe commands\n\n'
printf 'Agent briefing:\n\n```bash\n%s\n```\n\n' "${BRIEFING#$ROOT/}"
printf 'Concise next action:\n\n```bash\n%s\n```\n\n' "${NEXT_ACTION#$ROOT/}"
printf 'Status snapshot:\n\n```bash\n%s\n```\n\n' "${SNAPSHOT_STATUS#$ROOT/}"
printf 'Snapshot index:\n\n```bash\n%s\n```\n\n' "${SNAPSHOT_INDEX#$ROOT/}"
printf 'Script safety audit:\n\n```bash\n%s\n```\n\n' "${AUDIT_SCRIPTS#$ROOT/}"
printf 'Full local smoke test:\n\n```bash\n%s\n```\n\n' "${SMOKE#$ROOT/}"
printf 'Agent handoff:\n\n```bash\n%s\n```\n\n' "${HANDOFF#$ROOT/}"
printf 'Local changelog:\n\n```bash\n%s\n```\n\n' "${CHANGELOG#$ROOT/}"
printf 'Git maintenance check:\n\n```bash\n%s\n```\n\n' "${GIT_HEALTH#$ROOT/}"
printf 'Refresh approval packet:\n\n```bash\n%s\n```\n\n' "${APPROVAL_PACKET#$ROOT/}"
printf 'Refresh approval preflight:\n\n```bash\n%s\n```\n\n' "${REFRESH_PREFLIGHT#$ROOT/}"
printf 'Dry-run refresh command preview:\n\n```bash\n%s --dry-run\n```\n\n' "${REFRESH_WRAPPER#$ROOT/}"
printf 'Post-refresh local pipeline preview:\n\n```bash\n%s --dry-run\n```\n\n' "${POST_REFRESH#$ROOT/}"
printf 'HTML dashboard render:\n\n```bash\npython3 %s\n```\n\n' "${DASHBOARD_RENDERER#$ROOT/}"

printf '## Safety reminder\n\n'
printf -- '- Quality tiers are observation labels, not execution proof.\n'
printf -- '- Local orderflow proxy is OHLCV-derived, not true orderflow.\n'
printf -- '- Paper/live launch still requires explicit Yuji approval.\n'
