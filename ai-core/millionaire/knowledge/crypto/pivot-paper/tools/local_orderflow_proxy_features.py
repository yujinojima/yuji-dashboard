#!/usr/bin/env python3
"""Generate research-only local orderflow proxy features from OHLCV.

This CLI is intentionally offline-only. It reads local Freqtrade OHLCV files,
computes deterministic candle-derived proxy features, and writes a schema-aligned
CSV for research/replay. It never calls an exchange, uses secrets, starts
containers, places trades, or performs network access.

Important: these outputs are local OHLCV proxies, not true orderflow. They do
not observe CVD, taker side, open interest, funding, liquidation prints, or
order book depth.
"""

from __future__ import annotations

import argparse
import csv
import math
import sys
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import numpy as np
import pandas as pd

PLAY_ID = "2026-05-20-local-orderflow-proxy-features"
SCHEMA_VERSION = "v0.1-research"
DEFAULT_INPUT_DIR = Path("freqtrade/user_data/data/binance")
DEFAULT_MARKET_STATE_TEMPLATE = Path("ai-core/plays/outputs/market-state/market-state-binance-{timeframe}.csv")
DEFAULT_PAIRS = ["BTC/USDT", "ETH/USDT", "SOL/USDT"]
TARGET_FEATURES = [
    "volume_impulse_zscore",
    "close_location_value",
    "profile_acceptance",
    "profile_rejection",
    "distance_to_poc_pct",
    "value_area_position",
    "absorption_support_proxy",
    "absorption_resistance_proxy",
    "sweep_reclaim_volume_confirmed",
    "late_volume_climax_proxy",
]
EPS = 1e-12


@dataclass(frozen=True)
class Params:
    volume_lookback: int
    profile_lookback: int
    swing_lookback: int
    late_climax_lookback: int
    z_confirm: float
    z_extreme: float
    clv_bull: float
    clv_bear: float
    wick_ratio_min: float
    failed_progress_pct: float
    profile_bin_count: int
    value_area_pct: float
    poc_near_pct: float
    min_volume_lookback: int
    min_profile_lookback: int
    min_swing_lookback: int


@dataclass(frozen=True)
class ProfilePoint:
    poc: float
    value_area_low: float
    value_area_high: float
    ready: bool


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description=(
            "Generate local OHLCV-derived orderflow proxy features. Offline only: "
            "no network, exchange/API, secrets, trading, or container actions."
        )
    )
    parser.add_argument("--input-dir", type=Path, default=DEFAULT_INPUT_DIR, help=f"Freqtrade OHLCV directory (default: {DEFAULT_INPUT_DIR})")
    parser.add_argument("--output", "--csv-out", dest="output", type=Path, required=True, help="Output feature CSV path")
    parser.add_argument("--exchange", default="binance", help="Exchange label for output rows (default: binance)")
    parser.add_argument("--timeframe", default="4h", help="Timeframe to read/write (default: 4h)")
    parser.add_argument("--pair", action="append", dest="pairs", help="Pair to process, e.g. BTC/USDT. Repeatable. Default: BTC/USDT, ETH/USDT, SOL/USDT")
    parser.add_argument(
        "--market-state-csv",
        type=Path,
        help="Optional market-state CSV to join by exchange/pair/timeframe/date for context and sweep labels. Default resolves from --market-state-template if present.",
    )
    parser.add_argument(
        "--market-state-template",
        type=Path,
        default=DEFAULT_MARKET_STATE_TEMPLATE,
        help=f"Market-state filename template supporting {{timeframe}} (default: {DEFAULT_MARKET_STATE_TEMPLATE})",
    )
    parser.add_argument("--no-market-state", action="store_true", help="Do not join market-state labels; use local sweep geometry only")
    parser.add_argument("--volume-lookback", type=int, default=120)
    parser.add_argument("--profile-lookback", type=int, default=120)
    parser.add_argument("--swing-lookback", type=int, default=20)
    parser.add_argument("--late-climax-lookback", type=int, default=20)
    parser.add_argument("--z-confirm", type=float, default=1.5)
    parser.add_argument("--z-extreme", type=float, default=2.0)
    parser.add_argument("--clv-bull", type=float, default=0.5)
    parser.add_argument("--clv-bear", type=float, default=-0.5)
    parser.add_argument("--wick-ratio-min", type=float, default=0.45)
    parser.add_argument("--failed-progress-pct", type=float, default=0.002)
    parser.add_argument("--profile-bin-count", type=int, default=48)
    parser.add_argument("--value-area-pct", type=float, default=0.70)
    parser.add_argument("--poc-near-pct", type=float, default=0.005)
    parser.add_argument("--min-volume-lookback", type=int, default=30)
    parser.add_argument("--min-profile-lookback", type=int, default=30)
    parser.add_argument("--min-swing-lookback", type=int, default=20)
    parser.add_argument("--stdout-format", choices=["summary", "none"], default="summary", help="Print summary after writing (default: summary)")
    return parser.parse_args()


