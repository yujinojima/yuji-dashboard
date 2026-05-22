#!/usr/bin/env python3
"""Render a local Pivot Bot Lab HTML status dashboard.

Local file rendering only: no network, no trading, no keys, no containers.
"""
from __future__ import annotations

import argparse
import csv
import html
import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[5]
DEFAULT_OUT = REPO_ROOT / "ai-core/plays/outputs/status/pivot-bot-lab-status.html"
CONFLUENCE_CSV = REPO_ROOT / "ai-core/plays/outputs/strategy-check/pivot-indicator-orderflow-confluence.csv"
CONFLUENCE_MD = REPO_ROOT / "ai-core/plays/outputs/strategy-check/pivot-indicator-orderflow-confluence.md"
RUNBOOK = REPO_ROOT / "ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md"
SNAPSHOT_INDEX = REPO_ROOT / "ai-core/plays/outputs/status/snapshots/index.md"
SNAPSHOT_LATEST_JSON = REPO_ROOT / "ai-core/plays/outputs/status/snapshots/latest.json"
SNAPSHOT_LATEST_MD = REPO_ROOT / "ai-core/plays/outputs/status/snapshots/latest.md"
REFRESH_PREFLIGHT = REPO_ROOT / "ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh"
BRIEFING = REPO_ROOT / "ai-core/millionaire/agents/bot-lab/bin/briefing.sh"
STATUS_JSON_WRITER = REPO_ROOT / "ai-core/millionaire/agents/bot-lab/bin/write-status-json.py"
STATUS_JSON = REPO_ROOT / "ai-core/millionaire/state/bot-lab/status.json"


def run(cmd: list[str]) -> tuple[int, str]:
    proc = subprocess.run(cmd, cwd=REPO_ROOT, text=True, capture_output=True, check=False)
    return proc.returncode, (proc.stdout + proc.stderr).strip()


def latest_commits(limit: int = 6) -> str:
    rc, out = run(["git", "log", "--oneline", f"-{limit}"])
    return out if rc == 0 else "unavailable"


def read_confluence() -> list[dict[str, str]]:
    if not CONFLUENCE_CSV.exists():
        return []
    with CONFLUENCE_CSV.open(newline="", encoding="utf-8") as fh:
        return list(csv.DictReader(fh))


def is_stale(rows: list[dict[str, str]]) -> bool:
    return any(str(row.get("stale_data", "")).lower() == "true" for row in rows)


def status_badge(label: str, ok: bool, warn: bool = False) -> str:
    cls = "warn" if warn else ("ok" if ok else "block")
    icon = "⚠️" if warn else ("✅" if ok else "🛑")
    return f'<span class="badge {cls}">{icon} {html.escape(label)}</span>'


def warning_list(warnings: list[str]) -> str:
    if not warnings:
        return '<p>none</p>'
    items = ''.join(f'<li><code>{html.escape(w)}</code></li>' for w in warnings)
    return f'<ul class="warn">{items}</ul>'


def confluence_table(rows: list[dict[str, str]]) -> str:
    if not rows:
        return '<p class="warn">No confluence CSV found.</p>'
    cols = ["pair", "latest_candle_utc", "candle_age_days", "stale_data", "classification", "confluence_score", "caution_score", "rsi14", "volume_ratio", "adx14", "fib_zone", "proxy_confirmation_count", "proxy_filter_count"]
    head = "".join(f"<th>{html.escape(c)}</th>" for c in cols)
    body = []
    for row in rows:
        stale = str(row.get("stale_data", "")).lower() == "true"
        tr_cls = "stale" if stale else "fresh"
        tds = "".join(f"<td>{html.escape(str(row.get(c, ''))[:80])}</td>" for c in cols)
        body.append(f'<tr class="{tr_cls}">{tds}</tr>')
    return f"<table><thead><tr>{head}</tr></thead><tbody>{''.join(body)}</tbody></table>"


def read_status_json() -> dict[str, Any]:
    run(["python3", str(STATUS_JSON_WRITER.relative_to(REPO_ROOT)), "--output", str(STATUS_JSON.relative_to(REPO_ROOT))])
    if STATUS_JSON.exists():
        return json.loads(STATUS_JSON.read_text(encoding="utf-8"))
    return {}


def render(out: Path) -> None:
    status_json = read_status_json()
    rows = read_confluence()
    stale = is_stale(rows)
    checks = status_json.get("checks", {})
    doctor_rc = 0 if checks.get("doctor", {}).get("ok") else 1
    audit_rc = 0 if checks.get("audit", {}).get("ok") else 1
    gate_rc = 0 if checks.get("readiness", {}).get("ok") else 1
    git_warn = bool(checks.get("git_health", {}).get("warn"))
    git_ok = bool(checks.get("git_health", {}).get("ok"))
    warnings = status_json.get("warnings") or []
    gate_out = "\n".join(checks.get("readiness", {}).get("stdout_tail", []))
    generated = datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")
    blocker = ", ".join(status_json.get("blockers") or []) or ("Stale local OHLCV/confluence data blocks current-market paper readiness." if stale else "No stale confluence blocker detected.")
    next_action = status_json.get("next_action") or ('Run refresh approval preflight, approve scoped Binance 4h data refresh if desired, then run post-refresh pipeline.' if stale else 'Prepare explicit paper dry-run approval packet.')
    html_doc = f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Pivot Bot Lab Status</title>
