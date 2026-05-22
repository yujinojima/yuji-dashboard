#!/usr/bin/env python3
"""Generate local PivotBreakout paper/TradingView observation summaries.

Research-only helper. Reads local JSONL/CSV logs and writes markdown/CSV reports.
It does not start Freqtrade, place trades, use exchange keys, or fetch network data.
"""
from __future__ import annotations

import argparse
import ast
import csv
import json
from collections import Counter, defaultdict
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Iterable

REPO_ROOT = Path(__file__).resolve().parents[3]
DEFAULT_JSONL = REPO_ROOT / "ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl"
DEFAULT_MD = REPO_ROOT / "ai-core/plays/outputs/paper/pivot-paper-observation-review.md"
DEFAULT_CSV = REPO_ROOT / "ai-core/plays/outputs/paper/pivot-paper-quality-tier-summary.csv"
DEFAULT_STRATEGY = REPO_ROOT / "freqtrade/user_data/strategies/YujiResearchStrategies.py"
DEFAULT_STRATEGY_CLASS = "YujiPivotBreakoutStrategy"
TIERS = ["A+", "A", "B", "C", "D", "unlabeled"]


def utc_now() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def parse_utc(value: Any) -> datetime | None:
    if not value:
        return None
    text = str(value)
    if text.endswith("Z"):
        text = text[:-1] + "+00:00"
    try:
        parsed = datetime.fromisoformat(text)
    except ValueError:
        return None
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=timezone.utc)
    return parsed.astimezone(timezone.utc)


def read_observation_profile(strategy_path: Path, class_name: str) -> dict[str, Any] | None:
    """Read class OBSERVATION_PROFILE via AST without importing Freqtrade."""
    if not strategy_path.exists():
        return None
    try:
        tree = ast.parse(strategy_path.read_text(encoding="utf-8"))
    except SyntaxError:
        return None
    for node in tree.body:
        if isinstance(node, ast.ClassDef) and node.name == class_name:
            for stmt in node.body:
                if isinstance(stmt, ast.Assign):
                    names = [target.id for target in stmt.targets if isinstance(target, ast.Name)]
                    if "OBSERVATION_PROFILE" in names:
                        try:
                            value = ast.literal_eval(stmt.value)
                        except (ValueError, SyntaxError):
                            return None
                        return value if isinstance(value, dict) else None
    return None


def read_jsonl(path: Path) -> list[dict[str, Any]]:
    if not path.exists():
        return []
    rows: list[dict[str, Any]] = []
    with path.open(encoding="utf-8") as fh:
        for line_no, line in enumerate(fh, 1):
            line = line.strip()
            if not line:
                continue
            try:
                item = json.loads(line)
            except json.JSONDecodeError as exc:
                raise SystemExit(f"ERROR: invalid JSONL at {path}:{line_no}: {exc}") from exc
            if isinstance(item, dict):
                rows.append(item)
    return rows


def tier_of(row: dict[str, Any]) -> str:
    tier = row.get("quality_tier")
    return tier if tier in {"A+", "A", "B", "C", "D"} else "unlabeled"


def boolish(value: Any) -> bool | None:
    if isinstance(value, bool):
        return value
    if value in {"true", "True", "1", 1}:
        return True
    if value in {"false", "False", "0", 0}:
        return False
    return None


def pct(num: int, den: int) -> str:
    return "0.0%" if den == 0 else f"{(num / den) * 100:.1f}%"


def summarize(rows: Iterable[dict[str, Any]]) -> dict[str, dict[str, Any]]:
    summary: dict[str, dict[str, Any]] = {}
    grouped: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in rows:
        grouped[tier_of(row)].append(row)

    for tier in TIERS:
        items = grouped.get(tier, [])
        signals = sum(1 for r in items if boolish(r.get("pivot_breakout_signal_present")) is True)
        closed = sum(1 for r in items if boolish(r.get("candle_closed")) is True)
        confirmed = sum(1 for r in items if boolish(r.get("local_proxy_confirmed")) is True)
        filtered = sum(1 for r in items if boolish(r.get("local_proxy_filtered")) is True)
        conflicted = sum(1 for r in items if boolish(r.get("local_proxy_conflicted")) is True)
        pairs = Counter(str(r.get("pair") or "unknown") for r in items)
        decisions = Counter(str(r.get("allocator_decision") or "unknown") for r in items)
        summary[tier] = {
            "tier": tier,
            "observations": len(items),
            "pivot_signals": signals,
            "closed_candles": closed,
            "local_proxy_confirmed": confirmed,
            "local_proxy_filtered": filtered,
            "local_proxy_conflicted": conflicted,
            "signal_rate": pct(signals, len(items)),
            "confirmation_rate": pct(confirmed, len(items)),
            "top_pairs": "; ".join(f"{k}:{v}" for k, v in pairs.most_common()),
            "allocator_decisions": "; ".join(f"{k}:{v}" for k, v in decisions.most_common()),
        }
    return summary


