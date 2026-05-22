#!/usr/bin/env python3
"""Append validated PivotBreakout paper/TradingView observations to local logs.

Research-only helper. This tool does not start Freqtrade, place trades, use
exchange keys, or fetch network data.
"""
from __future__ import annotations

import argparse
import csv
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[3]
DEFAULT_TEMPLATE = REPO_ROOT / "ai-core/plays/outputs/observation/pivot-live-observation-template.json"
DEFAULT_JSONL = REPO_ROOT / "ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl"
DEFAULT_CSV = REPO_ROOT / "ai-core/plays/outputs/paper/pivot-paper-signals.csv"

ALLOWED_PAIRS = {"BTC/USDT", "ETH/USDT", "SOL/USDT"}
ALLOWED_TIMEFRAMES = {"4h"}
ALLOWED_TIERS = {"A+", "A", "B", "C", "D", None, ""}
CSV_FIELDS = [
    "observed_at_utc",
    "operator",
    "pair",
    "timeframe",
    "tradingview_url_or_chart_id",
    "candle_open_time_utc",
    "candle_close_time_utc",
    "pivot_breakout_signal_present",
    "signal_source",
    "breakout_level",
    "current_price",
    "candle_closed",
    "allocator_decision",
    "local_proxy_confirmation_count",
    "local_proxy_filter_count",
    "local_proxy_confirmed",
    "local_proxy_filtered",
    "local_proxy_conflicted",
    "quality_tier",
    "quality_tier_reason_codes",
    "manual_notes",
    "research_only",
    "paper_or_live_approved",
    "places_trades",
    "uses_network_or_exchange_api",
]


def utc_now() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def load_json(path: Path) -> dict[str, Any]:
    try:
        data = json.loads(path.read_text())
    except json.JSONDecodeError as exc:
        raise SystemExit(f"ERROR: invalid JSON in {path}: {exc}") from exc
    if not isinstance(data, dict):
        raise SystemExit(f"ERROR: expected JSON object in {path}")
    return data


def template_blank(template_path: Path) -> dict[str, Any]:
    template = load_json(template_path)
    blank = template.get("blank_manual_log_entry")
    if not isinstance(blank, dict):
        raise SystemExit(f"ERROR: template missing blank_manual_log_entry: {template_path}")
    return dict(blank)


def parse_value(raw: str) -> Any:
    lowered = raw.lower()
    if lowered == "true":
        return True
    if lowered == "false":
        return False
    if lowered in {"none", "null"}:
        return None
    if "," in raw:
        return [x.strip() for x in raw.split(",") if x.strip()]
    try:
        if "." in raw:
            return float(raw)
        return int(raw)
    except ValueError:
        return raw


def apply_setters(entry: dict[str, Any], setters: list[str]) -> None:
    for item in setters:
        if "=" not in item:
            raise SystemExit(f"ERROR: --set expects key=value, got: {item}")
        key, raw = item.split("=", 1)
        key = key.strip()
        if not key:
            raise SystemExit(f"ERROR: empty --set key in: {item}")
        entry[key] = parse_value(raw.strip())


def normalize_entry(entry: dict[str, Any]) -> dict[str, Any]:
    normalized = dict(entry)
    normalized.setdefault("schema_version", "pivot_paper_manual_observation.v1")
    if not normalized.get("observed_at_utc"):
        normalized["observed_at_utc"] = utc_now()
    normalized.setdefault("signal_source", "manual_tradingview_observation")
    normalized.setdefault("timeframe", "4h")
    normalized["research_only"] = True
    normalized["paper_or_live_approved"] = bool(normalized.get("paper_or_live_approved", False))
    normalized["places_trades"] = False
    normalized["uses_network_or_exchange_api"] = False
    normalized["active_config_touched"] = False
    normalized["network_backfill_used"] = False
    normalized["exchange_api_key_used"] = False
    normalized.setdefault("quality_tier_reason_codes", [])
    normalized.setdefault("local_proxy_reason_codes", [])
    normalized.setdefault("local_proxy_filter_codes", [])
    return normalized


def validate_entry(entry: dict[str, Any]) -> list[str]:
    errors: list[str] = []
    pair = entry.get("pair")
    timeframe = entry.get("timeframe")
    tier = entry.get("quality_tier")

    if pair not in ALLOWED_PAIRS:
        errors.append(f"pair must be one of {sorted(ALLOWED_PAIRS)}, got {pair!r}")
    if timeframe not in ALLOWED_TIMEFRAMES:
        errors.append(f"timeframe must be one of {sorted(ALLOWED_TIMEFRAMES)}, got {timeframe!r}")
    if tier not in ALLOWED_TIERS:
        errors.append(f"quality_tier must be A+/A/B/C/D or blank, got {tier!r}")

    for safety_key in [
        "research_only",
        "places_trades",
        "uses_network_or_exchange_api",
        "active_config_touched",
        "network_backfill_used",
        "exchange_api_key_used",
    ]:
        if safety_key == "research_only":
            if entry.get(safety_key) is not True:
                errors.append("research_only must be true")
        elif entry.get(safety_key) not in {False, None}:
            errors.append(f"{safety_key} must be false")

    if entry.get("paper_or_live_approved") is True:
        errors.append("manual observation logger does not accept paper_or_live_approved=true")

    return errors


def append_jsonl(path: Path, entry: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a", encoding="utf-8") as fh:
        fh.write(json.dumps(entry, sort_keys=True, separators=(",", ":")) + "\n")


def append_csv(path: Path, entry: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    exists = path.exists() and path.stat().st_size > 0
    with path.open("a", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=CSV_FIELDS)
        if not exists:
            writer.writeheader()
        row = {field: entry.get(field) for field in CSV_FIELDS}
        for key, value in list(row.items()):
            if isinstance(value, (list, dict)):
                row[key] = json.dumps(value, sort_keys=True)
        writer.writerow(row)


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, help="Observation JSON file. If omitted, starts from template blank entry.")
    parser.add_argument("--template", type=Path, default=DEFAULT_TEMPLATE, help="Template JSON with blank_manual_log_entry.")
    parser.add_argument("--jsonl", type=Path, default=DEFAULT_JSONL, help="Append JSONL output path.")
    parser.add_argument("--csv", type=Path, default=DEFAULT_CSV, help="Append CSV output path.")
    parser.add_argument("--no-csv", action="store_true", help="Only append JSONL.")
    parser.add_argument("--dry-run", action="store_true", help="Validate and print normalized entry without writing.")
    parser.add_argument("--print-template", action="store_true", help="Print a blank manual observation JSON and exit.")
    parser.add_argument("--set", action="append", default=[], metavar="KEY=VALUE", help="Override/add an entry field. Can be repeated.")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)

    if args.print_template:
        print(json.dumps(normalize_entry(template_blank(args.template)), indent=2, sort_keys=True))
        return 0

    entry = load_json(args.input) if args.input else template_blank(args.template)
    apply_setters(entry, args.set)
    entry = normalize_entry(entry)
    errors = validate_entry(entry)
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 2

    if args.dry_run:
        print(json.dumps(entry, indent=2, sort_keys=True))
        return 0

    append_jsonl(args.jsonl, entry)
    if not args.no_csv:
        append_csv(args.csv, entry)
    print(f"appended research-only observation: {args.jsonl}")
    if not args.no_csv:
        print(f"updated csv: {args.csv}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