def normalize_pair(pair: str) -> str:
    text = pair.strip().upper().replace("_", "/")
    if "/" not in text and text.endswith("USDT"):
        text = text[:-4] + "/USDT"
    return text


def pair_slug(pair: str) -> str:
    return normalize_pair(pair).replace("/", "_")


def parse_dt(value: Any) -> pd.Timestamp:
    ts = pd.Timestamp(value)
    if ts.tzinfo is None:
        ts = ts.tz_localize("UTC")
    else:
        ts = ts.tz_convert("UTC")
    return ts


def iso_z(value: Any) -> str:
    ts = parse_dt(value)
    return ts.isoformat().replace("+00:00", "Z")


def candle_close_ts(value: Any, timeframe: str) -> str:
    ts = parse_dt(value)
    delta = pd.Timedelta(timeframe)
    return (ts + delta).isoformat().replace("+00:00", "Z")


def read_ohlcv(input_dir: Path, pair: str, timeframe: str) -> pd.DataFrame:
    slug = pair_slug(pair)
    candidates = [
        input_dir / f"{slug}-{timeframe}.feather",
        input_dir / f"{slug}-{timeframe}.csv",
        input_dir / f"{slug}-{timeframe}.json",
    ]
    path = next((p for p in candidates if p.exists()), None)
    if path is None:
        raise FileNotFoundError(f"No local OHLCV file found for {pair} {timeframe}; tried: {', '.join(str(p) for p in candidates)}")

    if path.suffix == ".feather":
        df = pd.read_feather(path)
    elif path.suffix == ".csv":
        df = pd.read_csv(path)
    elif path.suffix == ".json":
        df = pd.read_json(path)
    else:  # pragma: no cover - guarded by candidates
        raise ValueError(f"Unsupported OHLCV file type: {path}")

    required = ["date", "open", "high", "low", "close", "volume"]
    missing = [c for c in required if c not in df.columns]
    if missing:
        raise ValueError(f"{path} missing required OHLCV columns: {missing}")

    df = df[required].copy()
    df["date"] = pd.to_datetime(df["date"], utc=True)
    for col in ["open", "high", "low", "close", "volume"]:
        df[col] = pd.to_numeric(df[col], errors="coerce")
    df = df.sort_values("date").drop_duplicates("date", keep="last").reset_index(drop=True)
    df.attrs["source_path"] = str(path)
    return df


def read_market_state(path: Path | None, exchange: str, timeframe: str) -> dict[tuple[str, pd.Timestamp], dict[str, str]]:
    if path is None or not path.exists():
        return {}
    df = pd.read_csv(path)
    required = {"date", "exchange", "pair", "timeframe"}
    if not required.issubset(df.columns):
        raise ValueError(f"Market-state CSV missing required columns {sorted(required)}: {path}")
    df["date"] = pd.to_datetime(df["date"], utc=True)
    df = df[(df["exchange"] == exchange) & (df["timeframe"] == timeframe)].copy()
    state: dict[tuple[str, pd.Timestamp], dict[str, str]] = {}
    for row in df.to_dict("records"):
        state[(str(row["pair"]), pd.Timestamp(row["date"]))] = {k: "" if pd.isna(v) else str(v) for k, v in row.items()}
    return state


