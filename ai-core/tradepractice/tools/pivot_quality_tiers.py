#!/usr/bin/env python3
"""Assign research-only PivotBreakout quality tiers.

Offline file processor for the pivot-breakout-quality-tier-observation play.
It joins PivotBreakout allocator replay rows with local OHLCV-derived proxy
artifact rows and assigns deterministic A+/A/B/C/D observation tiers from the
Stage 1 contract.

Safety boundary: this tool never places trades, never starts/stops containers,
never calls exchanges/APIs, never reads secrets, and never uses the network. It
only reads local CSV artifacts and writes explicit output paths requested by the
operator.
"""

from __future__ import annotations

import argparse
import csv
import json
import sys
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

PLAY_ID = "2026-05-21-pivot-breakout-quality-tier-observation"
SCHEMA_VERSION = "pivot_quality_tiers.v1"
DEFAULT_STATE_REPLAY = Path("ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv")
DEFAULT_PROXY_REPLAY = Path("ai-core/plays/outputs/orderflow/pivot-breakout-orderflow-proxy-replay.csv")
DEFAULT_CONTRACT = Path("ai-core/plays/notes/2026-05-21-pivot-quality-tier-contract.md")

STATE_DECISIONS = {
    "eligible_boost_research_candidate",
    "allow_research_candidate",
    "down_weight_research_candidate",
    "block_research_candidate",
}

TRUE_VALUES = {"true", "1", "yes", "y"}
FALSE_VALUES = {"false", "0", "no", "n", ""}
TIER_RANK = {"A+": 5, "A": 4, "B": 3, "C": 2, "D": 1}
BASE_REASON = {
    "A+": "tier_a_plus_state_boost_proxy_confirmed_no_danger",
    "A": "tier_a_state_positive_proxy_ok",
    "B": "tier_b_normal_or_rescued_by_proxy_confirmation",
    "C": "tier_c_mixed_incomplete_or_uncertain",
    "D": "tier_d_state_block_or_proxy_danger",
}
BASE_CAVEATS = [
    "research_only",
    "non_blocking_observation",
    "local_proxy_not_true_orderflow",
    "final_score_not_recomputed",
    "no_paper_live_approval",
]

JOIN_KEYS = [
    "dedupe_key",
    "strategy_class",
    "timeframe",
    "exchange",
    "pair",
    "open_date",
    "close_date",
    "open_rate",
    "close_rate",
    "enter_tag",
]

PROXY_PREFIXES = (
    "orderflow_",
    "absorption_",
    "close_location_value",
    "distance_to_poc_pct",
    "late_volume_climax_proxy",
    "profile_",
    "sweep_reclaim_volume_confirmed",
    "value_area_position",
    "volume_impulse_zscore",
    "candle_open_ts",
    "allocator_allowed_or_boosted",
    "allocator_plus_proxy_confirmed",
)


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Assign deterministic research-only quality tiers to PivotBreakout replay trades. "
            "Offline only: no network, APIs, secrets, trading, or container changes."
        )
    )
    parser.add_argument(
        "--state-replay",
        type=Path,
        default=DEFAULT_STATE_REPLAY,
        help=f"Allocator/state replay CSV (default: {DEFAULT_STATE_REPLAY})",
    )
    parser.add_argument(
        "--proxy-replay",
        type=Path,
        default=DEFAULT_PROXY_REPLAY,
        help=f"PivotBreakout local-proxy replay CSV (default: {DEFAULT_PROXY_REPLAY})",
    )
    parser.add_argument(
        "--contract",
        type=Path,
        default=DEFAULT_CONTRACT,
        help=f"Stage 1 contract markdown path recorded in metadata (default: {DEFAULT_CONTRACT})",
    )
    parser.add_argument("--csv-out", type=Path, help="Write per-trade tier rows to CSV")
    parser.add_argument("--json-out", type=Path, help="Write metadata, summary, and rows to JSON")
    parser.add_argument("--markdown-out", type=Path, help="Write tier assignment summary to Markdown")
    parser.add_argument(
        "--stdout-format",
        choices=["summary", "json", "none"],
        default="summary",
        help="What to print to stdout (default: summary)",
    )
    parser.add_argument(
        "--strict-join",
        action="store_true",
        help="Fail if any state replay row has no matching proxy replay row",
    )
    return parser.parse_args()


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def read_csv(path: Path) -> list[dict[str, str]]:
    if not path.exists():
        raise FileNotFoundError(f"Missing required CSV: {path}")
    with path.open(newline="") as handle:
        return list(csv.DictReader(handle))


