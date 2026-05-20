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
import csv
import json
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

MODE_TAG = "research_only_no_trade"

LABEL_CSV_HEADER = [
    "date",
    "exchange",
    "pair",
    "timeframe",
    "open",
    "high",
    "low",
    "close",
    "volume",
    "trend_vs_range",
    "volatility_compression_expansion",
    "relative_strength_vs_btc_eth",
    "reclaim_breakdown",
    "liquidity_sweep_fakeout_proxy",
    "state_key",
    "atr_pct",
    "atr_pct_rank_120",
    "bb_width_20",
    "bb_width_rank_120",
    "adx14",
    "ret_20",
    "ret_60",
    "rs_vs_btc_20",
    "rs_vs_eth_20",
]

DEFAULT_ALLOCATOR_SCRIPT = Path(
    "ai-core/tradepractice/tools/state_aware_allocator.py"
)
DEFAULT_ALLOCATOR_MAPPING = Path(
    "ai-core/plays/outputs/allocator/strategy_prim_map.json"
)
DEFAULT_ALLOCATOR_PERF = Path(
    "ai-core/plays/outputs/market-state-performance/prim-state-performance.csv"
)
DEFAULT_ALLOCATOR_SCORES = Path("data/primitive_scores.csv")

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
    parser.add_argument(
        "--allocator-merge",
        action="store_true",
        help=(
            "Opt-in: run the offline state-aware allocator using the TradingView "
            "input as a synthesized current-state override, then merge the matching "
            "decision into the practice event. Default off (manual placeholders)."
        ),
    )
    parser.add_argument(
        "--allocator-script",
        type=Path,
        default=DEFAULT_ALLOCATOR_SCRIPT,
        help=f"Path to state_aware_allocator.py (default: {DEFAULT_ALLOCATOR_SCRIPT}).",
    )
    parser.add_argument(
        "--allocator-mapping",
        type=Path,
        default=DEFAULT_ALLOCATOR_MAPPING,
        help=f"Strategy/prim mapping JSON (default: {DEFAULT_ALLOCATOR_MAPPING}).",
    )
    parser.add_argument(
        "--allocator-performance",
        type=Path,
        default=DEFAULT_ALLOCATOR_PERF,
        help=f"Prim-state performance CSV (default: {DEFAULT_ALLOCATOR_PERF}).",
    )
    parser.add_argument(
        "--allocator-scores",
        type=Path,
        default=DEFAULT_ALLOCATOR_SCORES,
        help=f"Primitive scores CSV (default: {DEFAULT_ALLOCATOR_SCORES}).",
    )
    parser.add_argument(
        "--strategy-class",
        default=None,
        help=(
            "Optional filter: only merge the allocator decision for this "
            "strategy_class (e.g. YujiPivotBreakoutStrategy). Default: merge all "
            "decisions matching the input pair+timeframe."
        ),
    )
    parser.add_argument(
        "--allocator-timeout-seconds",
        type=int,
        default=60,
        help="Timeout for the offline allocator subprocess (default: 60).",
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


def _read_mapping_timeframes(mapping_path: Path) -> list[str]:
    with mapping_path.open("r", encoding="utf-8") as f:
        mapping = json.load(f)
    timeframes: list[str] = []
    for strategy in mapping.get("strategies", []):
        tf = strategy.get("timeframe")
        if isinstance(tf, str) and tf not in timeframes:
            timeframes.append(tf)
    return timeframes


def _write_synthetic_label_csv(
    path: Path,
    *,
    pair: str | None,
    timeframe: str,
    observations: dict[str, Any] | None,
    ts: str | None,
) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(LABEL_CSV_HEADER)
        if observations is None or pair is None:
            return
        state_key = "|".join(
            str(observations.get(dim, "unknown") or "unknown")
            for dim in (
                "trend_vs_range",
                "volatility_compression_expansion",
                "relative_strength_vs_btc_eth",
                "reclaim_breakdown",
                "liquidity_sweep_fakeout_proxy",
            )
        )
        row: dict[str, str] = {col: "" for col in LABEL_CSV_HEADER}
        row.update(
            {
                "date": ts or "",
                "exchange": "tradingview_override",
                "pair": pair,
                "timeframe": timeframe,
                "trend_vs_range": str(observations.get("trend_vs_range", "unknown")),
                "volatility_compression_expansion": str(
                    observations.get("volatility_compression_expansion", "unknown")
                ),
                "relative_strength_vs_btc_eth": str(
                    observations.get("relative_strength_vs_btc_eth", "unknown")
                ),
                "reclaim_breakdown": str(observations.get("reclaim_breakdown", "none")),
                "liquidity_sweep_fakeout_proxy": str(
                    observations.get("liquidity_sweep_fakeout_proxy", "none")
                ),
                "state_key": state_key,
            }
        )
        writer.writerow([row[col] for col in LABEL_CSV_HEADER])


def run_allocator_subprocess(
    *,
    data: dict[str, Any],
    args: argparse.Namespace,
) -> dict[str, Any]:
    if not args.allocator_script.exists():
        raise FileNotFoundError(
            f"allocator script not found: {args.allocator_script}"
        )
    if not args.allocator_mapping.exists():
        raise FileNotFoundError(
            f"allocator mapping not found: {args.allocator_mapping}"
        )

    input_timeframe = str(data.get("timeframe", ""))
    input_pair = data.get("pair")
    if not input_timeframe:
        raise ValueError("allocator-merge requires a 'timeframe' on the input")
    if not isinstance(input_pair, str) or not input_pair:
        raise ValueError("allocator-merge requires a 'pair' on the input")

    mapping_timeframes = _read_mapping_timeframes(args.allocator_mapping)
    if not mapping_timeframes:
        raise ValueError(
            f"allocator mapping {args.allocator_mapping} declares no strategies/timeframes"
        )

    with tempfile.TemporaryDirectory(prefix="tv-practice-allocator-") as tmp:
        tmp_dir = Path(tmp)
        for tf in mapping_timeframes:
            target = tmp_dir / f"market-state-binance-{tf}.csv"
            if tf == input_timeframe:
                _write_synthetic_label_csv(
                    target,
                    pair=input_pair,
                    timeframe=tf,
                    observations=data.get("observations"),
                    ts=str(data.get("ts", "")),
                )
            else:
                _write_synthetic_label_csv(
                    target,
                    pair=None,
                    timeframe=tf,
                    observations=None,
                    ts=None,
                )
        cmd = [
            sys.executable,
            str(args.allocator_script),
            "--mapping",
            str(args.allocator_mapping),
            "--performance",
            str(args.allocator_performance),
            "--scores",
            str(args.allocator_scores),
            "--label-dir",
            str(tmp_dir),
            "--stdout-format",
            "json",
        ]
        completed = subprocess.run(  # noqa: S603 - controlled args, no shell
            cmd,
            capture_output=True,
            text=True,
            timeout=args.allocator_timeout_seconds,
            check=False,
        )
    if completed.returncode != 0:
        raise RuntimeError(
            "allocator subprocess failed (exit "
            f"{completed.returncode}): {completed.stderr.strip()[-500:]}"
        )
    stdout = completed.stdout.strip()
    if not stdout:
        raise RuntimeError("allocator subprocess produced empty stdout")
    return json.loads(stdout)


def select_allocator_decisions(
    report: dict[str, Any],
    *,
    pair: str,
    timeframe: str,
    strategy_class: str | None,
) -> list[dict[str, Any]]:
    decisions = report.get("decisions") or []
    matches: list[dict[str, Any]] = []
    for row in decisions:
        if row.get("pair") != pair:
            continue
        if str(row.get("timeframe")) != str(timeframe):
            continue
        if strategy_class and row.get("strategy_class") != strategy_class:
            continue
        matches.append(row)
    return matches


def _decision_to_merge_block(row: dict[str, Any]) -> dict[str, Any]:
    return {
        "strategy_candidate": row.get("strategy_class"),
        "prim_proxy": row.get("prim_proxy"),
        "allocator_decision": row.get("allocator_decision"),
        "reason": row.get("decision_reason"),
        "confidence": row.get("confidence"),
        "no_trade_boundary": (
            row.get("no_promotion_boundary")
            or "research_only; no live or paper trade; allocator merge offline"
        ),
        "execution_decision": row.get("execution_decision"),
        "would_allow_research_gate": row.get("would_allow_research_gate"),
        "state_match": row.get("state_match"),
        "low_n_caveats": row.get("low_n_caveats"),
        "caveats": row.get("caveats"),
    }


def merge_allocator_into_event(
    event: dict[str, Any],
    report: dict[str, Any],
    *,
    pair: str,
    timeframe: str,
    strategy_class: str | None,
) -> dict[str, Any]:
    matches = select_allocator_decisions(
        report,
        pair=pair,
        timeframe=timeframe,
        strategy_class=strategy_class,
    )
    safety = report.get("safety_boundary", {})
    merge_meta = {
        "merged_at": datetime.now(timezone.utc)
        .isoformat(timespec="seconds")
        .replace("+00:00", "Z"),
        "allocator_schema_version": report.get("schema_version"),
        "allocator_generated_at_utc": report.get("generated_at_utc"),
        "allocator_research_only": bool(report.get("research_only", True)),
        "allocator_safety_boundary": safety,
        "match_count": len(matches),
        "strategy_class_filter": strategy_class,
    }
    if not matches:
        event["allocator"] = dict(ALLOCATOR_PLACEHOLDERS)
        event["allocator"]["no_trade_boundary"] = (
            "research_only; no live or paper trade; allocator merge produced no "
            f"matching decision for pair={pair} timeframe={timeframe}"
        )
        event["allocator_merge"] = merge_meta
        return event
    if len(matches) == 1:
        event["allocator"] = _decision_to_merge_block(matches[0])
    else:
        event["allocator"] = _decision_to_merge_block(matches[0])
        event["allocator"]["merges"] = [_decision_to_merge_block(m) for m in matches]
    event["allocator_merge"] = merge_meta
    return event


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
    merged_count = sum(1 for e in events if e.get("allocator_merge"))
    header = [
        "# TradingView Live-Practice — Stages 1–2 (research-only)",
        "",
        "- Play: `ai-core/plays/2026-05-20-tradingview-live-practice.md`",
        "- Stages covered: 1 (input schema + manual practice log) and 2 (allocator-merge wiring)",
        "- Mode: `research_only_no_trade` (offline; no exchange, network, container, or browser actions)",
        f"- Log: `{log_path.as_posix()}`",
        f"- Event count: {len(events)} (allocator-merged: {merged_count})",
        "",
        "## Safety boundary",
        "",
        "- No live trades.",
        "- No paper trades without explicit Yuji approval (strategy class, config, dry-run/live mode, stake, kill-switch, container behaviour, notification routing).",
        "- No exchange or wallet keys, no `.env` values, no API calls.",
        "- No Freqtrade container restarts.",
        "- No browser automation.",
        "- Allocator-merge mode runs the offline `state_aware_allocator.py` as a subprocess against a synthetic single-row label CSV; no network, no live data fetch.",
        "",
        "## Modes",
        "",
        "- **Manual** (default): event is logged with `allocator.*` placeholders so allocator merge can happen later.",
        "- **Allocator-merge** (`--allocator-merge`): the logger synthesizes a one-row label CSV from the TradingView input, invokes `state_aware_allocator.py` offline, and merges the matching `strategy_class + pair + timeframe` decision into the event. Optional `--strategy-class` narrows the merge.",
        "",
        "## Allocator-decision fields",
        "",
        "Each event carries an `allocator` block (placeholders in manual mode, populated in merge mode) and, in merge mode, an `allocator_merge` audit block:",
        "",
        "- `strategy_candidate`",
        "- `prim_proxy`",
        "- `allocator_decision`",
        "- `reason`",
        "- `confidence`",
        "- `no_trade_boundary`",
        "- `execution_decision` (merge mode)",
        "- `would_allow_research_gate` (merge mode)",
        "- `state_match` / `caveats` / `low_n_caveats` (merge mode)",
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

    if args.allocator_merge:
        try:
            report = run_allocator_subprocess(data=data, args=args)
        except (
            FileNotFoundError,
            ValueError,
            RuntimeError,
            json.JSONDecodeError,
            subprocess.TimeoutExpired,
        ) as exc:
            print(f"error: allocator-merge failed: {exc}", file=sys.stderr)
            return 4
        event = merge_allocator_into_event(
            event,
            report,
            pair=str(data.get("pair", "")),
            timeframe=str(data.get("timeframe", "")),
            strategy_class=args.strategy_class,
        )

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
                "allocator_merged": bool(args.allocator_merge),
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
