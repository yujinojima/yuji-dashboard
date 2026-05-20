#!/usr/bin/env python3
"""Research-only state-aware allocator gate.

Offline CLI for the 2026-05-20 state-aware allocator prototype. It reads
local market-state labels, prim-state performance evidence, primitive scores,
and the strategy/prim mapping contract, then emits explainable JSON and
markdown decisions.

Safety boundary: this tool never places trades, never talks to an exchange,
never changes Freqtrade/container state, and never writes outside the explicit
output paths requested by the operator.
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from collections import defaultdict
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

STATE_DIMENSIONS = [
    "trend_vs_range",
    "volatility_compression_expansion",
    "relative_strength_vs_btc_eth",
    "reclaim_breakdown",
    "liquidity_sweep_fakeout_proxy",
]

DEFAULT_MAP = Path("ai-core/plays/outputs/allocator/strategy_prim_map.json")
DEFAULT_PERF = Path("ai-core/plays/outputs/market-state-performance/prim-state-performance.csv")
DEFAULT_SCORES = Path("data/primitive_scores.csv")
DEFAULT_LABEL_DIR = Path("ai-core/plays/outputs/market-state")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Emit research-only state-aware allocator decisions from local CSV/JSON inputs. "
            "No trading, exchange, network, or container actions are performed."
        )
    )
    parser.add_argument("--mapping", type=Path, default=DEFAULT_MAP, help=f"Strategy/prim mapping JSON (default: {DEFAULT_MAP})")
    parser.add_argument("--performance", type=Path, default=DEFAULT_PERF, help=f"Prim-state performance CSV (default: {DEFAULT_PERF})")
    parser.add_argument("--scores", type=Path, default=DEFAULT_SCORES, help=f"Primitive scores CSV (default: {DEFAULT_SCORES})")
    parser.add_argument("--label-dir", type=Path, default=DEFAULT_LABEL_DIR, help=f"Directory containing market-state label CSVs (default: {DEFAULT_LABEL_DIR})")
    parser.add_argument(
        "--label-template",
        default="market-state-binance-{timeframe}.csv",
        help="Label filename template relative to --label-dir; supports {timeframe}",
    )
    parser.add_argument("--json-out", type=Path, help="Optional path for JSON decisions")
    parser.add_argument("--markdown-out", type=Path, help="Optional path for markdown decisions")
    parser.add_argument(
        "--stdout-format",
        choices=["json", "markdown", "both", "none"],
        default="json",
        help="What to print to stdout (default: json)",
    )
    return parser.parse_args()


def read_json(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def read_csv(path: Path) -> list[dict[str, str]]:
    with path.open("r", encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def safe_float(value: Any) -> float | None:
    if value is None:
        return None
    text = str(value).strip()
    if text == "" or text.lower() in {"not_scored", "not_available", "nan", "none", "null"}:
        return None
    try:
        if text.lower() == "inf":
            return float("inf")
        if text.lower() == "-inf":
            return float("-inf")
        return float(text)
    except ValueError:
        return None


def safe_int(value: Any) -> int | None:
    number = safe_float(value)
    if number is None or number in {float("inf"), float("-inf")}:
        return None
    return int(number)


def is_true(value: Any) -> bool:
    return str(value).strip().lower() in {"1", "true", "yes", "y"}


def split_prim_proxy(proxy: str) -> list[str]:
    # Mapping may use either "a + b" or "a+b".
    return [part.strip() for part in proxy.replace("+", " + ").split("+") if part.strip()]


def load_scores(path: Path) -> dict[str, dict[str, str]]:
    rows = read_csv(path)
    return {row.get("primitive", ""): row for row in rows if row.get("primitive")}


def score_status(strategy: dict[str, Any], score_rows: dict[str, dict[str, str]]) -> dict[str, Any]:
    prims = split_prim_proxy(str(strategy.get("prim_proxy", "")))
    rows: list[dict[str, Any]] = []
    for prim in prims:
        row = score_rows.get(prim)
        if not row:
            rows.append(
                {
                    "primitive": prim,
                    "row_status": "MISSING",
                    "score_bucket": "UNSCORED",
                    "mode": "TEST",
                    "final_score": None,
                    "final_score_available": False,
                    "matched_strategy_in_score_row": False,
                }
            )
            continue
        final_score = safe_float(row.get("final_score"))
        rows.append(
            {
                "primitive": prim,
                "row_status": "FOUND",
                "score_bucket": row.get("score_bucket") or "UNSCORED",
                "mode": row.get("last_mode") or "TEST",
                "final_score": final_score,
                "final_score_available": final_score is not None,
                "confidence": safe_float(row.get("confidence")),
                "matched_strategies": row.get("matched_strategies", ""),
                "matched_strategy_in_score_row": strategy.get("strategy_class", "") in row.get("matched_strategies", ""),
                "rejected": is_true(row.get("rejected")),
                "force_exit_refine": is_true(row.get("force_exit_refine")),
                "last_cycle_ts": row.get("last_cycle_ts") or None,
            }
        )

    usable_scores = [r["final_score"] for r in rows if r.get("final_score_available")]
    overall_bucket = "SCORED" if usable_scores else "UNSCORED"
    if any(r.get("score_bucket") == "UNSCORED" for r in rows) or not usable_scores:
        overall_bucket = "UNSCORED"
    return {
        "overall_score_bucket": overall_bucket,
        "overall_mode": "TEST" if overall_bucket == "UNSCORED" else "SCORED_RESEARCH",
        "final_score": usable_scores[0] if len(usable_scores) == 1 and len(rows) == 1 else None,
        "final_score_available": len(usable_scores) == 1 and len(rows) == 1,
        "rows": rows,
        "notes": "Missing or blank score rows are treated as UNSCORED/TEST; no final_score is invented.",
    }


def load_latest_states(label_path: Path) -> dict[str, dict[str, str]]:
    rows = read_csv(label_path)
    latest: dict[str, dict[str, str]] = {}
    for row in rows:
        pair = row.get("pair") or "UNKNOWN"
        date = row.get("date") or ""
        if pair not in latest or date > (latest[pair].get("date") or ""):
            latest[pair] = row
    return latest


def index_performance(rows: list[dict[str, str]]) -> dict[tuple[str, str, str], list[dict[str, str]]]:
    idx: dict[tuple[str, str, str], list[dict[str, str]]] = defaultdict(list)
    for row in rows:
        key = (row.get("strategy_class", ""), row.get("timeframe", ""), row.get("state_dimension", ""))
        idx[key].append(row)
    return idx


def choose_perf_row(
    perf_idx: dict[tuple[str, str, str], list[dict[str, str]]],
    strategy_class: str,
    timeframe: str,
    dimension: str,
    label: str,
    pair: str,
) -> dict[str, Any] | None:
    candidates = [
        row
        for row in perf_idx.get((strategy_class, timeframe, dimension), [])
        if row.get("state_label") == label
    ]
    if not candidates:
        return None

    def rank(row: dict[str, str]) -> tuple[int, int, int]:
        pair_rank = 2 if row.get("pair") == pair else 1 if row.get("pair") == "ALL" else 0
        timerange = row.get("timerange", "")
        aggregate_rank = 2 if timerange == "ALL_WINDOWS" else 1 if row.get("pair") == "ALL" else 0
        trades = safe_int(row.get("trades")) or 0
        return (pair_rank, aggregate_rank, trades)

    row = sorted(candidates, key=rank, reverse=True)[0]
    return {
        "source_artifact": row.get("source_artifact") or row.get("source_stage_artifact"),
        "source_stage_artifact": row.get("source_stage_artifact"),
        "pair": row.get("pair"),
        "timerange": row.get("timerange"),
        "trades": safe_int(row.get("trades")),
        "profit_pct": safe_float(row.get("profit_pct")),
        "profit_factor": safe_float(row.get("profit_factor")),
        "win_rate_pct": safe_float(row.get("win_rate_pct")),
        "low_n_flag": is_true(row.get("low_n_flag")),
        "confidence": row.get("confidence"),
        "score_bucket": row.get("score_bucket"),
        "approximation_notes": row.get("approximation_notes"),
        "exit_diagnostics_status": row.get("exit_diagnostics_status"),
        "diagnostics_notes": row.get("diagnostics_notes"),
        "promotion_decision": row.get("promotion_decision"),
        "allocator_action": row.get("allocator_action"),
    }


def current_state(row: dict[str, str]) -> dict[str, str]:
    return {dimension: row.get(dimension, "unknown") or "unknown" for dimension in STATE_DIMENSIONS}


def mapping_matches(strategy: dict[str, Any], state: dict[str, str], key: str) -> list[dict[str, Any]]:
    matches: list[dict[str, Any]] = []
    for rule in strategy.get(key, []):
        dimension = rule.get("dimension")
        label = state.get(dimension, "unknown")
        if label in set(rule.get("labels", [])):
            matches.append(
                {
                    "dimension": dimension,
                    "label": label,
                    "rule_labels": rule.get("labels", []),
                    "mapping_evidence": rule.get("evidence"),
                    "rationale": rule.get("rationale"),
                }
            )
    return matches


def add_perf_to_matches(
    matches: list[dict[str, Any]],
    perf_idx: dict[tuple[str, str, str], list[dict[str, str]]],
    strategy_class: str,
    timeframe: str,
    pair: str,
) -> None:
    for match in matches:
        match["performance_evidence"] = choose_perf_row(
            perf_idx,
            strategy_class=strategy_class,
            timeframe=timeframe,
            dimension=match["dimension"],
            label=match["label"],
            pair=pair,
        )


def confidence_and_caveats(
    strategy: dict[str, Any],
    score: dict[str, Any],
    boost_matches: list[dict[str, Any]],
    filter_matches: list[dict[str, Any]],
    state: dict[str, str],
) -> tuple[str, list[str]]:
    points = 2
    caveats = [
        "research_only_no_promotion_boundary",
        "no_live_or_paper_trading_approval",
    ]
    if score["overall_score_bucket"] == "UNSCORED":
        points -= 1
        caveats.append("UNSCORED/TEST score layer; final_score unavailable or not usable")
    if "single_window" in str(strategy.get("current_evidence_source", {}).get("evidence_status", "")):
        points -= 1
        caveats.append("single-window evidence; needs more validation")
    if any(v == "unknown" for v in state.values()):
        points -= 1
        caveats.append("current state contains unknown labels")
    for match in boost_matches + filter_matches:
        ev = match.get("performance_evidence") or {}
        if ev.get("low_n_flag") or (ev.get("trades") is not None and ev.get("trades") < 10):
            points -= 1
            caveats.append(f"low-n caveat: {match['dimension']}={match['label']}")
        if ev.get("exit_diagnostics_status") in {"partial", "not_available"}:
            caveats.append(f"exit diagnostics incomplete for {match['dimension']}={match['label']}")
    caveats.extend(strategy.get("caveats", []))
    # Deduplicate while preserving order.
    seen: set[str] = set()
    caveats = [c for c in caveats if not (c in seen or seen.add(c))]
    if points >= 3:
        return "medium", caveats
    if points >= 1:
        return "low_medium", caveats
    return "low", caveats


def decision_for(
    strategy: dict[str, Any],
    pair: str,
    label_row: dict[str, str],
    score: dict[str, Any],
    perf_idx: dict[tuple[str, str, str], list[dict[str, str]]],
    source_paths: dict[str, str],
) -> dict[str, Any]:
    strategy_class = strategy.get("strategy_class", "")
    timeframe = strategy.get("timeframe", "")
    state = current_state(label_row)
    boost_matches = mapping_matches(strategy, state, "candidate_state_boosters")
    filter_matches = mapping_matches(strategy, state, "candidate_state_filters_or_weight_downs")
    add_perf_to_matches(boost_matches, perf_idx, strategy_class, timeframe, pair)
    add_perf_to_matches(filter_matches, perf_idx, strategy_class, timeframe, pair)

    negative_filters = 0
    for match in filter_matches:
        ev = match.get("performance_evidence") or {}
        profit = ev.get("profit_pct")
        if profit is not None and profit < 0:
            negative_filters += 1

    if any(v == "unknown" for v in state.values()):
        allocator_decision = "research_only_hold"
        decision_reason = "Current state includes unknown labels; hold as research-only until labels are complete."
    elif negative_filters >= 2:
        allocator_decision = "block_research_candidate"
        decision_reason = "Multiple current labels match historically weak/negative filter buckets."
    elif filter_matches:
        allocator_decision = "down_weight_research_candidate"
        decision_reason = "At least one current label matches a candidate filter/weight-down state."
    elif len(boost_matches) >= 2:
        allocator_decision = "eligible_boost_research_candidate"
        decision_reason = "Current state matches multiple candidate booster buckets."
    elif boost_matches:
        allocator_decision = "allow_research_candidate"
        decision_reason = "Current state matches at least one candidate booster bucket."
    else:
        allocator_decision = "research_only_neutral"
        decision_reason = "No candidate booster or filter matched the current state."

    confidence, caveats = confidence_and_caveats(strategy, score, boost_matches, filter_matches, state)
    if score["overall_score_bucket"] == "UNSCORED" and allocator_decision in {
        "eligible_boost_research_candidate",
        "allow_research_candidate",
    }:
        decision_reason += " Score layer remains UNSCORED/TEST, so this is not a promotion."

    return {
        "strategy_class": strategy_class,
        "prim_proxy": strategy.get("prim_proxy"),
        "timeframe": timeframe,
        "pair": pair,
        "label_timestamp": label_row.get("date"),
        "current_state": state,
        "score_status": score,
        "state_match": {
            "boost_matches": boost_matches,
            "filter_or_weight_down_matches": filter_matches,
            "boost_match_count": len(boost_matches),
            "filter_match_count": len(filter_matches),
        },
        "allocator_decision": allocator_decision,
        "execution_decision": "research_only_no_trade",
        "would_allow_research_gate": allocator_decision in {
            "eligible_boost_research_candidate",
            "allow_research_candidate",
        },
        "confidence": confidence,
        "decision_reason": decision_reason,
        "no_promotion_boundary": {
            "promotion_decision": "none_research_only",
            "paper_or_live_trading_approved": False,
            "places_trades": False,
            "changes_containers": False,
            "network_required": False,
        },
        "low_n_caveats": [c for c in caveats if c.startswith("low-n caveat")],
        "caveats": caveats,
        "source_paths": {
            "label_csv": str(label_row.get("_source_path", "")),
            "performance_csv": source_paths["performance_csv"],
            "score_csv": source_paths["score_csv"],
            "mapping_json": source_paths["mapping_json"],
        },
    }


def build_report(args: argparse.Namespace) -> dict[str, Any]:
    mapping = read_json(args.mapping)
    perf_rows = read_csv(args.performance)
    score_rows = load_scores(args.scores)
    perf_idx = index_performance(perf_rows)

    decisions: list[dict[str, Any]] = []
    label_sources: dict[str, str] = {}
    for strategy in mapping.get("strategies", []):
        timeframe = strategy.get("timeframe")
        label_path = args.label_dir / args.label_template.format(timeframe=timeframe)
        latest_states = load_latest_states(label_path)
        label_sources[str(timeframe)] = str(label_path)
        score = score_status(strategy, score_rows)
        for pair, row in sorted(latest_states.items()):
            row = dict(row)
            row["_source_path"] = str(label_path)
            decisions.append(
                decision_for(
                    strategy,
                    pair,
                    row,
                    score,
                    perf_idx,
                    {
                        "mapping_json": str(args.mapping),
                        "performance_csv": str(args.performance),
                        "score_csv": str(args.scores),
                    },
                )
            )

    return {
        "schema_version": "state_aware_allocator_decisions.v1",
        "generated_at_utc": datetime.now(timezone.utc).replace(microsecond=0).isoformat(),
        "play_id": mapping.get("play_id", "2026-05-20-state-aware-allocator-prototype"),
        "stage": "stage2_research_only_allocator_decision_tool",
        "research_only": True,
        "safety_boundary": {
            "places_trades": False,
            "changes_containers": False,
            "network_required": False,
            "paper_or_live_trading_approved": False,
            "notes": "Offline decision report only. No exchange, Freqtrade runtime, container, or network action is performed.",
        },
        "input_paths": {
            "mapping_json": str(args.mapping),
            "performance_csv": str(args.performance),
            "score_csv": str(args.scores),
            "label_sources": label_sources,
        },
        "decision_legend": {
            "eligible_boost_research_candidate": "Current state matches multiple candidate booster buckets; research-only positive fit.",
            "allow_research_candidate": "Current state matches at least one booster bucket; research-only allow candidate.",
            "down_weight_research_candidate": "Current state matches a candidate weak/filter bucket; reduce confidence/weight in research.",
            "block_research_candidate": "Current state matches multiple historically weak/negative filter buckets; block as a research gate candidate.",
            "research_only_hold": "State labels are incomplete/unknown; hold for research only.",
            "research_only_neutral": "No explicit boost/filter match; observe only.",
        },
        "decisions": decisions,
    }


def markdown(report: dict[str, Any]) -> str:
    lines = [
        "# State-aware allocator decisions — research-only",
        "",
        f"Generated UTC: `{report['generated_at_utc']}`",
        "",
        "This is an offline research gate. It does **not** place trades, approve paper/live trading, change containers, or require network access.",
        "",
        "## Inputs",
        "",
    ]
    for key, value in report["input_paths"].items():
        if isinstance(value, dict):
            lines.append(f"- `{key}`:")
            for sub_key, sub_value in value.items():
                lines.append(f"  - `{sub_key}` → `{sub_value}`")
        else:
            lines.append(f"- `{key}` → `{value}`")
    lines.extend(["", "## Decisions", ""])
    for decision in report["decisions"]:
        lines.extend(
            [
                f"### `{decision['strategy_class']}` / `{decision['pair']}` / `{decision['timeframe']}`",
                "",
                f"- **Prim/proxy:** `{decision['prim_proxy']}`",
                f"- **Label timestamp:** `{decision['label_timestamp']}`",
                f"- **Allocator decision:** `{decision['allocator_decision']}`",
                f"- **Execution decision:** `{decision['execution_decision']}`",
                f"- **Confidence:** `{decision['confidence']}`",
                f"- **Score status:** `{decision['score_status']['overall_score_bucket']}/{decision['score_status']['overall_mode']}`",
                f"- **Reason:** {decision['decision_reason']}",
                "- **Current state:** " + ", ".join(f"`{k}={v}`" for k, v in decision["current_state"].items()),
                f"- **Boost matches:** {decision['state_match']['boost_match_count']}",
                f"- **Filter/weight-down matches:** {decision['state_match']['filter_match_count']}",
                "- **No-promotion boundary:** `none_research_only`; paper/live approved = `false`; places trades = `false`.",
            ]
        )
        if decision["low_n_caveats"]:
            lines.append("- **Low-n caveats:** " + "; ".join(decision["low_n_caveats"]))
        if decision["caveats"]:
            lines.append("- **Caveats:**")
            for caveat in decision["caveats"][:8]:
                lines.append(f"  - {caveat}")
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


def write_outputs(args: argparse.Namespace, report: dict[str, Any], md: str) -> None:
    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(report, indent=2, sort_keys=False) + "\n", encoding="utf-8")
    if args.markdown_out:
        args.markdown_out.parent.mkdir(parents=True, exist_ok=True)
        args.markdown_out.write_text(md, encoding="utf-8")


def main() -> int:
    args = parse_args()
    try:
        report = build_report(args)
        md = markdown(report)
        write_outputs(args, report, md)
        if args.stdout_format in {"json", "both"}:
            print(json.dumps(report, indent=2, sort_keys=False))
        if args.stdout_format == "both":
            print("\n--- markdown ---\n")
        if args.stdout_format in {"markdown", "both"}:
            print(md, end="")
        return 0
    except Exception as exc:  # noqa: BLE001 - CLI should render concise errors.
        print(f"state_aware_allocator.py: error: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
