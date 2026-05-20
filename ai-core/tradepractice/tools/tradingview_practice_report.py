#!/usr/bin/env python3
"""TradingView live-practice combined report (research-only, no trade).

Stage 3 of the 2026-05-20 TradingView live-practice play. Joins entries from
the practice JSONL log with their allocator-merge decisions (or runs the
offline allocator on demand to fill in manual events) and emits both a JSON
report and a markdown report.

Safety boundary
---------------
Same as the practice logger: no live trades, no paper trades, no exchange or
wallet keys, no `.env` values, no network calls, no Freqtrade container
changes, no browser automation. The optional ``--enrich`` flag runs the
existing offline allocator subprocess; it never reaches an exchange or API.
"""

from __future__ import annotations

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

THIS_DIR = Path(__file__).resolve().parent
if str(THIS_DIR) not in sys.path:
    sys.path.insert(0, str(THIS_DIR))

import tradingview_practice_logger as tpl  # noqa: E402

DEFAULT_LOG = Path("ai-core/plays/outputs/tradingview-practice/practice-log.jsonl")
DEFAULT_JSON_OUT = Path("ai-core/plays/outputs/tradingview-practice/practice-report.json")
DEFAULT_MD_OUT = Path("ai-core/plays/outputs/tradingview-practice/practice-report.md")

REPORT_SCHEMA = "tradingview_practice_report.v1"
MODE_TAG = tpl.MODE_TAG


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Join TradingView practice events with allocator decisions and emit "
            "research-only JSON + markdown reports. Offline; no trading, no network."
        )
    )
    parser.add_argument(
        "--log",
        type=Path,
        default=DEFAULT_LOG,
        help=f"Practice JSONL log (default: {DEFAULT_LOG}).",
    )
    parser.add_argument(
        "--json-out",
        type=Path,
        default=DEFAULT_JSON_OUT,
        help=f"Combined report JSON output (default: {DEFAULT_JSON_OUT}).",
    )
    parser.add_argument(
        "--markdown-out",
        type=Path,
        default=DEFAULT_MD_OUT,
        help=f"Combined report markdown output (default: {DEFAULT_MD_OUT}).",
    )
    parser.add_argument(
        "--enrich",
        action="store_true",
        help=(
            "Opt-in: for events that don't have an allocator_merge block, "
            "run the offline allocator subprocess and join its decision. "
            "Does not modify the practice log."
        ),
    )
    parser.add_argument(
        "--allocator-script",
        type=Path,
        default=tpl.DEFAULT_ALLOCATOR_SCRIPT,
        help=f"Allocator script (default: {tpl.DEFAULT_ALLOCATOR_SCRIPT}).",
    )
    parser.add_argument(
        "--allocator-mapping",
        type=Path,
        default=tpl.DEFAULT_ALLOCATOR_MAPPING,
        help=f"Allocator mapping JSON (default: {tpl.DEFAULT_ALLOCATOR_MAPPING}).",
    )
    parser.add_argument(
        "--allocator-performance",
        type=Path,
        default=tpl.DEFAULT_ALLOCATOR_PERF,
        help=f"Allocator performance CSV (default: {tpl.DEFAULT_ALLOCATOR_PERF}).",
    )
    parser.add_argument(
        "--allocator-scores",
        type=Path,
        default=tpl.DEFAULT_ALLOCATOR_SCORES,
        help=f"Allocator scores CSV (default: {tpl.DEFAULT_ALLOCATOR_SCORES}).",
    )
    parser.add_argument(
        "--strategy-class",
        default=None,
        help="Optional strategy_class filter for enrichment.",
    )
    parser.add_argument(
        "--allocator-timeout-seconds",
        type=int,
        default=60,
        help="Timeout for allocator subprocess (default: 60).",
    )
    parser.add_argument(
        "--stdout-format",
        choices=["json", "markdown", "summary", "none"],
        default="summary",
        help="What to print to stdout (default: summary).",
    )
    return parser.parse_args(argv)