def resolve_market_state_path(args: argparse.Namespace) -> Path | None:
    if args.no_market_state:
        return None
    if args.market_state_csv:
        return args.market_state_csv
    text = str(args.market_state_template).format(timeframe=args.timeframe)
    path = Path(text)
    return path if path.exists() else None


def compute_profile_for_window(window: pd.DataFrame, bin_count: int, value_area_pct: float, min_count: int) -> ProfilePoint:
    if len(window) < min_count:
        return ProfilePoint(math.nan, math.nan, math.nan, False)
    lows = window["low"].to_numpy(dtype=float)
    highs = window["high"].to_numpy(dtype=float)
    volumes = window["volume"].to_numpy(dtype=float)
    profile_min = float(np.nanmin(lows))
    profile_max = float(np.nanmax(highs))
    if not np.isfinite(profile_min) or not np.isfinite(profile_max) or profile_max <= profile_min:
        return ProfilePoint(math.nan, math.nan, math.nan, False)

    edges = np.linspace(profile_min, profile_max, bin_count + 1)
    acc = np.zeros(bin_count, dtype=float)
    for low, high, volume in zip(lows, highs, volumes):
        if not np.isfinite(low) or not np.isfinite(high) or not np.isfinite(volume) or volume <= 0:
            continue
        left = int(np.searchsorted(edges, low, side="right") - 1)
        right = int(np.searchsorted(edges, high, side="left"))
        left = max(0, min(bin_count - 1, left))
        right = max(left, min(bin_count - 1, right))
        count = right - left + 1
        acc[left : right + 1] += volume / count

    total = float(acc.sum())
    if total <= 0:
        return ProfilePoint(math.nan, math.nan, math.nan, False)

    poc_idx = int(np.argmax(acc))
    midpoint = (edges[poc_idx] + edges[poc_idx + 1]) / 2.0
    order = np.argsort(acc)[::-1]
    chosen: list[int] = []
    running = 0.0
    for idx in order:
        chosen.append(int(idx))
        running += float(acc[idx])
        if running >= total * value_area_pct:
            break
    va_low = float(edges[min(chosen)])
    va_high = float(edges[max(chosen) + 1])
    return ProfilePoint(float(midpoint), va_low, va_high, True)


def compute_profiles(df: pd.DataFrame, params: Params) -> list[ProfilePoint]:
    profiles: list[ProfilePoint] = []
    for idx in range(len(df)):
        start = max(0, idx - params.profile_lookback + 1)
        profiles.append(
            compute_profile_for_window(
                df.iloc[start : idx + 1],
                params.profile_bin_count,
                params.value_area_pct,
                params.min_profile_lookback,
            )
        )
    return profiles