def write_csv(path: Path, rows: list[dict[str, Any]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fieldnames: list[str] = []
    seen: set[str] = set()
    priority = [
        "schema_version",
        "play_id",
        "tier_generated_at_utc",
        "research_only",
        "quality_tier",
        "quality_tier_rank",
        "quality_tier_reason_codes",
        "quality_tier_caveats",
        "state_quality_component",
        "proxy_quality_component",
    ]
    for name in priority:
        if any(name in row for row in rows):
            fieldnames.append(name)
            seen.add(name)
    for row in rows:
        for name in row:
            if name not in seen:
                fieldnames.append(name)
                seen.add(name)
    with path.open("w", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def safe_int(value: Any, default: int = 0) -> int:
    if value is None or str(value).strip() == "":
        return default
    try:
        return int(float(str(value).strip()))
    except ValueError:
        return default


def parse_bool(row: dict[str, Any], field: str, parse_warnings: list[str]) -> bool:
    raw = row.get(field, "")
    value = str(raw or "").strip().lower()
    if value in TRUE_VALUES:
        return True
    if value in FALSE_VALUES:
        return False
    parse_warnings.append(f"field_parse_unknown:{field}")
    return False


def row_key(row: dict[str, Any]) -> tuple[str, ...]:
    if row.get("dedupe_key"):
        return ("dedupe_key", str(row["dedupe_key"]))
    return tuple(str(row.get(key, "")) for key in JOIN_KEYS[1:])


def should_copy_proxy_column(name: str, state_row: dict[str, str]) -> bool:
    if name not in state_row:
        return True
    return name.startswith(PROXY_PREFIXES)


def join_rows(state_rows: list[dict[str, str]], proxy_rows: list[dict[str, str]]) -> tuple[list[dict[str, Any]], Counter[str]]:
    proxy_by_key: dict[tuple[str, ...], dict[str, str]] = {}
    duplicate_proxy_keys: Counter[str] = Counter()
    for proxy in proxy_rows:
        key = row_key(proxy)
        if key in proxy_by_key:
            duplicate_proxy_keys["duplicate_proxy_key"] += 1
            continue
        proxy_by_key[key] = proxy

    joined: list[dict[str, Any]] = []
    stats: Counter[str] = Counter()
    for state in state_rows:
        key = row_key(state)
        proxy = proxy_by_key.get(key)
        out: dict[str, Any] = dict(state)
        if proxy is None:
            stats["missing_proxy_join"] += 1
            out.setdefault("orderflow_proxy_join_ok", "False")
            out["quality_join_status"] = "missing_proxy_replay_row"
        else:
            stats["matched_proxy_join"] += 1
            for name, value in proxy.items():
                if should_copy_proxy_column(name, state):
                    out[name] = value
            out["quality_join_status"] = "matched_proxy_replay_row"
        joined.append(out)
    stats.update(duplicate_proxy_keys)
    return joined, stats


def derive_components(row: dict[str, Any]) -> dict[str, Any]:
    parse_warnings: list[str] = []
    state_decision = str(row.get("allocator_replay_decision") or "").strip()

    state_boost = parse_bool(row, "would_have_boosted", parse_warnings) or state_decision == "eligible_boost_research_candidate"
    state_allow = parse_bool(row, "would_have_allowed", parse_warnings) or state_decision == "allow_research_candidate" or state_boost
    state_down = parse_bool(row, "would_have_down_weighted", parse_warnings) or state_decision == "down_weight_research_candidate"
    state_block = parse_bool(row, "would_have_blocked", parse_warnings) or state_decision == "block_research_candidate"
    state_unknown = state_decision not in STATE_DECISIONS

    proxy_confirm_count = safe_int(row.get("orderflow_confirmation_count"))
    proxy_filter_count = safe_int(row.get("orderflow_filter_count"))
    proxy_confirmed = parse_bool(row, "orderflow_proxy_confirmed", parse_warnings) or proxy_confirm_count > 0
    proxy_danger = parse_bool(row, "orderflow_proxy_filtered", parse_warnings) or proxy_filter_count > 0
    proxy_conflicted = parse_bool(row, "orderflow_proxy_conflicted", parse_warnings) or (proxy_confirmed and proxy_danger)
    proxy_neutral = not proxy_confirmed and not proxy_danger

    join_raw = row.get("orderflow_proxy_join_ok", "")
    join_missing = bool(str(join_raw or "").strip()) and not parse_bool(row, "orderflow_proxy_join_ok", parse_warnings)
    if row.get("quality_join_status") == "missing_proxy_replay_row":
        join_missing = True

    if state_block or proxy_danger:
        tier = "D"
        fallback = False
    elif ((state_allow and proxy_conflicted) or (state_boost and proxy_conflicted) or join_missing or state_unknown) and not state_block and not proxy_danger:
        tier = "C"
        fallback = False
    elif state_boost and proxy_confirmed and not proxy_danger and not proxy_conflicted and not join_missing:
        tier = "A+"
        fallback = False
    elif ((state_boost and proxy_neutral) or (state_allow and proxy_confirmed and not state_boost)) and not proxy_danger and not proxy_conflicted and not join_missing:
        tier = "A"
        fallback = False
    elif ((state_allow and proxy_neutral and not state_boost) or (state_down and proxy_confirmed)) and not proxy_danger and not proxy_conflicted and not join_missing:
        tier = "B"
        fallback = False
    else:
        tier = "C"
        fallback = True

    if state_block:
        state_component = "block"
    elif state_down:
        state_component = "down_weight"
    elif state_boost:
        state_component = "boost"
    elif state_allow:
        state_component = "allow"
    else:
        state_component = "unknown"

    if proxy_danger:
        proxy_component = "danger"
    elif proxy_conflicted:
        proxy_component = "conflicted"
    elif proxy_confirmed:
        proxy_component = "confirmed"
    elif proxy_neutral:
        proxy_component = "neutral"
    else:
        proxy_component = "unknown"

    reason_codes = [BASE_REASON[tier]]
    for flag, code in [
        (state_block, "state_block"),
        (state_down, "state_down_weight"),
        (state_boost, "state_boost"),
        (state_allow, "state_allow"),
        (state_unknown, "state_unknown"),
    ]:
        if flag:
            reason_codes.append(code)
    reason_codes.append(f"state_decision:{state_decision or 'blank'}")

    for flag, code in [
        (proxy_danger, "proxy_danger"),
        (proxy_conflicted, "proxy_conflicted"),
        (proxy_confirmed, "proxy_confirmed"),
        (proxy_neutral, "proxy_neutral"),
        (join_missing, "proxy_join_missing"),
    ]:
        if flag:
            reason_codes.append(code)

    confirm_codes = str(row.get("orderflow_proxy_reason_codes") or "").strip()
    filter_codes = str(row.get("orderflow_proxy_filter_codes") or "").strip()
    if confirm_codes:
        reason_codes.append(f"proxy_confirm_codes:{confirm_codes}")
    if filter_codes:
        reason_codes.append(f"proxy_filter_codes:{filter_codes}")
    if fallback:
        reason_codes.append("tier_fallback_unmatched")

    caveats = list(BASE_CAVEATS)
    score_status = str(row.get("score_status") or "").strip()
    score_bucket = str(row.get("score_bucket") or "").strip()
    final_score = str(row.get("final_score") or "").strip()
    if score_status:
        caveats.append(f"score_status:{score_status}")
    if score_bucket:
        caveats.append(f"score_bucket:{score_bucket}")
    caveats.append("final_score_present_read_only" if final_score else "final_score_missing")
    caveats.extend(parse_warnings)
    if join_missing:
        caveats.append("join_missing")

    return {
        "quality_tier": tier,
        "quality_tier_rank": TIER_RANK[tier],
        "quality_tier_reason_codes": ";".join(dict.fromkeys(reason_codes)),
        "quality_tier_caveats": ";".join(dict.fromkeys(caveats)),
        "state_quality_component": state_component,
        "proxy_quality_component": proxy_component,
    }


def assign_tiers(rows: list[dict[str, Any]], generated_at: str) -> list[dict[str, Any]]:
    out_rows: list[dict[str, Any]] = []
    for row in rows:
        assigned = derive_components(row)
        out: dict[str, Any] = dict(row)
        if row.get("schema_version"):
            out["source_replay_schema_version"] = row.get("schema_version")
        if row.get("play_id"):
            out["source_replay_play_id"] = row.get("play_id")
        out.update(
            {
                "schema_version": SCHEMA_VERSION,
                "play_id": PLAY_ID,
                "tier_generated_at_utc": generated_at,
                "research_only": "True",
            }
        )
        out.update(assigned)
        out_rows.append(out)
    return out_rows


def summarize(rows: list[dict[str, Any]], join_stats: Counter[str]) -> dict[str, Any]:
    tier_counts = Counter(str(row.get("quality_tier")) for row in rows)
    state_counts = Counter(str(row.get("state_quality_component")) for row in rows)
    proxy_counts = Counter(str(row.get("proxy_quality_component")) for row in rows)
    return {
        "total_rows": len(rows),
        "tier_counts": {tier: tier_counts.get(tier, 0) for tier in ["A+", "A", "B", "C", "D"]},
        "state_component_counts": dict(sorted(state_counts.items())),
        "proxy_component_counts": dict(sorted(proxy_counts.items())),
        "join_stats": dict(sorted(join_stats.items())),
        "research_only": True,
        "non_blocking": True,
        "paper_or_live_approved": False,
    }


def write_json(path: Path, payload: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n")


def write_markdown(path: Path, metadata: dict[str, Any], summary: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    tier_counts = summary["tier_counts"]
    lines = [
        "# PivotBreakout quality-tier assignment summary",
        "",
        f"- Play: `{PLAY_ID}`",
        f"- Schema: `{SCHEMA_VERSION}`",
        f"- Generated UTC: `{metadata['generated_at_utc']}`",
        f"- State replay: `{metadata['state_replay']}`",
        f"- Proxy replay: `{metadata['proxy_replay']}`",
        f"- Contract: `{metadata['contract']}`",
        "- Boundary: research-only, non-blocking observation; no paper/live approval.",
        "- Local proxy caveat: OHLCV-derived proxy only, not true exchange orderflow.",
        "- Final-score boundary: tiers do not recompute or replace `final_score`.",
        "",
        "## Tier distribution",
        "",
        "| Tier | Rows |",
        "|---|---:|",
    ]
    for tier in ["A+", "A", "B", "C", "D"]:
        lines.append(f"| {tier} | {tier_counts.get(tier, 0)} |")
    lines.extend([
        "",
        "## Join stats",
        "",
        "| Stat | Count |",
        "|---|---:|",
    ])
    for key, value in summary.get("join_stats", {}).items():
        lines.append(f"| `{key}` | {value} |")
    lines.extend([
        "",
        "## Safety notes",
        "",
        "This report is Stage 2 tool output only. It is not Stage 3 historical performance analysis, not a trading signal, and not approval for paper/live execution.",
        "",
    ])
    path.write_text("\n".join(lines))


def main() -> int:
    args = parse_args()
    generated_at = utc_now()

    state_rows = read_csv(args.state_replay)
    proxy_rows = read_csv(args.proxy_replay)
    joined, join_stats = join_rows(state_rows, proxy_rows)
    if args.strict_join and join_stats.get("missing_proxy_join", 0):
        raise SystemExit(f"Strict join failed: {join_stats['missing_proxy_join']} state rows lacked proxy rows")

    rows = assign_tiers(joined, generated_at)
    summary = summarize(rows, join_stats)
    metadata = {
        "schema_version": SCHEMA_VERSION,
        "play_id": PLAY_ID,
        "generated_at_utc": generated_at,
        "state_replay": str(args.state_replay),
        "proxy_replay": str(args.proxy_replay),
        "contract": str(args.contract),
        "safety_boundary": "research-only; non-blocking; no network/API/secrets/trading/container changes",
        "local_proxy_caveat": "OHLCV-derived local proxy only; not true exchange orderflow",
        "final_score_boundary": "quality tiers do not recompute, replace, or blend into final_score",
    }

    if args.csv_out:
        write_csv(args.csv_out, rows)
    if args.json_out:
        write_json(args.json_out, {"metadata": metadata, "summary": summary, "rows": rows})
    if args.markdown_out:
        write_markdown(args.markdown_out, metadata, summary)

    if args.stdout_format == "json":
        print(json.dumps({"metadata": metadata, "summary": summary}, indent=2, sort_keys=True))
    elif args.stdout_format == "summary":
        print(f"Pivot quality tiers assigned: {summary['total_rows']} rows")
        print("Tier counts: " + ", ".join(f"{tier}={summary['tier_counts'][tier]}" for tier in ["A+", "A", "B", "C", "D"]))
        print("Boundary: research-only, non-blocking; no paper/live approval")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except BrokenPipeError:
        raise SystemExit(1)
