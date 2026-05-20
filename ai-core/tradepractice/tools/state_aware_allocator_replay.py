#!/usr/bin/env python3
"""Historical replay for the research-only state-aware allocator.

This CLI joins exported Freqtrade backtest trades to historical market-state
labels at trade open time, then recomputes the allocator's research-only
allow/down-weight/block style decision for each historical trade.

Safety boundary: offline file processing only. This tool never places trades,
never calls an exchange, never uses the network, never starts/stops containers,
and only writes to explicit output paths requested by the operator.
"""

from __future__ import annotations

import argparse
import bisect
import csv
import hashlib
import json
import math
import sys
import zipfile
from collections import defaultdict
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Any

STATE_DIMENSIONS = [
    "trend_vs_range",
    "volatility_compression_expansion",
    "relative_strength_vs_btc_eth",
    "reclaim_breakdown",
    "liquidity_sweep_fakeout_proxy",
]

PLAY_ID = "2026-05-20-state-aware-allocator-replay"
SCHEMA_VERSION = "allocator_replay.v1"
DEFAULT_MAP = Path("ai-core/plays/outputs/allocator/strategy_prim_map.json")
DEFAULT_PERF = Path("ai-core/plays/outputs/market-state-performance/prim-state-performance.csv")
DEFAULT_SCORES = Path("data/primitive_scores.csv")
DEFAULT_LABEL_DIR = Path("ai-core/plays/outputs/market-state")
DEFAULT_TRADE_DIR = Path("freqtrade/user_data/backtest_results")


@dataclass(frozen=True)
class TradeRecord:
    source_trade_file: str
    source_meta_file: str | None
    source_inner_json: str | None
    strategy_class: str
    source_timeframe: str | None
    trade_row_n: int
    trade: dict[str, Any]
    strategy_summary: dict[str, Any]


@dataclass(frozen=True)
class LabelIndex:
    source_csv: str
    timeframe: str
    by_pair: dict[str, list[tuple[datetime, dict[str, str]]]]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Replay the research-only state-aware allocator over exported Freqtrade trades. "
            "Offline only: no trading, exchange, network, or container actions."
        )
    )
    parser.add_argument("--mapping", type=Path, default=DEFAULT_MAP, help=f"Strategy/prim mapping JSON (default: {DEFAULT_MAP})")
    parser.add_argument("--performance", type=Path, default=DEFAULT_PERF, help=f"Prim-state performance CSV (default: {DEFAULT_PERF})")
    parser.add_argument("--scores", type=Path, default=DEFAULT_SCORES, help=f"Primitive scores CSV (default: {DEFAULT_SCORES})")
    parser.add_argument("--label-dir", type=Path, default=DEFAULT_LABEL_DIR, help=f"Directory containing market-state labels (default: {DEFAULT_LABEL_DIR})")
    parser.add_argument(
        "--label-template",
        default="market-state-binance-{timeframe}.csv",
        help="Label filename template relative to --label-dir; supports {timeframe}",
    )
    parser.add_argument(
        "--trade-file",
        type=Path,
        action="append",
        default=[],
        help="Freqtrade backtest result JSON or ZIP. Repeat for multiple files.",
    )
    parser.add_argument(
        "--trade-dir",
        type=Path,
        default=None,
        help="Optional directory to scan for backtest-result*.zip/json files.",
    )
    parser.add_argument(
        "--trade-glob",
        default="backtest-result*.zip",
        help="Glob used with --trade-dir (default: backtest-result*.zip)",
    )
    parser.add_argument("--strategy", action="append", help="Restrict replay to strategy class. Repeat for multiple strategies.")
    parser.add_argument("--timeframe", action="append", help="Restrict replay to timeframe. Repeat for multiple timeframes.")
    parser.add_argument(
        "--normalize-usd-to-usdt",
        action="store_true",
        help="Research-only convenience: map BTC/USD style pairs to BTC/USDT label pairs and flag pair_normalized=true.",
    )
    parser.add_argument(
        "--dedupe",
        action="store_true",
        help="Drop duplicate trades by strategy/pair/timeframe/open/close/rates/enter_tag, keeping first source encountered.",
    )
    parser.add_argument("--csv-out", type=Path, help="Output per-trade replay CSV path")
    parser.add_argument("--json-out", type=Path, help="Output per-trade replay JSON path")
    parser.add_argument(
        "--stdout-format",
        choices=["json", "csv", "summary", "none"],
        default="summary",
        help="What to print to stdout (default: summary)",
    )
    return parser.parse_args()


