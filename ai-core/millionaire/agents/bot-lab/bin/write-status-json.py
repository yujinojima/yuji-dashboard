#!/usr/bin/env python3
"""Write machine-readable Pivot Bot Lab status JSON.

Local inspection only: no network, no trading, no keys, no containers.
"""
from __future__ import annotations

import argparse
import csv
import json
import subprocess
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[5]
DEFAULT_OUTPUT = REPO_ROOT / "ai-core/millionaire/state/bot-lab/status.json"
CONFLUENCE_CSV = REPO_ROOT / "ai-core/plays/outputs/strategy-check/pivot-indicator-orderflow-confluence.csv"
DASHBOARD_HTML = REPO_ROOT / "ai-core/plays/outputs/status/pivot-bot-lab-status.html"
RUNBOOK = REPO_ROOT / "ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md"

COMMANDS = {
    "doctor": ["./ai-core/millionaire/agents/bot-lab/bin/doctor.sh"],
    "audit": ["./ai-core/millionaire/agents/bot-lab/bin/audit-scripts.sh"],
    "readiness": ["./ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh"],
    "git_health": ["./ai-core/millionaire/agents/bot-lab/bin/git-health.sh"],
}


def utc_now() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def run(cmd: list[str]) -> dict[str, Any]:
    proc = subprocess.run(cmd, cwd=REPO_ROOT, text=True, capture_output=True, check=False)
    return {
        "command": cmd,
        "returncode": proc.returncode,
        "ok": proc.returncode == 0,
        "warn": proc.returncode == 2,
        "stdout_tail": proc.stdout.strip().splitlines()[-20:],
        "stderr_tail": proc.stderr.strip().splitlines()[-20:],
    }


def git_head() -> str | None:
    proc = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=REPO_ROOT, text=True, capture_output=True, check=False)
    return proc.stdout.strip() if proc.returncode == 0 else None


def read_confluence() -> dict[str, Any]:
    if not CONFLUENCE_CSV.exists():
        return {"exists": False, "rows": [], "stale": None}
    rows: list[dict[str, str]] = []
    with CONFLUENCE_CSV.open(newline="", encoding="utf-8") as fh:
        for row in csv.DictReader(fh):
            rows.append(row)
    stale = any(str(row.get("stale_data", "")).lower() == "true" for row in rows)
    summary = [
        {
            "pair": row.get("pair"),
            "latest_candle_utc": row.get("latest_candle_utc"),
            "candle_age_days": float(row.get("candle_age_days") or 0),
            "stale_data": str(row.get("stale_data", "")).lower() == "true",
            "classification": row.get("classification"),
            "confluence_score": int(float(row.get("confluence_score") or 0)),
            "caution_score": int(float(row.get("caution_score") or 0)),
        }
        for row in rows
    ]
    return {"exists": True, "rows": summary, "stale": stale}


def derive_blocker(checks: dict[str, Any], confluence: dict[str, Any]) -> tuple[str, str, list[str], list[str]]:
    blockers: list[str] = []
    warnings: list[str] = []
    if not checks["doctor"]["ok"]:
        blockers.append("doctor_failed")
    if not checks["audit"]["ok"]:
        blockers.append("script_audit_failed")
    if confluence.get("stale") is True:
        blockers.append("stale_local_ohlcv_confluence")
    if checks.get("git_health", {}).get("warn"):
        warnings.append("git_maintenance_warn")
    elif not checks.get("git_health", {}).get("ok"):
        warnings.append("git_health_failed")
    if not checks["readiness"]["ok"] and not blockers:
        blockers.append("paper_readiness_gate_blocked")

    if blockers:
        return (
            "blocked",
            "Run refresh approval preflight; if Yuji approves, refresh Binance 4h BTC/ETH/SOL and run post-refresh pipeline.",
            blockers,
            warnings,
        )
    return ("ready_for_approval_decision", "Prepare explicit paper dry-run approval packet.", [], warnings)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()

    checks = {name: run(cmd) for name, cmd in COMMANDS.items()}
    confluence = read_confluence()
    status, next_action, blockers, warnings = derive_blocker(checks, confluence)

    payload = {
        "schema_version": "pivot_bot_lab_status.v1",
        "generated_at_utc": utc_now(),
        "repo_root": str(REPO_ROOT),
        "git_head": git_head(),
        "status": status,
        "blockers": blockers,
        "warnings": warnings,
        "next_action": next_action,
        "checks": checks,
        "confluence": confluence,
        "artifacts": {
            "dashboard_html": str(DASHBOARD_HTML.relative_to(REPO_ROOT)),
            "refresh_runbook": str(RUNBOOK.relative_to(REPO_ROOT)),
        },
        "safety_boundary": {
            "local_inspection_only": True,
            "starts_trading": False,
            "uses_exchange_keys": False,
            "starts_containers": False,
            "runs_network_refresh": False,
        },
    }

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"wrote status json: {args.output}")
    print(f"status={status} blockers={','.join(blockers) if blockers else 'none'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
