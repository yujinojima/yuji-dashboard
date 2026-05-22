#!/usr/bin/env bash
# Snapshot Pivot Bot Lab status to timestamped JSON + Markdown artifacts.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

STATUS_JSON_WRITER="./ai-core/millionaire/agents/bot-lab/bin/write-status-json.py"
STATUS_JSON="ai-core/millionaire/state/bot-lab/status.json"
OUT_DIR="${1:-ai-core/plays/outputs/status/snapshots}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
JSON_OUT="$OUT_DIR/pivot-bot-lab-status-$STAMP.json"
MD_OUT="$OUT_DIR/pivot-bot-lab-status-$STAMP.md"
LATEST_JSON="$OUT_DIR/latest.json"
LATEST_MD="$OUT_DIR/latest.md"

python3 "$STATUS_JSON_WRITER" --output "$STATUS_JSON" >/tmp/pivot-snapshot-status-json.log 2>&1
mkdir -p "$OUT_DIR"
cp "$STATUS_JSON" "$JSON_OUT"
cp "$STATUS_JSON" "$LATEST_JSON"

python3 - <<'PY' "$JSON_OUT" "$MD_OUT"
import json
import sys
from pathlib import Path

data = json.loads(Path(sys.argv[1]).read_text())
out = Path(sys.argv[2])
checks = data.get("checks", {})
blockers = data.get("blockers") or []
warnings = data.get("warnings") or []
rows = data.get("confluence", {}).get("rows", [])

def state(name: str) -> str:
    c = checks.get(name, {})
    if c.get("warn"):
        return "warn"
    if c.get("ok"):
        return "pass"
    return "fail"

confluence = "\n".join(
    f"- {r.get('pair')}: candle={r.get('latest_candle_utc')} age_days={r.get('candle_age_days')} stale={r.get('stale_data')} class={r.get('classification')} score={r.get('confluence_score')} caution={r.get('caution_score')}"
    for r in rows
) or "- no confluence rows"

text = f"""# Pivot Bot Lab status snapshot

Generated UTC: {data.get('generated_at_utc')}
Git HEAD: `{data.get('git_head')}`

## State

- status: `{data.get('status')}`
- blockers: `{', '.join(blockers) if blockers else 'none'}`
- warnings: `{', '.join(warnings) if warnings else 'none'}`
- next action: {data.get('next_action')}

## Checks

- doctor: `{state('doctor')}`
- script audit: `{state('audit')}`
- git health: `{state('git_health')}`
- paper readiness: `{state('readiness')}`

## Confluence

{confluence}

## Safety boundary

- local inspection only: `{data.get('safety_boundary', {}).get('local_inspection_only')}`
- starts trading: `{data.get('safety_boundary', {}).get('starts_trading')}`
- uses exchange keys: `{data.get('safety_boundary', {}).get('uses_exchange_keys')}`
- starts containers: `{data.get('safety_boundary', {}).get('starts_containers')}`
- runs network refresh: `{data.get('safety_boundary', {}).get('runs_network_refresh')}`
"""
out.write_text(text, encoding="utf-8")
PY

cp "$MD_OUT" "$LATEST_MD"

printf '# Pivot Bot Lab status snapshot\n\n'
printf 'Wrote JSON: %s\n' "$JSON_OUT"
printf 'Wrote Markdown: %s\n' "$MD_OUT"
printf 'Updated latest JSON: %s\n' "$LATEST_JSON"
printf 'Updated latest Markdown: %s\n' "$LATEST_MD"