def write_csv(path: Path, summary: dict[str, dict[str, Any]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fields = [
        "tier",
        "observations",
        "pivot_signals",
        "closed_candles",
        "local_proxy_confirmed",
        "local_proxy_filtered",
        "local_proxy_conflicted",
        "signal_rate",
        "confirmation_rate",
        "top_pairs",
        "allocator_decisions",
    ]
    with path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=fields)
        writer.writeheader()
        for tier in TIERS:
            writer.writerow({field: summary[tier].get(field, "") for field in fields})


def freshness(rows: list[dict[str, Any]], stale_hours: float) -> dict[str, Any]:
    now = datetime.now(timezone.utc)
    parsed = [parse_utc(r.get("observed_at_utc")) for r in rows]
    valid = [ts for ts in parsed if ts is not None]
    missing = len(rows) - len(valid)
    stale = sum(1 for ts in valid if (now - ts).total_seconds() > stale_hours * 3600)
    latest_dt = max(valid) if valid else None
    latest = latest_dt.isoformat().replace("+00:00", "Z") if latest_dt else "n/a"
    return {
        "missing_or_invalid": missing,
        "stale": stale,
        "stale_hours": stale_hours,
        "latest": latest,
    }


def profile_lines(profile: dict[str, Any] | None) -> list[str]:
    if not profile:
        return ["- Observation profile: `unavailable`"]
    pairs = ", ".join(profile.get("paper_pairs") or []) or "n/a"
    tiers = ", ".join(profile.get("quality_tiers") or []) or "n/a"
    return [
        f"- Observation profile: `{profile.get('profile_id', 'unknown')}`",
        f"- Profile timeframe: `{profile.get('paper_timeframe', 'unknown')}`",
        f"- Profile pairs: `{pairs}`",
        f"- Profile tiers: `{tiers}`",
        f"- Tier usage: `{profile.get('tier_usage', 'unknown')}`",
        f"- Requires explicit paper approval: `{profile.get('requires_explicit_paper_approval', 'unknown')}`",
    ]


def markdown(rows: list[dict[str, Any]], summary: dict[str, dict[str, Any]], stale_hours: float, profile: dict[str, Any] | None) -> str:
    total = len(rows)
    fresh = freshness(rows, stale_hours)
    lines = [
        "# PivotBreakout paper observation review",
        "",
        f"- Generated UTC: `{utc_now()}`",
        f"- Source rows: `{total}`",
        f"- Latest observed_at_utc: `{fresh['latest']}`",
        f"- Missing/invalid timestamps: `{fresh['missing_or_invalid']}`",
        f"- Stale observations > {fresh['stale_hours']:.1f}h: `{fresh['stale']}`",
        "- Scope: research-only observation report; no paper/live launch; no exchange/API keys.",
        *profile_lines(profile),
        "",
        "## Freshness check",
        "",
        ("- ✅ Observation timestamps look usable." if fresh["missing_or_invalid"] == 0 and fresh["stale"] == 0 else "- ⚠️ Review timestamp freshness before using this as paper-readiness evidence."),
        "",
        "## Tier summary",
        "",
        "| Tier | Obs | Signals | Closed candles | Proxy confirmed | Proxy filtered | Proxy conflicted | Signal rate | Confirm rate |",
        "|---|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for tier in TIERS:
        s = summary[tier]
        lines.append(
            f"| {tier} | {s['observations']} | {s['pivot_signals']} | {s['closed_candles']} | "
            f"{s['local_proxy_confirmed']} | {s['local_proxy_filtered']} | {s['local_proxy_conflicted']} | "
            f"{s['signal_rate']} | {s['confirmation_rate']} |"
        )
    lines.extend(["", "## Pair / allocator notes", ""])
    for tier in TIERS:
        s = summary[tier]
        if s["observations"]:
            lines.extend([
                f"### {tier}",
                "",
                f"- Pairs: {s['top_pairs'] or 'n/a'}",
                f"- Allocator decisions: {s['allocator_decisions'] or 'n/a'}",
                "",
            ])
    if not rows:
        lines.extend([
            "## No observations yet",
            "",
            "Use `pivot_paper_observation_log.py --print-template` to create a manual observation JSON, then append it locally.",
            "",
        ])
    lines.extend([
        "## Boundary",
        "",
        "Quality tiers are observation labels only. This report is not execution approval and does not replace the locked `final_score` promotion/ranking layer.",
        "",
    ])
    return "\n".join(lines)


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jsonl", type=Path, default=DEFAULT_JSONL, help="Input observations JSONL.")
    parser.add_argument("--markdown", type=Path, default=DEFAULT_MD, help="Output markdown report.")
    parser.add_argument("--csv", type=Path, default=DEFAULT_CSV, help="Output tier summary CSV.")
    parser.add_argument("--print", action="store_true", help="Print markdown report to stdout too.")
    parser.add_argument("--stale-hours", type=float, default=24.0, help="Warn when observations are older than this many hours.")
    parser.add_argument("--strategy", type=Path, default=DEFAULT_STRATEGY, help="Strategy file to read OBSERVATION_PROFILE from via AST.")
    parser.add_argument("--strategy-class", default=DEFAULT_STRATEGY_CLASS, help="Strategy class containing OBSERVATION_PROFILE.")
    return parser


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    rows = read_jsonl(args.jsonl)
    summary = summarize(rows)
    profile = read_observation_profile(args.strategy, args.strategy_class)
    args.markdown.parent.mkdir(parents=True, exist_ok=True)
    args.markdown.write_text(markdown(rows, summary, args.stale_hours, profile) + "\n", encoding="utf-8")
    write_csv(args.csv, summary)
    if args.print:
        print(args.markdown.read_text(encoding="utf-8"))
    print(f"wrote markdown: {args.markdown}")
    print(f"wrote csv: {args.csv}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
