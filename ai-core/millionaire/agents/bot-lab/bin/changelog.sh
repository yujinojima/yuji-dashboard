#!/usr/bin/env bash
# Generate local Pivot Bot Lab changelog/release notes.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

STATUS_JSON_WRITER="./ai-core/millionaire/agents/bot-lab/bin/write-status-json.py"
STATUS_JSON="ai-core/millionaire/state/bot-lab/status.json"
OUT="${1:-ai-core/plays/outputs/status/pivot-bot-lab-changelog.md}"
SINCE="${PIVOT_CHANGELOG_SINCE:-2026-05-22 20:00}"

python3 "$STATUS_JSON_WRITER" --output "$STATUS_JSON" >/tmp/pivot-changelog-status-json.log 2>&1
mkdir -p "$(dirname "$OUT")"

python3 - <<'PY' "$STATUS_JSON" "$OUT" "$SINCE"
import json
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

status_path = Path(sys.argv[1])
out = Path(sys.argv[2])
since = sys.argv[3]
d = json.loads(status_path.read_text())

def git(args: list[str]) -> str:
    proc = subprocess.run(["git", *args], text=True, capture_output=True, check=False)
    return proc.stdout.strip() if proc.returncode == 0 else ""

commits = git(["log", "--oneline", f"--since={since}", "--", "ai-core/millionaire/agents/bot-lab", "ai-core/plays/outputs/status", "ai-core/millionaire/state/bot-lab"]).splitlines()
if not commits:
    commits = git(["log", "--oneline", "-20", "--", "ai-core/millionaire/agents/bot-lab", "ai-core/plays/outputs/status", "ai-core/millionaire/state/bot-lab"]).splitlines()

features = []
tests = []
docs = []
other = []
for line in commits:
    msg = line.split(" ", 1)[1] if " " in line else line
    target = other
    if msg.startswith("feat"):
        target = features
    elif msg.startswith("test"):
        target = tests
    elif msg.startswith("docs"):
        target = docs
    target.append(line)

checks = d.get("checks", {})
blockers = d.get("blockers") or []
warnings = d.get("warnings") or []
now = datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")
head = git(["rev-parse", "--short", "HEAD"]) or "unknown"

def section(title: str, items: list[str]) -> str:
    body = "\n".join(f"- `{item.split(' ',1)[0]}` {item.split(' ',1)[1] if ' ' in item else ''}" for item in items) or "- none"
    return f"## {title}\n\n{body}\n"

text = f"""# Pivot Bot Lab changelog

Generated UTC: {now}
Git HEAD: `{head}`
Since: `{since}`

## Current shared state

- status: `{d.get('status', 'unknown')}`
- blockers: `{', '.join(blockers) if blockers else 'none'}`
- warnings: `{', '.join(warnings) if warnings else 'none'}`
- next action: {d.get('next_action', 'unknown')}
- doctor: `{'pass' if checks.get('doctor', {}).get('ok') else 'fail'}`
- script audit: `{'pass' if checks.get('audit', {}).get('ok') else 'fail'}`
- git health: `{'warn' if checks.get('git_health', {}).get('warn') else ('pass' if checks.get('git_health', {}).get('ok') else 'fail')}`
- paper readiness: `{'pass' if checks.get('readiness', {}).get('ok') else 'blocked'}`

{section('Features', features)}
{section('Tests / verification', tests)}
{section('Docs', docs)}
{section('Other commits', other)}
## Review notes

- All listed changes are local Bot Lab/status artifacts unless stated otherwise.
- Current paper-readiness remains blocked by stale local OHLCV/confluence data.
- Refresh requires Yuji's exact scoped approval text from `approval-packet.sh`.
- No live/paper launch, keys, active config edits, containers, or network refresh are included in this changelog generation.

## Snapshot archive

- snapshot index: `ai-core/plays/outputs/status/snapshots/index.md`
- latest snapshot JSON: `ai-core/plays/outputs/status/snapshots/latest.json`
- latest snapshot Markdown: `ai-core/plays/outputs/status/snapshots/latest.md`

## Useful commands

```bash
./ai-core/millionaire/agents/bot-lab/bin/smoke.sh
./ai-core/millionaire/agents/bot-lab/bin/handoff.sh
./ai-core/millionaire/agents/bot-lab/bin/snapshot-status.sh
./ai-core/millionaire/agents/bot-lab/bin/snapshot-index.sh
./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh
./ai-core/millionaire/agents/bot-lab/bin/status-board.sh
```
"""
out.write_text(text, encoding="utf-8")
print(text)
PY

printf '\nWrote changelog: %s\n' "$OUT"
