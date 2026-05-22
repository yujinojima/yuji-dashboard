#!/usr/bin/env bash
# Generate a concise Pivot Bot Lab handoff. Local rendering only.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

STATUS_JSON_WRITER="./ai-core/millionaire/agents/bot-lab/bin/write-status-json.py"
STATUS_JSON="ai-core/millionaire/state/bot-lab/status.json"
OUT="${1:-ai-core/plays/outputs/status/pivot-bot-lab-handoff.md}"

python3 "$STATUS_JSON_WRITER" --output "$STATUS_JSON" >/tmp/pivot-handoff-status-json.log 2>&1
mkdir -p "$(dirname "$OUT")"

python3 - <<'PY' "$STATUS_JSON" "$OUT"
import json
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

status_path = Path(sys.argv[1])
out = Path(sys.argv[2])
d = json.loads(status_path.read_text())
blockers = d.get("blockers") or []
warnings = d.get("warnings") or []
checks = d.get("checks", {})
confluence = d.get("confluence", {}).get("rows", [])

def ok(name: str) -> str:
    return "pass" if checks.get(name, {}).get("ok") else "fail"

head = subprocess.run(["git", "rev-parse", "--short", "HEAD"], text=True, capture_output=True, check=False).stdout.strip() or "unknown"
now = datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")
rows = "\n".join(
    f"- {r.get('pair')}: candle={r.get('latest_candle_utc')} age_days={r.get('candle_age_days')} stale={r.get('stale_data')} class={r.get('classification')} score={r.get('confluence_score')} caution={r.get('caution_score')}"
    for r in confluence
) or "- no confluence rows found"

text = f"""# Pivot Bot Lab handoff

Generated UTC: {now}
Git HEAD: {head}

## Current state

- status: `{d.get('status', 'unknown')}`
- blockers: `{', '.join(blockers) if blockers else 'none'}`
- warnings: `{', '.join(warnings) if warnings else 'none'}`
- next action: {d.get('next_action', 'unknown')}
- doctor: `{ok('doctor')}`
- script audit: `{ok('audit')}`
- git health: `{'warn' if checks.get('git_health', {}).get('warn') else ok('git_health')}`
- paper readiness: `{ok('readiness')}`

## Confluence snapshot

{rows}

## Start here

```bash
./ai-core/millionaire/agents/bot-lab/bin/briefing.sh
./ai-core/millionaire/agents/bot-lab/bin/smoke.sh
./ai-core/millionaire/agents/bot-lab/bin/status-board.sh
./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh
```

## Approval-gated next action

Do not run refresh unless Yuji explicitly approves this exact scope:

```text
I approve a network data refresh only for Binance BTC/USDT, ETH/USDT, SOL/USDT 4h OHLCV using the scoped Pivot refresh wrapper, for research/confluence checks only. No paper/live launch, no exchange keys, no active config edits, no container start/stop/restart.
```

After approval only:

```bash
cd /home/yuji/Desktop/YujiProject
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute
./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute
```

## Hard boundaries

- no paper/live launch without explicit Yuji approval
- no exchange/API keys
- no active config swaps
- no container start/stop/restart
- no network refresh/backfill without explicit approval
- no remote push
- local orderflow proxy is OHLCV-derived, not true orderflow
- quality tiers are observation/context labels only

## Artifacts

- status JSON: `ai-core/millionaire/state/bot-lab/status.json`
- dashboard: `ai-core/plays/outputs/status/pivot-bot-lab-status.html`
- snapshot index: `ai-core/plays/outputs/status/snapshots/index.md`
- latest snapshot JSON: `ai-core/plays/outputs/status/snapshots/latest.json`
- latest snapshot Markdown: `ai-core/plays/outputs/status/snapshots/latest.md`
- approval runbook: `ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md`
"""
out.write_text(text, encoding="utf-8")
print(text)
PY

printf '\nWrote handoff: %s\n' "$OUT"