def add_base_features(df: pd.DataFrame, params: Params) -> pd.DataFrame:
    out = df.copy()
    safe_range = (out["high"] - out["low"]).clip(lower=EPS)
    out["range"] = out["high"] - out["low"]
    out["upper_wick"] = out["high"] - out[["open", "close"]].max(axis=1)
    out["lower_wick"] = out[["open", "close"]].min(axis=1) - out["low"]
    out["upper_wick_ratio"] = out["upper_wick"] / safe_range
    out["lower_wick_ratio"] = out["lower_wick"] / safe_range
    out["close_location_value"] = ((out["close"] - out["low"]) / safe_range) * 2.0 - 1.0

    vol_mean = out["volume"].rolling(params.volume_lookback, min_periods=params.min_volume_lookback).mean().shift(1)
    vol_std = out["volume"].rolling(params.volume_lookback, min_periods=params.min_volume_lookback).std(ddof=0).shift(1)
    out["volume_impulse_zscore"] = (out["volume"] - vol_mean) / vol_std.replace(0, np.nan)

    out["support_ref"] = out["low"].rolling(params.swing_lookback, min_periods=params.min_swing_lookback).min().shift(1)
    out["resistance_ref"] = out["high"].rolling(params.swing_lookback, min_periods=params.min_swing_lookback).max().shift(1)
    out["prior_high_late"] = out["high"].rolling(params.late_climax_lookback, min_periods=params.late_climax_lookback).max().shift(1)
    out["prior_low_late"] = out["low"].rolling(params.late_climax_lookback, min_periods=params.late_climax_lookback).min().shift(1)
    out["ret_late"] = out["close"] / out["close"].shift(params.late_climax_lookback) - 1.0
    return out


def feature_meta(feature_name: str) -> tuple[str, str, int, str, str]:
    if feature_name in {"volume_impulse_zscore", "close_location_value", "late_volume_climax_proxy"}:
        family = "large_trade_volume_impulse"
    elif feature_name in {"profile_acceptance", "profile_rejection", "distance_to_poc_pct", "value_area_position"}:
        family = "volume_profile"
    elif feature_name in {"absorption_support_proxy", "absorption_resistance_proxy"}:
        family = "absorption"
    else:
        family = "local_proxy"

    role = {
        "volume_impulse_zscore": "confirmation",
        "close_location_value": "confirmation",
        "profile_acceptance": "confirmation",
        "profile_rejection": "filter",
        "distance_to_poc_pct": "entry_aid",
        "value_area_position": "entry_aid",
        "absorption_support_proxy": "confirmation",
        "absorption_resistance_proxy": "filter",
        "sweep_reclaim_volume_confirmed": "confirmation",
        "late_volume_climax_proxy": "filter",
    }[feature_name]
    lookback = {
        "volume_impulse_zscore": 120,
        "close_location_value": 0,
        "profile_acceptance": 120,
        "profile_rejection": 120,
        "distance_to_poc_pct": 120,
        "value_area_position": 120,
        "absorption_support_proxy": 20,
        "absorption_resistance_proxy": 20,
        "sweep_reclaim_volume_confirmed": 20,
        "late_volume_climax_proxy": 20,
    }[feature_name]
    unit = {
        "volume_impulse_zscore": "zscore",
        "close_location_value": "clv_-1_to_1",
        "profile_acceptance": "boolean_0_1",
        "profile_rejection": "boolean_0_1",
        "distance_to_poc_pct": "pct_decimal",
        "value_area_position": "position",
        "absorption_support_proxy": "boolean_0_1",
        "absorption_resistance_proxy": "boolean_0_1",
        "sweep_reclaim_volume_confirmed": "boolean_0_1",
        "late_volume_climax_proxy": "boolean_0_1",
    }[feature_name]
    description = {
        "volume_impulse_zscore": "Trailing rolling volume z-score excluding current candle.",
        "close_location_value": "Close location in candle range scaled -1 to +1.",
        "profile_acceptance": "Close above prior approximate value area on high volume and bullish CLV.",
        "profile_rejection": "Probe outside prior approximate value area that fails to hold on high volume.",
        "distance_to_poc_pct": "Close distance from current approximate rolling POC as pct decimal.",
        "value_area_position": "Close location relative to current approximate value area.",
        "absorption_support_proxy": "Downside support probe/reclaim with lower wick and elevated volume.",
        "absorption_resistance_proxy": "Upside resistance probe/rejection with upper wick and elevated volume.",
        "sweep_reclaim_volume_confirmed": "Downside sweep/reclaim confirmed by bullish CLV and elevated volume.",
        "late_volume_climax_proxy": "High-volume late extension with close against extension direction.",
    }[feature_name]
    return family, role, lookback, unit, description


