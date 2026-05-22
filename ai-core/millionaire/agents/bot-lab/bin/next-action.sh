#!/usr/bin/env bash
# Print the concise Pivot Bot Lab next action. Local status rendering only.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

STATUS_JSON_WRITER="./ai-core/millionaire/agents/bot-lab/bin/write-status-json.py"
STATUS_JSON="ai-core/millionaire/state/bot-lab/status.json"

python3 "$STATUS_JSON_WRITER" --output "$STATUS_JSON" >/tmp/pivot-next-action-status-json.log 2>&1

python3 - <<'PY' "$STATUS_JSON"
import json
import sys
from pathlib import Path

d = json.loads(Path(sys.argv[1]).read_text())
blockers = d.get("blockers") or []
warnings = d.get("warnings") or []
checks = d.get("checks", {})

def state(name: str) -> str:
    c = checks.get(name, {})
    if c.get("warn"):
        return "warn"
    if c.get("ok"):
        return "pass"
    return "fail"

print("# Pivot Bot Lab next action")
print()
print(f"status: {d.get('status', 'unknown')}")
print(f"blockers: {', '.join(blockers) if blockers else 'none'}")
print(f"warnings: {', '.join(warnings) if warnings else 'none'}")
print(f"doctor: {state('doctor')} | audit: {state('audit')} | git: {state('git_health')} | paper: {state('readiness')}")
print()
print("next:")
print(d.get("next_action", "unknown"))
print()
print("start commands:")
print("./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh")
print("./ai-core/millionaire/agents/bot-lab/bin/smoke.sh")
PY
