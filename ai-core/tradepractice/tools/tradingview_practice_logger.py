#!/usr/bin/env python3
"""TradingView live-practice logger (research-only, no trade).

Stage 1 of the 2026-05-20 TradingView live-practice play. This offline CLI
validates a TradingView-style market-state input, appends a research-only
practice event to a JSONL log, and refreshes a markdown summary.

Safety boundary
---------------
This tool never:
  * places trades or sends orders
  * talks to an exchange, broker, or wallet
  * starts/stops/reconfigures Freqtrade containers
  * uses API keys, .env values, or any network calls
  * automates a browser

Every event is tagged ``mode = "research_only_no_trade"`` and carries
allocator-decision placeholders so a later stage can merge real allocator
output without changing the schema.
"""

from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

MODE_TAG = "research_only_no_trade"

REQUIRED_TOP_LEVEL_KEYS = ("ts", "source", "symbol", "pair", "timeframe", "observations")
REQUIRED_OBSERVATION_KEYS = (
    "trend_vs_range",
    "volatility_compression_expansion",
    "relative_strength_vs_btc_eth",
    "reclaim_breakdown",
    "liquidity_sweep_fakeout_proxy",
)
OPTIONAL_OBSERVATION_KEYS = ("notes",)

ALLOWED_LABELS: dict[str, frozenset[str]] = {
    "trend_vs_range": frozenset({"trend_up", "trend_down", "range", "unknown"}),
    "volatility_compression_expansion": frozenset(
        {"compression", "normal_vol", "expansion", "high_vol", "unknown"}
    ),
    "relative_strength_vs_btc_eth": frozenset(
        {"outperform", "inline", "underperform", "strong_underperform", "unknown"}
    ),
    "reclaim_breakdown": frozenset({"reclaim", "breakdown", "none", "unknown"}),
    "liquidity_sweep_fakeout_proxy": frozenset(
        {
            "upside_breakout",
            "downside_breakdown",
            "upside_sweep_reject",
            "downside_sweep_reject",
            "none",
            "unknown",
        }
    ),
}

ALLOCATOR_PLACEHOLDERS: dict[str, Any] = {
    "strategy_candidate": None,
    "prim_proxy": None,
    "allocator_decision": None,
    "reason": None,
    "confidence": None,
    "no_trade_boundary": (
        "research_only; no live or paper trade; allocator decision must be merged offline"
    ),
}

DEFAULT_LOG_PATH = Path("ai-core/plays/outputs/tradingview-practice/practice-log.jsonl")
DEFAULT_SUMMARY_PATH = Path("ai-core/plays/notes/2026-05-20-tradingview-live-practice.md")


@dataclass(frozen=True)
class ValidationResult:
    ok: bool
    errors: tuple[str, ...]


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Append a research-only TradingView practice event to the JSONL log "
            "and refresh the markdown summary. No trading, no network, no secrets."
        )
    )
    parser.add_argument(
        "--input",
        "-i",
        type=Path,
        required=True,
        help="Path to a TradingView-style market-state input JSON file.",
    )
    parser.add_argument(
        "--log",
        type=Path,
        default=DEFAULT_LOG_PATH,
        help=f"JSONL practice log path (default: {DEFAULT_LOG_PATH}).",
    )
    parser.add_argument(
        "--summary",
        type=Path,
        default=DEFAULT_SUMMARY_PATH,
        help=f"Markdown summary path (default: {DEFAULT_SUMMARY_PATH}).",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Validate the input and print the event without writing files.",
    )
    return parser.parse_args(argv)


def load_input(path: Path) -> dict[str, Any]:
    if not path.exists():
        raise FileNotFoundError(f"Input file not found: {path}")
    with path.open("r", encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, dict):
        raise ValueError("Input JSON must be an object at the top level.")
    return data


def validate_input(data: dict[str, Any]) -> ValidationResult:
    errors: list[str] = []

    for key in REQUIRED_TOP_LEVEL_KEYS:
        if key not in data:
            errors.append(f"missing required top-level key: {key}")

    observations = data.get("observations")
    if observations is None:
        return ValidationResult(ok=False, errors=tuple(errors))
    if not isinstance(observations, dict):
        errors.append("observations must be an object")
        return ValidationResult(ok=False, errors=tuple(errors))

    for key in REQUIRED_OBSERVATION_KEYS:
        if key not in observations:
            errors.append(f"missing required observation: {key}")
            continue
        value = observations[key]
        if not isinstance(value, str):
            errors.append(f"observation {key} must be a string, got {type(value).__name__}")
            continue
        allowed = ALLOWED_LABELS[key]
        if value not in allowed:
            errors.append(
                f"observation {key}={value!r} not in allowed set {sorted(allowed)}"
            )

    for key in observations:
        if key not in REQUIRED_OBSERVATION_KEYS and key not in OPTIONAL_OBSERVATION_KEYS:
            errors.append(f"unknown observation key: {key}")

    ts = data.get("ts")
    if isinstance(ts, str):
        try:
            datetime.fromisoformat(ts.replace("Z", "+00:00"))
        except ValueError:
            errors.append(f"ts is not ISO-8601 parseable: {ts!r}")
    elif ts is not None:
        errors.append("ts must be an ISO-8601 string")

    for key in ("source", "symbol", "pair", "timeframe"):
        value = data.get(key)
        if value is not None and not isinstance(value, str):
            errors.append(f"{key} must be a string, got {type(value).__name__}")

    return ValidationResult(ok=not errors, errors=tuple(errors))