def finite_or_blank(value: Any) -> float | str:
    if value is None:
        return ""
    try:
        f = float(value)
    except (TypeError, ValueError):
        return ""
    return f if np.isfinite(f) else ""


def bool_int(value: bool) -> int:
    return 1 if bool(value) else 0


def classify_clv(value: float, params: Params) -> tuple[str, str]:
    if not np.isfinite(value):
        return "unknown", "unknown"
    if value >= params.clv_bull:
        return "bullish", "confirming"
    if value <= params.clv_bear:
        return "bearish", "confirming"
    return "neutral", "neutral"


def profile_position_label(value: float) -> str:
    if not np.isfinite(value):
        return "unknown"
    if value == -1:
        return "support"
    if value == 1:
        return "acceptance"
    return "neutral"


def build_feature_rows(
    df: pd.DataFrame,
    pair: str,
    exchange: str,
    timeframe: str,
    source_dataset: str,
    market_state: dict[tuple[str, pd.Timestamp], dict[str, str]],
    params: Params,
    generated_at: str,
) -> list[dict[str, Any]]:
    df = add_base_features(df, params)
    profiles = compute_profiles(df, params)

    rows: list[dict[str, Any]] = []
    for idx, candle in df.iterrows():
        date = pd.Timestamp(candle["date"])
        profile = profiles[idx]
        prev_profile = profiles[idx - 1] if idx > 0 else ProfilePoint(math.nan, math.nan, math.nan, False)
        z = float(candle["volume_impulse_zscore"]) if np.isfinite(candle["volume_impulse_zscore"]) else math.nan
        clv = float(candle["close_location_value"]) if np.isfinite(candle["close_location_value"]) else math.nan
        close = float(candle["close"])
        high = float(candle["high"])
        low = float(candle["low"])
        support_ref = float(candle["support_ref"]) if np.isfinite(candle["support_ref"]) else math.nan
        resistance_ref = float(candle["resistance_ref"]) if np.isfinite(candle["resistance_ref"]) else math.nan

        profile_acceptance = bool(
            prev_profile.ready
            and close > prev_profile.value_area_high
            and clv >= params.clv_bull
            and z >= params.z_confirm
        )
        upside_profile_rejection = bool(
            prev_profile.ready
            and high > prev_profile.value_area_high
            and close <= prev_profile.value_area_high
            and clv <= 0
            and z >= params.z_confirm
        )
        downside_profile_rejection = bool(
            prev_profile.ready
            and low < prev_profile.value_area_low
            and close >= prev_profile.value_area_low
            and clv >= 0
            and z >= params.z_confirm
        )
        profile_rejection = upside_profile_rejection or downside_profile_rejection
        distance_to_poc = (close - profile.poc) / close if profile.ready and close else math.nan
        if profile.ready:
            if close < profile.value_area_low:
                value_area_position = -1.0
            elif close > profile.value_area_high:
                value_area_position = 1.0
            else:
                value_area_position = (close - profile.value_area_low) / max(profile.value_area_high - profile.value_area_low, EPS)
        else:
            value_area_position = math.nan

        absorption_support = bool(
            np.isfinite(support_ref)
            and low < support_ref
            and close >= support_ref * (1 - params.failed_progress_pct)
            and float(candle["lower_wick_ratio"]) >= params.wick_ratio_min
            and clv >= 0
            and z >= params.z_confirm
        )
        absorption_resistance = bool(
            np.isfinite(resistance_ref)
            and high > resistance_ref
            and close <= resistance_ref * (1 + params.failed_progress_pct)
            and float(candle["upper_wick_ratio"]) >= params.wick_ratio_min
            and clv <= 0
            and z >= params.z_confirm
        )

        state = market_state.get((pair, date), {})
        sweep_label = state.get("liquidity_sweep_fakeout_proxy", "")
        local_downside_sweep = bool(
            np.isfinite(support_ref)
            and low < support_ref
            and close >= support_ref
            and clv >= params.clv_bull
        )
        sweep_reclaim_confirmed = bool(
            ((sweep_label == "downside_sweep_reclaim") or (not sweep_label and local_downside_sweep))
            and clv >= params.clv_bull
            and z >= params.z_confirm
        )

        late_bull_climax = bool(
            np.isfinite(candle["prior_high_late"])
            and high >= float(candle["prior_high_late"])
            and np.isfinite(candle["ret_late"])
            and float(candle["ret_late"]) > 0
            and z >= params.z_extreme
            and clv <= 0
        )
        late_bear_climax = bool(
            np.isfinite(candle["prior_low_late"])
            and low <= float(candle["prior_low_late"])
            and np.isfinite(candle["ret_late"])
            and float(candle["ret_late"]) < 0
            and z >= params.z_extreme
            and clv >= 0
        )
        late_volume_climax = late_bull_climax or late_bear_climax

        values = {
            "volume_impulse_zscore": z,
            "close_location_value": clv,
            "profile_acceptance": bool_int(profile_acceptance),
            "profile_rejection": bool_int(profile_rejection),
            "distance_to_poc_pct": distance_to_poc,
            "value_area_position": value_area_position,
            "absorption_support_proxy": bool_int(absorption_support),
            "absorption_resistance_proxy": bool_int(absorption_resistance),
            "sweep_reclaim_volume_confirmed": bool_int(sweep_reclaim_confirmed),
            "late_volume_climax_proxy": bool_int(late_volume_climax),
        }

        for feature_name in TARGET_FEATURES:
            family, role, default_lookback, unit, description = feature_meta(feature_name)
            lookback = {
                "volume_impulse_zscore": params.volume_lookback,
                "close_location_value": 0,
                "profile_acceptance": params.profile_lookback,
                "profile_rejection": params.profile_lookback,
                "distance_to_poc_pct": params.profile_lookback,
                "value_area_position": params.profile_lookback,
                "absorption_support_proxy": params.swing_lookback,
                "absorption_resistance_proxy": params.swing_lookback,
                "sweep_reclaim_volume_confirmed": params.swing_lookback,
                "late_volume_climax_proxy": params.late_climax_lookback,
            }.get(feature_name, default_lookback)

            value = values[feature_name]
            feature_zscore = z if feature_name == "volume_impulse_zscore" else ""
            direction = "neutral"
            label = "neutral"
            reason_codes: list[str] = []
            interaction_type = "neutral"

            if feature_name == "volume_impulse_zscore":
                if not np.isfinite(value):
                    direction, label = "unknown", "unknown"
                elif value >= params.z_extreme:
                    direction, label = "neutral", "impulse"
                    reason_codes.append("volume_impulse_extreme_proxy")
                elif value >= params.z_confirm:
                    direction, label = "neutral", "impulse"
                    reason_codes.append("volume_impulse_high_proxy")
            elif feature_name == "close_location_value":
                direction, label = classify_clv(float(value), params)
            elif feature_name == "profile_acceptance":
                direction = "bullish" if value == 1 else "neutral"
                label = "acceptance" if value == 1 else "neutral"
                if value == 1:
                    reason_codes.append("breakout_profile_acceptance_proxy")
                    interaction_type = "best_case"
            elif feature_name == "profile_rejection":
                if value == 1:
                    direction = "bearish" if upside_profile_rejection else "bullish"
                    label = "rejection"
                    reason_codes.append("profile_rejection_proxy")
                    interaction_type = "danger" if upside_profile_rejection else "best_case"
            elif feature_name == "distance_to_poc_pct":
                if not np.isfinite(value):
                    direction, label = "unknown", "unknown"
                elif abs(value) <= params.poc_near_pct:
                    label = "neutral"
                    reason_codes.append("near_local_poc_proxy")
                elif value > 0:
                    label = "acceptance"
                    reason_codes.append("above_local_poc_proxy")
                else:
                    label = "support"
                    reason_codes.append("below_local_poc_proxy")
            elif feature_name == "value_area_position":
                if not np.isfinite(value):
                    direction, label = "unknown", "unknown"
                else:
                    label = profile_position_label(float(value))
                    if value == 1:
                        reason_codes.append("above_value_area_proxy")
                    elif value == -1:
                        reason_codes.append("below_value_area_proxy")
            elif feature_name == "absorption_support_proxy":
                direction = "bullish" if value == 1 else "neutral"
                label = "absorbed" if value == 1 else "neutral"
                if value == 1:
                    reason_codes.append("support_absorption_proxy")
                    interaction_type = "best_case"
            elif feature_name == "absorption_resistance_proxy":
                direction = "bearish" if value == 1 else "neutral"
                label = "absorbed" if value == 1 else "neutral"
                if value == 1:
                    reason_codes.append("resistance_absorption_proxy")
                    interaction_type = "danger"
            elif feature_name == "sweep_reclaim_volume_confirmed":
                direction = "bullish" if value == 1 else "neutral"
                label = "confirming" if value == 1 else "neutral"
                if value == 1:
                    reason_codes.append("downside_sweep_reclaim_volume_confirmed_proxy")
                    interaction_type = "best_case"
            elif feature_name == "late_volume_climax_proxy":
                if value == 1:
                    direction = "risk_off" if late_bull_climax else "bullish"
                    label = "exhausted"
                    reason_codes.append("late_volume_climax_proxy")
                    interaction_type = "danger" if late_bull_climax else "best_case"

            rows.append(
                {
                    "schema_version": SCHEMA_VERSION,
                    "generated_at": generated_at,
                    "play_id": PLAY_ID,
                    "research_only": True,
                    "exchange": exchange,
                    "venue_type": "derived_local",
                    "pair": pair,
                    "symbol_raw": pair_slug(pair).replace("_", ""),
                    "timeframe": timeframe,
                    "candle_open_ts": iso_z(date),
                    "candle_close_ts": candle_close_ts(date, timeframe),
                    "feature_family": family,
                    "feature_name": feature_name,
                    "feature_role": role,
                    "feature_value": finite_or_blank(value),
                    "feature_unit": unit,
                    "feature_zscore": finite_or_blank(feature_zscore),
                    "feature_percentile": "",
                    "feature_direction": direction,
                    "feature_label": label,
                    "lookback_candles": lookback,
                    "lookback_description": description,
                    "source_type": "derived_local_proxy",
                    "source_dataset": source_dataset,
                    "source_grain": "ohlcv",
                    "source_confidence": "proxy_only",
                    "data_access_status": "build_now_local",
                    "market_state_key": state.get("state_key", ""),
                    "trend_vs_range": state.get("trend_vs_range", ""),
                    "volatility_compression_expansion": state.get("volatility_compression_expansion", ""),
                    "relative_strength_vs_btc_eth": state.get("relative_strength_vs_btc_eth", ""),
                    "reclaim_breakdown": state.get("reclaim_breakdown", ""),
                    "liquidity_sweep_fakeout_proxy": sweep_label,
                    "strategy_family_fit": "PivotBreakout",
                    "interaction_type": interaction_type,
                    "reason_codes": ";".join(reason_codes),
                    "notes": "Local OHLCV proxy; not true orderflow. Does not observe CVD, taker side, OI, funding, liquidations, or order book depth.",
                    "input_open": finite_or_blank(candle["open"]),
                    "input_high": finite_or_blank(candle["high"]),
                    "input_low": finite_or_blank(candle["low"]),
                    "input_close": finite_or_blank(candle["close"]),
                    "input_volume": finite_or_blank(candle["volume"]),
                    "poc_price": finite_or_blank(profile.poc),
                    "value_area_low": finite_or_blank(profile.value_area_low),
                    "value_area_high": finite_or_blank(profile.value_area_high),
                    "support_ref": finite_or_blank(support_ref),
                    "resistance_ref": finite_or_blank(resistance_ref),
                }
            )
    return rows