def _flat_row(event: dict[str, Any]) -> dict[str, Any]:
    inp = event.get("input", {}) or {}
    obs = inp.get("observations", {}) or {}
    alloc = event.get("allocator", {}) or {}
    merge_meta = event.get("allocator_merge") or None
    decision = alloc.get("allocator_decision")
    return {
        "mode": event.get("mode"),
        "logged_at": event.get("logged_at"),
        "ts": inp.get("ts"),
        "source": inp.get("source"),
        "symbol": inp.get("symbol"),
        "pair": inp.get("pair"),
        "timeframe": inp.get("timeframe"),
        "trend_vs_range": obs.get("trend_vs_range"),
        "volatility_compression_expansion": obs.get("volatility_compression_expansion"),
        "relative_strength_vs_btc_eth": obs.get("relative_strength_vs_btc_eth"),
        "reclaim_breakdown": obs.get("reclaim_breakdown"),
        "liquidity_sweep_fakeout_proxy": obs.get("liquidity_sweep_fakeout_proxy"),
        "notes": obs.get("notes"),
        "strategy_candidate": alloc.get("strategy_candidate"),
        "prim_proxy": alloc.get("prim_proxy"),
        "allocator_decision": decision if decision is not None else "pending_merge",
        "decision_source": (
            "enriched_at_report_time"
            if merge_meta and merge_meta.get("enriched_at_report_time")
            else "allocator_merge"
            if merge_meta
            else "manual_placeholder"
        ),
        "confidence": alloc.get("confidence"),
        "reason": alloc.get("reason"),
        "execution_decision": alloc.get("execution_decision"),
        "would_allow_research_gate": alloc.get("would_allow_research_gate"),
        "no_trade_boundary": alloc.get("no_trade_boundary"),
        "boost_match_count": (alloc.get("state_match") or {}).get("boost_match_count"),
        "filter_match_count": (alloc.get("state_match") or {}).get("filter_match_count"),
        "low_n_caveats": alloc.get("low_n_caveats"),
        "caveats": alloc.get("caveats"),
        "allocator_schema_version": (
            (event.get("allocator_merge") or {}).get("allocator_schema_version")
        ),
    }


def _enrich_event(
    event: dict[str, Any],
    args: argparse.Namespace,
) -> dict[str, Any]:
    inp = event.get("input") or {}
    if not isinstance(inp.get("pair"), str) or not isinstance(inp.get("timeframe"), str):
        return event
    fake_args = argparse.Namespace(
        allocator_script=args.allocator_script,
        allocator_mapping=args.allocator_mapping,
        allocator_performance=args.allocator_performance,
        allocator_scores=args.allocator_scores,
        allocator_timeout_seconds=args.allocator_timeout_seconds,
    )
    try:
        report = tpl.run_allocator_subprocess(data=inp, args=fake_args)
    except (
        FileNotFoundError,
        ValueError,
        RuntimeError,
        json.JSONDecodeError,
    ) as exc:
        event = dict(event)
        event["enrichment_error"] = str(exc)
        return event
    merged = tpl.merge_allocator_into_event(
        dict(event),
        report,
        pair=str(inp.get("pair", "")),
        timeframe=str(inp.get("timeframe", "")),
        strategy_class=args.strategy_class,
    )
    if merged.get("allocator_merge"):
        merged["allocator_merge"] = dict(merged["allocator_merge"])
        merged["allocator_merge"]["enriched_at_report_time"] = True
    return merged


def build_report(args: argparse.Namespace) -> dict[str, Any]:
    events = tpl.read_existing_events(args.log)
    rows: list[dict[str, Any]] = []
    enriched_count = 0
    for event in events:
        working = event
        if args.enrich and not event.get("allocator_merge"):
            working = _enrich_event(event, args)
            if working.get("allocator_merge"):
                enriched_count += 1
        rows.append(_flat_row(working))
    return {
        "schema_version": REPORT_SCHEMA,
        "generated_at_utc": datetime.now(timezone.utc)
        .replace(microsecond=0)
        .isoformat(),
        "play_id": "2026-05-20-tradingview-live-practice",
        "stage": "stage3_practice_allocator_combined_report",
        "research_only": True,
        "mode": MODE_TAG,
        "safety_boundary": {
            "places_trades": False,
            "changes_containers": False,
            "network_required": False,
            "paper_or_live_trading_approved": False,
            "browser_automation": False,
            "notes": (
                "Combined report from local JSONL practice log and offline allocator "
                "subprocess (when --enrich). No exchange, broker, wallet, or network "
                "activity is performed."
            ),
        },
        "input_paths": {
            "log": str(args.log),
            "allocator_script": str(args.allocator_script),
            "allocator_mapping": str(args.allocator_mapping),
            "allocator_performance": str(args.allocator_performance),
            "allocator_scores": str(args.allocator_scores),
        },
        "counts": {
            "events": len(events),
            "with_allocator_merge_before_enrich": sum(
                1 for e in events if e.get("allocator_merge")
            ),
            "enriched_in_this_report": enriched_count,
        },
        "rows": rows,
    }