def build_event(data: dict[str, Any]) -> dict[str, Any]:
    return {
        "mode": MODE_TAG,
        "logged_at": datetime.now(timezone.utc).isoformat(timespec="seconds").replace(
            "+00:00", "Z"
        ),
        "input": data,
        "allocator": dict(ALLOCATOR_PLACEHOLDERS),
    }


def append_event(event: dict[str, Any], log_path: Path) -> None:
    log_path.parent.mkdir(parents=True, exist_ok=True)
    with log_path.open("a", encoding="utf-8") as f:
        f.write(json.dumps(event, sort_keys=True) + "\n")


def read_existing_events(log_path: Path) -> list[dict[str, Any]]:
    if not log_path.exists():
        return []
    events: list[dict[str, Any]] = []
    with log_path.open("r", encoding="utf-8") as f:
        for line in f:
            stripped = line.strip()
            if not stripped:
                continue
            try:
                events.append(json.loads(stripped))
            except json.JSONDecodeError:
                continue
    return events


def render_summary(events: list[dict[str, Any]], log_path: Path) -> str:
    header = [
        "# TradingView Live-Practice — Stage 1 (research-only)",
        "",
        "- Play: `ai-core/plays/2026-05-20-tradingview-live-practice.md`",
        "- Stage: 1 — input schema + practice logger",
        "- Mode: `research_only_no_trade` (offline; no exchange, network, container, or browser actions)",
        f"- Log: `{log_path.as_posix()}`",
        f"- Event count: {len(events)}",
        "",
        "## Safety boundary",
        "",
        "- No live trades.",
        "- No paper trades without explicit Yuji approval (strategy class, config, dry-run/live mode, stake, kill-switch, container behaviour, notification routing).",
        "- No exchange or wallet keys, no `.env` values, no API calls.",
        "- No Freqtrade container restarts.",
        "- No browser automation.",
        "",
        "## Allocator-decision placeholders",
        "",
        "Each event carries placeholders so a later stage can merge state-aware allocator output without changing the schema:",
        "",
        "- `strategy_candidate`",
        "- `prim_proxy`",
        "- `allocator_decision`",
        "- `reason`",
        "- `confidence`",
        "- `no_trade_boundary`",
        "",
        "## Recent practice events",
        "",
    ]

    if not events:
        header.append("_No practice events logged yet._")
        return "\n".join(header) + "\n"

    table = [
        "| Logged at (UTC) | TS | Symbol | Pair | TF | Trend | Vol | RS | Reclaim | Sweep | Decision | Mode |",
        "|---|---|---|---|---|---|---|---|---|---|---|---|",
    ]
    for event in events[-25:]:
        inp = event.get("input", {})
        obs = inp.get("observations", {})
        decision = event.get("allocator", {}).get("allocator_decision")
        table.append(
            "| "
            + " | ".join(
                str(value if value is not None else "")
                for value in (
                    event.get("logged_at", ""),
                    inp.get("ts", ""),
                    inp.get("symbol", ""),
                    inp.get("pair", ""),
                    inp.get("timeframe", ""),
                    obs.get("trend_vs_range", ""),
                    obs.get("volatility_compression_expansion", ""),
                    obs.get("relative_strength_vs_btc_eth", ""),
                    obs.get("reclaim_breakdown", ""),
                    obs.get("liquidity_sweep_fakeout_proxy", ""),
                    decision if decision is not None else "pending_merge",
                    event.get("mode", ""),
                )
            )
            + " |"
        )

    return "\n".join(header + table) + "\n"


def write_summary(summary: str, summary_path: Path) -> None:
    summary_path.parent.mkdir(parents=True, exist_ok=True)
    summary_path.write_text(summary, encoding="utf-8")


def run(args: argparse.Namespace) -> int:
    try:
        data = load_input(args.input)
    except (FileNotFoundError, ValueError, json.JSONDecodeError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    result = validate_input(data)
    if not result.ok:
        print("error: invalid TradingView state input:", file=sys.stderr)
        for err in result.errors:
            print(f"  - {err}", file=sys.stderr)
        return 3

    event = build_event(data)

    if args.dry_run:
        print(json.dumps(event, indent=2, sort_keys=True))
        return 0

    append_event(event, args.log)
    events = read_existing_events(args.log)
    summary = render_summary(events, args.log)
    write_summary(summary, args.summary)

    print(
        json.dumps(
            {
                "mode": MODE_TAG,
                "log": args.log.as_posix(),
                "summary": args.summary.as_posix(),
                "events_total": len(events),
            },
            sort_keys=True,
        )
    )
    return 0


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    return run(args)


if __name__ == "__main__":
    raise SystemExit(main())