FIELDNAMES = [
    "schema_version",
    "generated_at",
    "play_id",
    "research_only",
    "exchange",
    "venue_type",
    "pair",
    "symbol_raw",
    "timeframe",
    "candle_open_ts",
    "candle_close_ts",
    "feature_family",
    "feature_name",
    "feature_role",
    "feature_value",
    "feature_unit",
    "feature_zscore",
    "feature_percentile",
    "feature_direction",
    "feature_label",
    "lookback_candles",
    "lookback_description",
    "source_type",
    "source_dataset",
    "source_grain",
    "source_confidence",
    "data_access_status",
    "market_state_key",
    "trend_vs_range",
    "volatility_compression_expansion",
    "relative_strength_vs_btc_eth",
    "reclaim_breakdown",
    "liquidity_sweep_fakeout_proxy",
    "strategy_family_fit",
    "interaction_type",
    "reason_codes",
    "notes",
    "input_open",
    "input_high",
    "input_low",
    "input_close",
    "input_volume",
    "poc_price",
    "value_area_low",
    "value_area_high",
    "support_ref",
    "resistance_ref",
]


def write_csv(path: Path, rows: list[dict[str, Any]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=FIELDNAMES, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)


def main() -> int:
    args = parse_args()
    params = Params(
        volume_lookback=args.volume_lookback,
        profile_lookback=args.profile_lookback,
        swing_lookback=args.swing_lookback,
        late_climax_lookback=args.late_climax_lookback,
        z_confirm=args.z_confirm,
        z_extreme=args.z_extreme,
        clv_bull=args.clv_bull,
        clv_bear=args.clv_bear,
        wick_ratio_min=args.wick_ratio_min,
        failed_progress_pct=args.failed_progress_pct,
        profile_bin_count=args.profile_bin_count,
        value_area_pct=args.value_area_pct,
        poc_near_pct=args.poc_near_pct,
        min_volume_lookback=args.min_volume_lookback,
        min_profile_lookback=args.min_profile_lookback,
        min_swing_lookback=args.min_swing_lookback,
    )
    pairs = [normalize_pair(p) for p in (args.pairs or DEFAULT_PAIRS)]
    generated_at = datetime.now(timezone.utc).isoformat().replace("+00:00", "Z")
    market_state_path = resolve_market_state_path(args)
    market_state = read_market_state(market_state_path, args.exchange, args.timeframe)

    all_rows: list[dict[str, Any]] = []
    summaries: list[str] = []
    for pair in pairs:
        df = read_ohlcv(args.input_dir, pair, args.timeframe)
        rows = build_feature_rows(
            df=df,
            pair=pair,
            exchange=args.exchange,
            timeframe=args.timeframe,
            source_dataset=str(args.input_dir),
            market_state=market_state,
            params=params,
            generated_at=generated_at,
        )
        all_rows.extend(rows)
        summaries.append(
            f"{pair}: candles={len(df)} feature_rows={len(rows)} range={iso_z(df['date'].iloc[0])}->{iso_z(df['date'].iloc[-1])} source={df.attrs.get('source_path', '')}"
        )

    write_csv(args.output, all_rows)
    if args.stdout_format == "summary":
        print("local_orderflow_proxy_features complete")
        print(f"output={args.output}")
        print(f"rows={len(all_rows)} features_per_candle={len(TARGET_FEATURES)}")
        print(f"market_state_csv={market_state_path or ''}")
        for line in summaries:
            print(line)
        print("boundary=offline research-only local OHLCV proxies; not true orderflow")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except BrokenPipeError:
        raise SystemExit(1)
    except Exception as exc:
        print(f"error: {exc}", file=sys.stderr)
        raise SystemExit(2)