def render_markdown(report: dict[str, Any]) -> str:
    rows = report.get("rows", [])
    counts = report.get("counts", {})
    lines = [
        "# TradingView practice ↔ allocator combined report",
        "",
        "- Play: `ai-core/plays/2026-05-20-tradingview-live-practice.md`",
        "- Stage: 3 — combined practice ↔ allocator report",
        f"- Schema: `{report.get('schema_version')}`",
        f"- Generated (UTC): `{report.get('generated_at_utc')}`",
        f"- Mode: `{report.get('mode')}`",
        f"- Events: {counts.get('events', 0)} "
        f"(pre-existing merges: {counts.get('with_allocator_merge_before_enrich', 0)}, "
        f"enriched this run: {counts.get('enriched_in_this_report', 0)})",
        "",
        "## Safety boundary",
        "",
        "- No live trades. No paper trades. No exchange or wallet keys.",
        "- No Freqtrade container restarts. No browser automation. No network calls.",
        "- Allocator joins are produced by the offline `state_aware_allocator.py` "
        "subprocess against a synthetic single-row label CSV.",
        "",
        "## Event ↔ decision rows",
        "",
    ]
    if not rows:
        lines.append("_No practice events to report yet._")
        return "\n".join(lines) + "\n"

    header = [
        "Logged at",
        "TS",
        "Pair",
        "TF",
        "Trend",
        "Vol",
        "RS",
        "Reclaim",
        "Sweep",
        "Strategy",
        "Decision",
        "Conf",
        "Boost / Filter",
        "Source",
    ]
    lines.append("| " + " | ".join(header) + " |")
    lines.append("| " + " | ".join(["---"] * len(header)) + " |")
    for row in rows:
        boost = row.get("boost_match_count")
        filt = row.get("filter_match_count")
        bf = (
            f"{boost if boost is not None else '-'} / {filt if filt is not None else '-'}"
        )
        cells = [
            row.get("logged_at") or "",
            row.get("ts") or "",
            row.get("pair") or "",
            row.get("timeframe") or "",
            row.get("trend_vs_range") or "",
            row.get("volatility_compression_expansion") or "",
            row.get("relative_strength_vs_btc_eth") or "",
            row.get("reclaim_breakdown") or "",
            row.get("liquidity_sweep_fakeout_proxy") or "",
            row.get("strategy_candidate") or "",
            row.get("allocator_decision") or "",
            row.get("confidence") or "",
            bf,
            row.get("decision_source") or "",
        ]
        lines.append(
            "| " + " | ".join(str(c) if c is not None else "" for c in cells) + " |"
        )

    lines.extend(
        [
            "",
            "## No-trade boundary reminder",
            "",
            "Every row remains research-only. Paper or live trading is **not** approved "
            "and requires explicit Yuji sign-off on strategy class, config, dry-run/live "
            "mode, stake/wallet size, kill-switch rules, container behaviour, and "
            "notification routing.",
            "",
            "## Decision reasons",
            "",
        ]
    )
    for row in rows:
        reason = row.get("reason")
        if reason:
            lines.append(
                f"- `{row.get('logged_at')}` {row.get('pair')} {row.get('timeframe')} "
                f"{row.get('strategy_candidate')} → **{row.get('allocator_decision')}** — {reason}"
            )

    caveat_seen: set[str] = set()
    aggregated_caveats: list[str] = []
    for row in rows:
        for cav in row.get("caveats") or []:
            if cav not in caveat_seen:
                caveat_seen.add(cav)
                aggregated_caveats.append(cav)
    if aggregated_caveats:
        lines.extend(["", "## Caveats (deduplicated across events)", ""])
        for cav in aggregated_caveats:
            lines.append(f"- {cav}")

    return "\n".join(lines) + "\n"


def write_outputs(args: argparse.Namespace, report: dict[str, Any], md: str) -> None:
    args.json_out.parent.mkdir(parents=True, exist_ok=True)
    args.json_out.write_text(json.dumps(report, indent=2, sort_keys=True), encoding="utf-8")
    args.markdown_out.parent.mkdir(parents=True, exist_ok=True)
    args.markdown_out.write_text(md, encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    if not args.log.exists():
        print(f"error: practice log not found: {args.log}", file=sys.stderr)
        return 2
    report = build_report(args)
    md = render_markdown(report)
    write_outputs(args, report, md)
    if args.stdout_format == "json":
        print(json.dumps(report, indent=2, sort_keys=True))
    elif args.stdout_format == "markdown":
        print(md)
    elif args.stdout_format == "summary":
        print(
            json.dumps(
                {
                    "mode": MODE_TAG,
                    "json_out": str(args.json_out),
                    "markdown_out": str(args.markdown_out),
                    "counts": report.get("counts", {}),
                },
                sort_keys=True,
            )
        )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