<style>
:root {{ color-scheme: dark; --bg:#0b1020; --panel:#121a2f; --muted:#93a4bd; --text:#eef4ff; --ok:#31d07d; --warn:#ffd166; --block:#ff5c7a; --line:#24324f; }}
body {{ margin:0; font-family: ui-sans-serif, system-ui, -apple-system, Segoe UI, sans-serif; background:linear-gradient(135deg,#0b1020,#12172a); color:var(--text); }}
main {{ max-width:1200px; margin:0 auto; padding:32px; }}
h1 {{ margin:0 0 8px; font-size:32px; }}
h2 {{ margin-top:28px; }}
.sub {{ color:var(--muted); margin-bottom:24px; }}
.grid {{ display:grid; grid-template-columns: repeat(auto-fit,minmax(240px,1fr)); gap:16px; }}
.card {{ background:rgba(18,26,47,.92); border:1px solid var(--line); border-radius:18px; padding:18px; box-shadow:0 12px 32px rgba(0,0,0,.25); }}
.badge {{ display:inline-block; padding:8px 12px; border-radius:999px; font-weight:700; margin:4px 8px 4px 0; }}
.badge.ok {{ background:rgba(49,208,125,.12); color:var(--ok); border:1px solid rgba(49,208,125,.35); }}
.badge.block {{ background:rgba(255,92,122,.12); color:var(--block); border:1px solid rgba(255,92,122,.35); }}
.badge.warn {{ background:rgba(255,209,102,.12); color:var(--warn); border:1px solid rgba(255,209,102,.35); }}
.warn {{ color:var(--warn); }}
.block-text {{ color:var(--block); font-weight:700; }}
pre {{ white-space:pre-wrap; overflow:auto; background:#070b16; border:1px solid var(--line); border-radius:12px; padding:14px; color:#dce8ff; }}
table {{ width:100%; border-collapse:collapse; font-size:13px; overflow:hidden; border-radius:12px; }}
th,td {{ border-bottom:1px solid var(--line); padding:8px 10px; text-align:left; }}
th {{ color:#b7c7df; background:#10182b; }}
tr.stale td {{ background:rgba(255,92,122,.08); }}
code {{ color:#b8e1ff; }}
</style>
</head>
<body>
<main>
<h1>Pivot Bot Lab Status</h1>
<div class="sub">Generated UTC: <code>{generated}</code> · local inspection only · no trading/network/keys/containers</div>

<div class="grid">
  <section class="card"><h2>Health</h2>{status_badge('Doctor', doctor_rc == 0)}{status_badge('Script audit', audit_rc == 0)}{status_badge('Git health', git_ok, git_warn)}{status_badge('Paper readiness', gate_rc == 0)}</section>
  <section class="card"><h2>Current blocker</h2><p class="{'block-text' if status_json.get('status') == 'blocked' else ''}">{html.escape(blocker)}</p><p>Status JSON: <code>{html.escape(status_json.get('status', 'unknown'))}</code></p></section>
  <section class="card"><h2>Status warnings</h2>{warning_list(warnings)}</section>
  <section class="card"><h2>Recommended next move</h2><p>{html.escape(next_action)}</p></section>
</div>

<section class="card"><h2>Confluence snapshot</h2>{confluence_table(rows)}</section>

<section class="card"><h2>Safe commands</h2><pre>./ai-core/millionaire/agents/bot-lab/bin/briefing.sh
./ai-core/millionaire/agents/bot-lab/bin/audit-scripts.sh
./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh
./ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh
./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --dry-run
./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --dry-run
./ai-core/millionaire/agents/bot-lab/bin/status-board.sh</pre></section>

<section class="card"><h2>Snapshot archive</h2><ul><li>Index: <code>{html.escape(str(SNAPSHOT_INDEX.relative_to(REPO_ROOT)))}</code></li><li>Latest JSON: <code>{html.escape(str(SNAPSHOT_LATEST_JSON.relative_to(REPO_ROOT)))}</code></li><li>Latest Markdown: <code>{html.escape(str(SNAPSHOT_LATEST_MD.relative_to(REPO_ROOT)))}</code></li></ul><pre>./ai-core/millionaire/agents/bot-lab/bin/snapshot-status.sh
./ai-core/millionaire/agents/bot-lab/bin/snapshot-index.sh</pre></section>

<section class="card"><h2>Latest commits</h2><pre>{html.escape(latest_commits())}</pre></section>

<section class="card"><h2>Readiness gate output</h2><pre>{html.escape(gate_out)}</pre></section>

<section class="card"><h2>Boundaries</h2><ul><li>Quality tiers are observation labels, not execution proof.</li><li>Local orderflow proxy is OHLCV-derived, not true orderflow.</li><li>Paper/live launch still requires explicit Yuji approval.</li><li>Refresh runbook: <code>{html.escape(str(RUNBOOK.relative_to(REPO_ROOT)))}</code></li></ul></section>
</main>
</body>
</html>
"""
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(html_doc, encoding="utf-8")
    print(f"wrote dashboard: {out}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args()
    render(args.output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
