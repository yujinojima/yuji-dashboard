#!/usr/bin/env bash
# Build a readable index of Pivot Bot Lab status snapshots. Local rendering only.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

SNAP_DIR="${1:-ai-core/plays/outputs/status/snapshots}"
OUT="${2:-$SNAP_DIR/index.md}"

mkdir -p "$SNAP_DIR"

python3 - <<'PY' "$SNAP_DIR" "$OUT"
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

snap_dir = Path(sys.argv[1])
out = Path(sys.argv[2])
files = sorted(
    [p for p in snap_dir.glob("pivot-bot-lab-status-*.json") if p.name != "latest.json"],
    reverse=True,
)

rows = []
for p in files[:25]:
    try:
        d = json.loads(p.read_text())
    except Exception as exc:
        rows.append({"file": p.name, "error": str(exc)})
        continue
    md = p.with_suffix(".md")
    rows.append({
        "file": p.name,
        "md": md.name if md.exists() else "",
        "generated": d.get("generated_at_utc", ""),
        "head": d.get("git_head", ""),
        "status": d.get("status", ""),
        "blockers": ", ".join(d.get("blockers") or ["none"]),
        "warnings": ", ".join(d.get("warnings") or ["none"]),
    })

now = datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")
lines = [
    "# Pivot Bot Lab snapshot index",
    "",
    f"Generated UTC: {now}",
    f"Snapshot directory: `{snap_dir}`",
    "",
    "## Latest pointers",
    "",
    f"- latest JSON: `{'latest.json' if (snap_dir / 'latest.json').exists() else 'missing'}`",
    f"- latest Markdown: `{'latest.md' if (snap_dir / 'latest.md').exists() else 'missing'}`",
    "",
    "## Recent snapshots",
    "",
]

if not rows:
    lines.append("- no timestamped snapshots found")
else:
    lines.extend([
        "| JSON | Markdown | Generated UTC | Git | Status | Blockers | Warnings |",
        "|---|---|---|---|---|---|---|",
    ])
    for r in rows:
        if "error" in r:
            lines.append(f"| `{r['file']}` |  |  |  | parse_error | `{r['error']}` |  |")
        else:
            lines.append(
                f"| `{r['file']}` | `{r['md']}` | {r['generated']} | `{r['head']}` | `{r['status']}` | `{r['blockers']}` | `{r['warnings']}` |"
            )

lines.extend([
    "",
    "## Notes",
    "",
    "- This is a read-only local index; it does not refresh data, trade, use keys, start containers, or clean Git.",
    "- Snapshot JSON files are the source of truth for each historical point-in-time record.",
])

out.write_text("\n".join(lines) + "\n", encoding="utf-8")
print("\n".join(lines))
PY

printf '\nWrote snapshot index: %s\n' "$OUT"