def read_json(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def read_csv(path: Path) -> list[dict[str, str]]:
    with path.open("r", encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def parse_dt(value: Any) -> datetime:
    if value is None or str(value).strip() == "":
        raise ValueError("empty timestamp")
    text = str(value).strip()
    if text.endswith("Z"):
        text = text[:-1] + "+00:00"
    dt = datetime.fromisoformat(text)
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt.astimezone(timezone.utc)


def iso(dt: datetime | None) -> str:
    return dt.astimezone(timezone.utc).isoformat() if dt else ""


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


def json_safe(value: Any) -> Any:
    if isinstance(value, float):
        if math.isinf(value):
            return "inf" if value > 0 else "-inf"
        if math.isnan(value):
            return None
        return value
    if isinstance(value, dict):
        return {k: json_safe(v) for k, v in value.items()}
    if isinstance(value, list):
        return [json_safe(v) for v in value]
    return value


def json_cell(value: Any) -> str:
    return json.dumps(json_safe(value), sort_keys=True, separators=(",", ":"), ensure_ascii=False, allow_nan=False)


def split_prim_proxy(proxy: str) -> list[str]:
    return [part.strip() for part in proxy.replace("+", " + ").split("+") if part.strip()]


def timeframe_to_timedelta(timeframe: str) -> timedelta:
    tf = timeframe.strip().lower()
    unit = tf[-1]
    try:
        amount = int(tf[:-1])
    except ValueError as exc:
        raise ValueError(f"unsupported timeframe: {timeframe}") from exc
    if unit == "m":
        return timedelta(minutes=amount)
    if unit == "h":
        return timedelta(hours=amount)
    if unit == "d":
        return timedelta(days=amount)
    raise ValueError(f"unsupported timeframe: {timeframe}")


def load_scores(path: Path) -> dict[str, dict[str, str]]:
    return {row.get("primitive", ""): row for row in read_csv(path) if row.get("primitive")}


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
                "matched_strategy_in_score_row": str(strategy.get("strategy_class", "")) in row.get("matched_strategies", ""),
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


def index_performance(rows: list[dict[str, str]]) -> dict[tuple[str, str, str], list[dict[str, str]]]:
    idx: dict[tuple[str, str, str], list[dict[str, str]]] = defaultdict(list)
    for row in rows:
        idx[(row.get("strategy_class", ""), row.get("timeframe", ""), row.get("state_dimension", ""))].append(row)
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
        "exit_diagnostics_status": row.get("exit_diagnostics_status"),
        "promotion_decision": row.get("promotion_decision"),
        "allocator_action": row.get("allocator_action"),
    }


def load_label_index(path: Path, timeframe: str) -> LabelIndex:
    rows = read_csv(path)
    by_pair: dict[str, list[tuple[datetime, dict[str, str]]]] = defaultdict(list)
    for row in rows:
        pair = row.get("pair")
        if not pair:
            continue
        by_pair[pair].append((parse_dt(row.get("date")), row))
    for pair in by_pair:
        by_pair[pair].sort(key=lambda item: item[0])
    return LabelIndex(source_csv=str(path), timeframe=timeframe, by_pair=dict(by_pair))


def align_label(index: LabelIndex, pair: str, trade_open: datetime, timeframe: str) -> tuple[dict[str, str] | None, dict[str, Any]]:
    rows = index.by_pair.get(pair, [])
    if not rows:
        return None, {
            "label_timestamp": "",
            "label_age_seconds": "",
            "alignment_method": "missing_pair",
            "alignment_ok": False,
            "alignment_warning": f"no labels for pair/timeframe {pair}/{timeframe}",
        }
    dates = [item[0] for item in rows]
    pos = bisect.bisect_right(dates, trade_open) - 1
    if pos < 0:
        return None, {
            "label_timestamp": "",
            "label_age_seconds": "",
            "alignment_method": "before_label_coverage",
            "alignment_ok": False,
            "alignment_warning": f"trade open {iso(trade_open)} is before first label {iso(dates[0])}",
        }
    label_dt, label_row = rows[pos]
    age = trade_open - label_dt
    max_age = timeframe_to_timedelta(timeframe)
    exact = age.total_seconds() == 0
    ok = timedelta(0) <= age < max_age
    warning = "" if ok else f"stale label age {age}; max allowed is < {max_age}"
    return label_row, {
        "label_timestamp": iso(label_dt),
        "label_age_seconds": int(age.total_seconds()),
        "alignment_method": "exact" if exact else "backward_asof",
        "alignment_ok": ok,
        "alignment_warning": warning,
    }


def load_backtest_json(path: Path) -> list[TradeRecord]:
    obj = read_json(path)
    return records_from_backtest_obj(obj, source_trade_file=str(path), source_inner_json=None)


def load_backtest_zip(path: Path) -> list[TradeRecord]:
    records: list[TradeRecord] = []
    meta_path = str(path).replace(".zip", ".meta.json")
    with zipfile.ZipFile(path) as zf:
        json_names = [
            name
            for name in zf.namelist()
            if name.endswith(".json") and "_config" not in name and not name.endswith(".meta.json")
        ]
        if not json_names:
            raise ValueError(f"no backtest result JSON found in {path}")
        for name in json_names:
            obj = json.loads(zf.read(name))
            records.extend(records_from_backtest_obj(obj, str(path), source_inner_json=name, source_meta_file=meta_path if Path(meta_path).exists() else None))
    return records


def records_from_backtest_obj(
    obj: dict[str, Any],
    source_trade_file: str,
    source_inner_json: str | None,
    source_meta_file: str | None = None,
) -> list[TradeRecord]:
    strategies = obj.get("strategy")
    if not isinstance(strategies, dict):
        raise ValueError(f"{source_trade_file}: missing strategy object")
    records: list[TradeRecord] = []
    for strategy_class, summary in strategies.items():
        if not isinstance(summary, dict):
            continue
        trades = summary.get("trades") or []
        if not isinstance(trades, list):
            continue
        for i, trade in enumerate(trades):
            records.append(
                TradeRecord(
                    source_trade_file=source_trade_file,
                    source_meta_file=source_meta_file,
                    source_inner_json=source_inner_json,
                    strategy_class=strategy_class,
                    source_timeframe=summary.get("timeframe"),
                    trade_row_n=i,
                    trade=trade,
                    strategy_summary=summary,
                )
            )
    return records


def load_trades(paths: list[Path]) -> list[TradeRecord]:
    records: list[TradeRecord] = []
    for path in paths:
        if path.suffix == ".zip":
            records.extend(load_backtest_zip(path))
        elif path.suffix == ".json":
            records.extend(load_backtest_json(path))
        else:
            raise ValueError(f"unsupported trade file type: {path}")
    return records


def discover_trade_files(args: argparse.Namespace) -> list[Path]:
    paths = list(args.trade_file)
    if args.trade_dir:
        paths.extend(sorted(args.trade_dir.glob(args.trade_glob)))
    if not paths:
        raise ValueError("provide at least one --trade-file or --trade-dir")
    seen: set[Path] = set()
    unique: list[Path] = []
    for p in paths:
        rp = p.resolve()
        if rp not in seen:
            seen.add(rp)
            unique.append(p)
    return unique


def normalize_pair(pair: str, allow_usd_to_usdt: bool) -> tuple[str, bool, str]:
    if allow_usd_to_usdt and pair.endswith("/USD"):
        return pair[:-4] + "/USDT", True, "normalized USD quote to USDT label pair for research-only replay"
    return pair, False, ""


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
        match["performance_evidence"] = choose_perf_row(perf_idx, strategy_class, timeframe, match["dimension"], match["label"], pair)


def confidence_and_caveats(
    strategy: dict[str, Any],
    score: dict[str, Any],
    boost_matches: list[dict[str, Any]],
    filter_matches: list[dict[str, Any]],
    state: dict[str, str],
    alignment_ok: bool,
) -> tuple[str, list[str]]:
    points = 2
    caveats = ["research_only_no_promotion_boundary", "no_live_or_paper_trading_approval"]
    if not alignment_ok:
        points -= 2
        caveats.append("state label alignment failed or stale")
    if score["overall_score_bucket"] == "UNSCORED":
        points -= 1
        caveats.append("UNSCORED/TEST score layer; final_score unavailable or not usable")
    if "single_window" in str(strategy.get("current_evidence_source", {}).get("evidence_status", "")):
        points -= 1
        caveats.append("single-window evidence; needs more validation")
    if any(v == "unknown" for v in state.values()):
        points -= 1
        caveats.append("entry state contains unknown labels")
    for match in boost_matches + filter_matches:
        ev = match.get("performance_evidence") or {}
        if ev.get("low_n_flag") or (ev.get("trades") is not None and ev.get("trades") < 10):
            points -= 1
            caveats.append(f"low-n caveat: {match['dimension']}={match['label']}")
        if ev.get("exit_diagnostics_status") in {"partial", "not_available"}:
            caveats.append(f"exit diagnostics incomplete for {match['dimension']}={match['label']}")
    caveats.extend(strategy.get("caveats", []))
    seen: set[str] = set()
    caveats = [c for c in caveats if not (c in seen or seen.add(c))]
    if points >= 3:
        return "medium", caveats
    if points >= 1:
        return "low_medium", caveats
    return "low", caveats


def replay_decision(
    strategy: dict[str, Any],
    score: dict[str, Any],
    perf_idx: dict[tuple[str, str, str], list[dict[str, str]]],
    pair: str,
    label_row: dict[str, str] | None,
    alignment_ok: bool,
) -> dict[str, Any]:
    state = {dimension: (label_row or {}).get(dimension, "unknown") or "unknown" for dimension in STATE_DIMENSIONS}
    state_key = (label_row or {}).get("state_key", "") or "|".join(state[d] for d in STATE_DIMENSIONS)
    strategy_class = strategy.get("strategy_class", "")
    timeframe = strategy.get("timeframe", "")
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

    if not alignment_ok:
        decision = "research_only_hold"
        reason = "No fresh non-future state label could be aligned to the trade open timestamp."
    elif any(v == "unknown" for v in state.values()):
        decision = "research_only_hold"
        reason = "Entry state includes unknown labels; hold as research-only until labels are complete."
    elif negative_filters >= 2:
        decision = "block_research_candidate"
        reason = "Multiple entry labels match historically weak/negative filter buckets."
    elif filter_matches:
        decision = "down_weight_research_candidate"
        reason = "At least one entry label matches a candidate filter/weight-down state."
    elif len(boost_matches) >= 2:
        decision = "eligible_boost_research_candidate"
        reason = "Entry state matches multiple candidate booster buckets."
    elif boost_matches:
        decision = "allow_research_candidate"
        reason = "Entry state matches at least one candidate booster bucket."
    else:
        decision = "research_only_neutral"
        reason = "No candidate booster or filter matched the entry state."

    confidence, caveats = confidence_and_caveats(strategy, score, boost_matches, filter_matches, state, alignment_ok)
    if score["overall_score_bucket"] == "UNSCORED" and decision in {"eligible_boost_research_candidate", "allow_research_candidate"}:
        reason += " Score layer remains UNSCORED/TEST, so this is not a promotion."

    return {
        "state": state,
        "state_key": state_key,
        "boost_matches": boost_matches,
        "filter_matches": filter_matches,
        "boost_match_count": len(boost_matches),
        "filter_match_count": len(filter_matches),
        "allocator_replay_decision": decision,
        "would_have_blocked": decision == "block_research_candidate",
        "would_have_down_weighted": decision == "down_weight_research_candidate",
        "would_have_allowed": decision in {"eligible_boost_research_candidate", "allow_research_candidate"},
        "would_have_boosted": decision == "eligible_boost_research_candidate",
        "confidence": confidence,
        "decision_reason": reason,
        "caveats": caveats,
    }


def pct_from_profit_ratio(value: Any) -> float | None:
    ratio = safe_float(value)
    return None if ratio is None else ratio * 100.0


def rate_move_pct(from_rate: Any, to_rate: Any) -> float | None:
    a = safe_float(from_rate)
    b = safe_float(to_rate)
    if a is None or b is None or a == 0:
        return None
    return ((b / a) - 1.0) * 100.0


def make_dedupe_key(strategy_class: str, timeframe: str, pair: str, trade: dict[str, Any]) -> str:
    parts = [
        strategy_class,
        timeframe,
        pair,
        str(trade.get("open_date", "")),
        str(trade.get("close_date", "")),
        str(trade.get("open_rate", "")),
        str(trade.get("close_rate", "")),
        str(trade.get("enter_tag", "")),
    ]
    return hashlib.sha1("|".join(parts).encode("utf-8")).hexdigest()


def build_replay(args: argparse.Namespace) -> dict[str, Any]:
    mapping = read_json(args.mapping)
    strategies = {s.get("strategy_class"): s for s in mapping.get("strategies", [])}
    scores = load_scores(args.scores)
    score_by_strategy = {name: score_status(strategy, scores) for name, strategy in strategies.items()}
    perf_idx = index_performance(read_csv(args.performance))
    trade_files = discover_trade_files(args)
    trades = load_trades(trade_files)
    strategy_filter = set(args.strategy or [])
    timeframe_filter = set(args.timeframe or [])

    needed_timeframes = sorted({s.get("timeframe", "") for s in strategies.values() if s.get("timeframe")})
    label_indexes: dict[str, LabelIndex] = {}
    for timeframe in needed_timeframes:
        path = args.label_dir / args.label_template.format(timeframe=timeframe)
        label_indexes[timeframe] = load_label_index(path, timeframe)

    rows: list[dict[str, Any]] = []
    warnings: list[str] = []
    seen_dedupe: set[str] = set()
    skipped = 0
    generated_at = datetime.now(timezone.utc).replace(microsecond=0).isoformat()

    for record in trades:
        strategy = strategies.get(record.strategy_class)
        if not strategy:
            skipped += 1
            continue
        if strategy_filter and record.strategy_class not in strategy_filter:
            skipped += 1
            continue
        timeframe = str(strategy.get("timeframe") or record.source_timeframe or "")
        if timeframe_filter and timeframe not in timeframe_filter:
            skipped += 1
            continue
        source_timeframe = record.source_timeframe or record.strategy_summary.get("timeframe")
        timeframe_warning = ""
        if source_timeframe and source_timeframe != timeframe:
            timeframe_warning = f"source timeframe {source_timeframe} differs from mapping timeframe {timeframe}; using mapping timeframe"
            warnings.append(f"{record.source_trade_file}: {record.strategy_class} {timeframe_warning}")

        trade = record.trade
        pair_original = str(trade.get("pair", ""))
        pair, pair_normalized, pair_warning = normalize_pair(pair_original, args.normalize_usd_to_usdt)
        dedupe_key = make_dedupe_key(record.strategy_class, timeframe, pair, trade)
        if args.dedupe and dedupe_key in seen_dedupe:
            skipped += 1
            continue
        seen_dedupe.add(dedupe_key)

        trade_open = parse_dt(trade.get("open_date"))
        label_index = label_indexes[timeframe]
        label_row, alignment = align_label(label_index, pair, trade_open, timeframe)
        alignment_warning = "; ".join(x for x in [alignment.get("alignment_warning", ""), pair_warning, timeframe_warning] if x)
        alignment["alignment_warning"] = alignment_warning
        alignment_ok = bool(alignment.get("alignment_ok"))
        decision = replay_decision(strategy, score_by_strategy[record.strategy_class], perf_idx, pair, label_row, alignment_ok)
        state = decision["state"]
        profit_ratio = safe_float(trade.get("profit_ratio"))
        profit_pct = pct_from_profit_ratio(trade.get("profit_ratio"))
        outcome = "win" if profit_ratio is not None and profit_ratio > 0 else "loss" if profit_ratio is not None and profit_ratio < 0 else "breakeven_or_unknown"

        row = {
            "schema_version": SCHEMA_VERSION,
            "play_id": PLAY_ID,
            "replay_generated_at_utc": generated_at,
            "research_only": True,
            "source_trade_file": record.source_trade_file,
            "source_meta_file": record.source_meta_file or "",
            "source_inner_json": record.source_inner_json or "",
            "strategy_class": record.strategy_class,
            "prim_proxy": strategy.get("prim_proxy", ""),
            "timeframe": timeframe,
            "source_timeframe": source_timeframe or "",
            "exchange": "binance",
            "pair_original": pair_original,
            "pair": pair,
            "pair_normalized": pair_normalized,
            "trade_id_source": trade.get("trade_id", trade.get("id", "")),
            "trade_row_n": record.trade_row_n,
            "dedupe_key": dedupe_key,
            "open_date": iso(trade_open),
            "close_date": iso(parse_dt(trade.get("close_date"))) if trade.get("close_date") else "",
            "open_rate": trade.get("open_rate", ""),
            "close_rate": trade.get("close_rate", ""),
            "profit_ratio": profit_ratio,
            "profit_pct": profit_pct,
            "profit_abs": safe_float(trade.get("profit_abs")),
            "actual_outcome": outcome,
            "trade_duration_min": safe_int(trade.get("trade_duration")),
            "enter_tag": trade.get("enter_tag", ""),
            "exit_reason": trade.get("exit_reason", ""),
            "is_short": bool(trade.get("is_short", False)),
            "min_rate": trade.get("min_rate", ""),
            "max_rate": trade.get("max_rate", ""),
            "mfe_pct": rate_move_pct(trade.get("open_rate"), trade.get("max_rate")),
            "mae_pct": rate_move_pct(trade.get("open_rate"), trade.get("min_rate")),
            "label_source_csv": label_index.source_csv,
            "label_timestamp": alignment.get("label_timestamp", ""),
            "label_age_seconds": alignment.get("label_age_seconds", ""),
            "alignment_method": alignment.get("alignment_method", ""),
            "alignment_ok": alignment_ok,
            "alignment_warning": alignment_warning,
            "state_key": decision["state_key"],
            "trend_vs_range": state["trend_vs_range"],
            "volatility_compression_expansion": state["volatility_compression_expansion"],
            "relative_strength_vs_btc_eth": state["relative_strength_vs_btc_eth"],
            "reclaim_breakdown": state["reclaim_breakdown"],
            "liquidity_sweep_fakeout_proxy": state["liquidity_sweep_fakeout_proxy"],
            "score_status": score_by_strategy[record.strategy_class]["overall_score_bucket"],
            "score_bucket": score_by_strategy[record.strategy_class]["overall_score_bucket"],
            "final_score_available": score_by_strategy[record.strategy_class]["final_score_available"],
            "final_score": score_by_strategy[record.strategy_class]["final_score"],
            "score_status_json": score_by_strategy[record.strategy_class],
            "boost_match_count": decision["boost_match_count"],
            "filter_match_count": decision["filter_match_count"],
            "boost_matches_json": decision["boost_matches"],
            "filter_matches_json": decision["filter_matches"],
            "allocator_replay_decision": decision["allocator_replay_decision"],
            "execution_decision": "research_only_no_trade",
            "would_have_allowed": decision["would_have_allowed"],
            "would_have_blocked": decision["would_have_blocked"],
            "would_have_down_weighted": decision["would_have_down_weighted"],
            "would_have_boosted": decision["would_have_boosted"],
            "confidence": decision["confidence"],
            "decision_reason": decision["decision_reason"],
            "caveats_json": decision["caveats"],
            "paper_or_live_approved": False,
            "places_trades": False,
            "rules_source_json": str(args.mapping),
            "performance_source_csv": str(args.performance),
            "score_source_csv": str(args.scores),
        }
        rows.append(row)

    summary = summarize(rows)
    return {
        "schema_version": SCHEMA_VERSION,
        "play_id": PLAY_ID,
        "generated_at_utc": generated_at,
        "research_only": True,
        "safety_boundary": {
            "places_trades": False,
            "exchange_calls": False,
            "network_required": False,
            "container_changes": False,
            "paper_or_live_trading_approved": False,
        },
        "input_paths": {
            "mapping_json": str(args.mapping),
            "performance_csv": str(args.performance),
            "score_csv": str(args.scores),
            "label_dir": str(args.label_dir),
            "trade_files": [str(p) for p in trade_files],
        },
        "rows": rows,
        "summary": summary,
        "warnings": sorted(set(warnings)),
        "skipped_trade_count": skipped,
    }


def summarize(rows: list[dict[str, Any]]) -> dict[str, Any]:
    groups: dict[str, list[dict[str, Any]]] = {
        "baseline_all_trades": rows,
        "allocator_allowed": [r for r in rows if r["would_have_allowed"] or r["would_have_boosted"]],
        "allocator_blocked": [r for r in rows if r["would_have_blocked"]],
        "allocator_down_weighted": [r for r in rows if r["would_have_down_weighted"]],
        "allocator_blocked_or_down_weighted": [r for r in rows if r["would_have_blocked"] or r["would_have_down_weighted"]],
    }
    return {name: summarize_group(group) for name, group in groups.items()}


def summarize_group(rows: list[dict[str, Any]]) -> dict[str, Any]:
    profits = [safe_float(r.get("profit_ratio")) for r in rows if safe_float(r.get("profit_ratio")) is not None]
    wins = [p for p in profits if p is not None and p > 0]
    losses = [p for p in profits if p is not None and p < 0]
    gross_profit = sum(wins)
    gross_loss = abs(sum(losses))
    return {
        "trade_count": len(rows),
        "profit_ratio_sum": sum(profits),
        "profit_pct_sum": sum(profits) * 100.0,
        "win_count": len(wins),
        "loss_count": len(losses),
        "win_rate_pct": (len(wins) / len(profits) * 100.0) if profits else None,
        "profit_factor": (gross_profit / gross_loss) if gross_loss else ("inf" if gross_profit else None),
    }


def csv_rows(rows: list[dict[str, Any]]) -> list[dict[str, Any]]:
    out: list[dict[str, Any]] = []
    for row in rows:
        flat = dict(row)
        for key in ["score_status_json", "boost_matches_json", "filter_matches_json", "caveats_json"]:
            flat[key] = json_cell(flat.get(key))
        out.append(flat)
    return out


def write_outputs(args: argparse.Namespace, report: dict[str, Any]) -> None:
    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(json_safe(report), indent=2, allow_nan=False) + "\n", encoding="utf-8")
    if args.csv_out:
        args.csv_out.parent.mkdir(parents=True, exist_ok=True)
        rows = csv_rows(report["rows"])
        fieldnames = list(rows[0].keys()) if rows else [
            "schema_version",
            "play_id",
            "replay_generated_at_utc",
            "research_only",
            "source_trade_file",
            "strategy_class",
            "pair",
            "timeframe",
            "open_date",
            "allocator_replay_decision",
            "would_have_blocked",
            "would_have_down_weighted",
            "boost_match_count",
            "filter_match_count",
            "confidence",
            "profit_ratio",
            "profit_pct",
            "actual_outcome",
        ]
        with args.csv_out.open("w", encoding="utf-8", newline="") as f:
            writer = csv.DictWriter(f, fieldnames=fieldnames)
            writer.writeheader()
            writer.writerows(rows)


def print_stdout(args: argparse.Namespace, report: dict[str, Any]) -> None:
    if args.stdout_format == "none":
        return
    if args.stdout_format == "json":
        print(json.dumps(json_safe(report), indent=2, allow_nan=False))
        return
    if args.stdout_format == "csv":
        rows = csv_rows(report["rows"])
        if not rows:
            return
        writer = csv.DictWriter(sys.stdout, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)
        return
    print(
        json.dumps(
            {
                "schema_version": report["schema_version"],
                "generated_at_utc": report["generated_at_utc"],
                "research_only": report["research_only"],
                "row_count": len(report["rows"]),
                "skipped_trade_count": report["skipped_trade_count"],
                "summary": report["summary"],
                "warnings": report["warnings"],
            },
            indent=2,
            allow_nan=False,
        )
    )


def main() -> int:
    args = parse_args()
    try:
        report = build_replay(args)
        write_outputs(args, report)
        print_stdout(args, report)
        return 0
    except Exception as exc:  # noqa: BLE001 - CLI should render concise errors.
        print(f"state_aware_allocator_replay.py: error: {exc}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
