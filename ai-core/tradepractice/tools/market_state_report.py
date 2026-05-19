#!/usr/bin/env python3
"""Deterministic local-OHLCV market-state labeller for Freqtrade data.

Reads local Freqtrade feather OHLCV files only. No network calls, no config/env reads.
Emits candle-level CSV labels and a compact markdown summary suitable for later
prim × state grouping.
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass
from pathlib import Path
from typing import Iterable

import numpy as np
import pandas as pd


DEFAULT_DATA_DIR = Path("freqtrade/user_data/data")
DEFAULT_OUT_DIR = Path("ai-core/plays/outputs/market-state")
REQUIRED_COLUMNS = {"date", "open", "high", "low", "close", "volume"}


@dataclass(frozen=True)
class OhlcvFile:
    exchange: str
    pair: str
    timeframe: str
    path: Path


def parse_ohlcv_file(path: Path, data_dir: Path) -> OhlcvFile | None:
    if path.name.endswith("-trades.feather") or not path.name.endswith(".feather"):
        return None
    rel = path.relative_to(data_dir)
    if len(rel.parts) < 2:
        return None
    exchange = rel.parts[0]
    stem = path.stem
    if "-" not in stem:
        return None
    pair_token, timeframe = stem.rsplit("-", 1)
    pair = pair_token.replace("_", "/")
    return OhlcvFile(exchange=exchange, pair=pair, timeframe=timeframe, path=path)


def ema(series: pd.Series, period: int) -> pd.Series:
    return series.ewm(span=period, adjust=False).mean()


def true_range(df: pd.DataFrame) -> pd.Series:
    high_low = df["high"] - df["low"]
    high_close = (df["high"] - df["close"].shift()).abs()
    low_close = (df["low"] - df["close"].shift()).abs()
    return pd.concat([high_low, high_close, low_close], axis=1).max(axis=1)


def atr(df: pd.DataFrame, period: int = 14) -> pd.Series:
    return true_range(df).rolling(period, min_periods=period).mean()


def adx(df: pd.DataFrame, period: int = 14) -> pd.Series:
    up_move = df["high"].diff()
    down_move = -df["low"].diff()
    plus_dm = pd.Series(np.where((up_move > down_move) & (up_move > 0), up_move, 0.0), index=df.index)
    minus_dm = pd.Series(np.where((down_move > up_move) & (down_move > 0), down_move, 0.0), index=df.index)
    tr = true_range(df).replace(0, np.nan)
    plus_di = 100 * plus_dm.rolling(period, min_periods=period).sum() / tr.rolling(period, min_periods=period).sum()
    minus_di = 100 * minus_dm.rolling(period, min_periods=period).sum() / tr.rolling(period, min_periods=period).sum()
    dx = 100 * (plus_di - minus_di).abs() / (plus_di + minus_di).replace(0, np.nan)
    return dx.rolling(period, min_periods=period).mean()


def rolling_percentile(series: pd.Series, window: int) -> pd.Series:
    def pct_rank(values: np.ndarray) -> float:
        vals = values[~np.isnan(values)]
        if len(vals) < max(10, window // 4):
            return np.nan
        return float((vals <= vals[-1]).mean())

    return series.rolling(window, min_periods=max(10, window // 4)).apply(pct_rank, raw=True)


def load_ohlcv(file: OhlcvFile) -> pd.DataFrame:
    df = pd.read_feather(file.path)
    missing = REQUIRED_COLUMNS - set(df.columns)
    if missing:
        raise ValueError(f"{file.path} missing OHLCV columns: {sorted(missing)}")
    df = df[["date", "open", "high", "low", "close", "volume"]].copy()
    df["date"] = pd.to_datetime(df["date"], utc=True)
    df = df.sort_values("date").drop_duplicates("date").reset_index(drop=True)
    return df


def add_base_features(df: pd.DataFrame) -> pd.DataFrame:
    out = df.copy()
    out["ema20"] = ema(out["close"], 20)
    out["ema50"] = ema(out["close"], 50)
    out["ema200"] = ema(out["close"], 200)
    out["ema50_slope_12"] = out["ema50"] - out["ema50"].shift(12)
    out["ema200_slope_12"] = out["ema200"] - out["ema200"].shift(12)
    out["adx14"] = adx(out, 14)
    out["atr14"] = atr(out, 14)
    out["atr_pct"] = out["atr14"] / out["close"].replace(0, np.nan)
    ret = out["close"].pct_change()
    out["realized_vol_20"] = ret.rolling(20, min_periods=20).std()
    mid = out["close"].rolling(20, min_periods=20).mean()
    std = out["close"].rolling(20, min_periods=20).std()
    out["bb_width_20"] = (4 * std) / mid.replace(0, np.nan)
    out["atr_pct_rank_120"] = rolling_percentile(out["atr_pct"], 120)
    out["bb_width_rank_120"] = rolling_percentile(out["bb_width_20"], 120)
    out["ret_20"] = out["close"].pct_change(20)
    out["ret_60"] = out["close"].pct_change(60)
    out["prior_low_20"] = out["low"].shift(1).rolling(20, min_periods=20).min()
    out["prior_high_20"] = out["high"].shift(1).rolling(20, min_periods=20).max()
    return out


def label_trend(row: pd.Series) -> str:
    if pd.isna(row["ema200"]) or pd.isna(row["adx14"]):
        return "unknown"
    up = row["close"] > row["ema200"] and row["ema50"] > row["ema200"] and row["ema200_slope_12"] > 0
    down = row["close"] < row["ema200"] and row["ema50"] < row["ema200"] and row["ema200_slope_12"] < 0
    if up and row["adx14"] >= 18:
        return "trend_up"
    if down and row["adx14"] >= 18:
        return "trend_down"
    return "range"


def label_vol(row: pd.Series) -> str:
    atr_rank = row["atr_pct_rank_120"]
    bb_rank = row["bb_width_rank_120"]
    if pd.isna(atr_rank) or pd.isna(bb_rank):
        return "unknown"
    if atr_rank <= 0.25 and bb_rank <= 0.30:
        return "compression"
    if atr_rank >= 0.75 and bb_rank >= 0.60:
        return "expansion"
    if atr_rank >= 0.75:
        return "high_vol"
    return "normal_vol"


def label_reclaim_breakdown(df: pd.DataFrame) -> pd.Series:
    reclaim = (df["close"] > df["ema50"]) & (df["close"].shift(1) <= df["ema50"].shift(1))
    breakdown = (df["close"] < df["ema50"]) & (df["close"].shift(1) >= df["ema50"].shift(1))
    range_reclaim = (df["low"] < df["prior_low_20"]) & (df["close"] > df["prior_low_20"])
    range_breakdown = (df["close"] < df["prior_low_20"]) & (df["close"].shift(1) >= df["prior_low_20"].shift(1))
    breakout = (df["close"] > df["prior_high_20"]) & (df["close"].shift(1) <= df["prior_high_20"].shift(1))
    labels = np.select(
        [range_reclaim, range_breakdown, breakout, reclaim, breakdown],
        ["range_low_reclaim", "range_low_breakdown", "range_high_breakout", "ema50_reclaim", "ema50_breakdown"],
        default="none",
    )
    return pd.Series(labels, index=df.index)


def label_liquidity_sweep(df: pd.DataFrame) -> pd.Series:
    downside_reclaim = (df["low"] < df["prior_low_20"]) & (df["close"] > df["prior_low_20"])
    downside_break = (df["low"] < df["prior_low_20"]) & (df["close"] <= df["prior_low_20"])
    upside_reject = (df["high"] > df["prior_high_20"]) & (df["close"] < df["prior_high_20"])
    upside_break = (df["high"] > df["prior_high_20"]) & (df["close"] >= df["prior_high_20"])
    labels = np.select(
        [downside_reclaim, downside_break, upside_reject, upside_break],
        ["downside_sweep_reclaim", "downside_sweep_breakdown", "upside_sweep_reject", "upside_breakout"],
        default="none",
    )
    return pd.Series(labels, index=df.index)


def add_relative_strength(labelled: dict[str, pd.DataFrame]) -> dict[str, pd.DataFrame]:
    closes = {pair: df.set_index("date")["close"] for pair, df in labelled.items()}
    btc = closes.get("BTC/USDT")
    eth = closes.get("ETH/USDT")
    for pair, df in labelled.items():
        indexed = df.set_index("date")
        pair_ret20 = indexed["close"].pct_change(20)
        rs_btc = pd.Series(np.nan, index=indexed.index)
        rs_eth = pd.Series(np.nan, index=indexed.index)
        if btc is not None:
            btc_ret20 = btc.reindex(indexed.index).pct_change(20)
            rs_btc = pair_ret20 - btc_ret20
        if eth is not None:
            eth_ret20 = eth.reindex(indexed.index).pct_change(20)
            rs_eth = pair_ret20 - eth_ret20
        indexed["rs_vs_btc_20"] = rs_btc
        indexed["rs_vs_eth_20"] = rs_eth

        def rs_label(row: pd.Series) -> str:
            val = row["rs_vs_eth_20"] if pair == "BTC/USDT" else row["rs_vs_btc_20"]
            if pd.isna(val):
                return "unknown"
            if val >= 0.03:
                return "strong_outperform"
            if val <= -0.03:
                return "strong_underperform"
            if val >= 0.01:
                return "outperform"
            if val <= -0.01:
                return "underperform"
            return "inline"

        indexed["relative_strength_vs_btc_eth"] = indexed.apply(rs_label, axis=1)
        labelled[pair] = indexed.reset_index()
    return labelled


def label_pair(file: OhlcvFile) -> pd.DataFrame:
    df = add_base_features(load_ohlcv(file))
    df["exchange"] = file.exchange
    df["pair"] = file.pair
    df["timeframe"] = file.timeframe
    df["trend_vs_range"] = df.apply(label_trend, axis=1)
    df["volatility_compression_expansion"] = df.apply(label_vol, axis=1)
    df["reclaim_breakdown"] = label_reclaim_breakdown(df)
    df["liquidity_sweep_fakeout_proxy"] = label_liquidity_sweep(df)
    return df


def discover_files(data_dir: Path, exchange: str, timeframe: str, pairs: set[str] | None) -> list[OhlcvFile]:
    files: list[OhlcvFile] = []
    for path in sorted((data_dir / exchange).glob(f"*-{timeframe}.feather")):
        parsed = parse_ohlcv_file(path, data_dir)
        if parsed is None:
            continue
        if pairs and parsed.pair not in pairs:
            continue
        files.append(parsed)
    return files


def state_columns() -> list[str]:
    return [
        "date", "exchange", "pair", "timeframe", "open", "high", "low", "close", "volume",
        "trend_vs_range", "volatility_compression_expansion", "relative_strength_vs_btc_eth",
        "reclaim_breakdown", "liquidity_sweep_fakeout_proxy", "state_key",
        "atr_pct", "atr_pct_rank_120", "bb_width_20", "bb_width_rank_120", "adx14",
        "ret_20", "ret_60", "rs_vs_btc_20", "rs_vs_eth_20",
    ]


def build_markdown(combined: pd.DataFrame, csv_path: Path, args: argparse.Namespace) -> str:
    latest = combined.sort_values("date").groupby("pair", as_index=False).tail(1)
    lines = [
        "# Market-state report",
        "",
        f"- Data dir: `{args.data_dir}`",
        f"- Exchange: `{args.exchange}`",
        f"- Timeframe: `{args.timeframe}`",
        f"- Candle rows labelled: {len(combined):,}",
        f"- Pairs: {', '.join(sorted(combined['pair'].unique()))}",
        f"- CSV: `{csv_path}`",
        "- Source: local OHLCV feather files only; no network/config/env reads.",
        "",
        "## Latest label per pair",
        "",
        "| Pair | Last candle | Trend/range | Volatility | Relative strength | Reclaim/breakdown | Sweep/fakeout proxy |",
        "|---|---:|---|---|---|---|---|",
    ]
    for _, row in latest.sort_values("pair").iterrows():
        lines.append(
            f"| {row['pair']} | {row['date']} | {row['trend_vs_range']} | "
            f"{row['volatility_compression_expansion']} | {row['relative_strength_vs_btc_eth']} | "
            f"{row['reclaim_breakdown']} | {row['liquidity_sweep_fakeout_proxy']} |"
        )

    lines.extend(["", "## Label counts", ""])
    for col in [
        "trend_vs_range",
        "volatility_compression_expansion",
        "relative_strength_vs_btc_eth",
        "reclaim_breakdown",
        "liquidity_sweep_fakeout_proxy",
    ]:
        lines.extend([f"### {col}", "", "| Label | Rows |", "|---|---:|"])
        counts = combined[col].value_counts(dropna=False).sort_index()
        for label, count in counts.items():
            lines.append(f"| {label} | {count:,} |")
        lines.append("")

    lines.extend([
        "## Notes",
        "",
        "- `state_key` concatenates the five categorical labels and is intended for later backtest/trade grouping, not promotion.",
        "- Relative strength is rolling 20-candle return spread vs BTC for non-BTC pairs; BTC uses ETH as the comparison anchor.",
        "- Liquidity sweep/fakeout is an OHLCV proxy using rolling 20-candle high/low breaches and candle close location; it is not order-book liquidity.",
    ])
    return "\n".join(lines) + "\n"


def parse_pairs(raw: str) -> set[str] | None:
    if not raw:
        return None
    return {p.strip().replace("_", "/") for p in raw.split(",") if p.strip()}


def main(argv: Iterable[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Label local Freqtrade OHLCV market states.")
    parser.add_argument("--data-dir", type=Path, default=DEFAULT_DATA_DIR)
    parser.add_argument("--exchange", default="binance")
    parser.add_argument("--timeframe", default="4h")
    parser.add_argument("--pairs", default="BTC/USDT,ETH/USDT,SOL/USDT")
    parser.add_argument("--out-dir", type=Path, default=DEFAULT_OUT_DIR)
    parser.add_argument("--csv-name", default=None)
    parser.add_argument("--md-name", default=None)
    args = parser.parse_args(list(argv) if argv is not None else None)

    data_dir = args.data_dir
    pairs = parse_pairs(args.pairs)
    files = discover_files(data_dir, args.exchange, args.timeframe, pairs)
    if not files:
        raise SystemExit(f"No local OHLCV feather files found for exchange={args.exchange} timeframe={args.timeframe}")

    labelled = {file.pair: label_pair(file) for file in files}
    labelled = add_relative_strength(labelled)
    combined = pd.concat(labelled.values(), ignore_index=True).sort_values(["pair", "date"])
    combined["state_key"] = (
        combined["trend_vs_range"].astype(str)
        + "|" + combined["volatility_compression_expansion"].astype(str)
        + "|" + combined["relative_strength_vs_btc_eth"].astype(str)
        + "|" + combined["reclaim_breakdown"].astype(str)
        + "|" + combined["liquidity_sweep_fakeout_proxy"].astype(str)
    )

    args.out_dir.mkdir(parents=True, exist_ok=True)
    stem = f"market-state-{args.exchange}-{args.timeframe}"
    csv_path = args.out_dir / (args.csv_name or f"{stem}.csv")
    md_path = args.out_dir / (args.md_name or f"{stem}.md")
    combined[state_columns()].to_csv(csv_path, index=False)
    md_path.write_text(build_markdown(combined, csv_path, args), encoding="utf-8")
    print(f"Wrote {csv_path}")
    print(f"Wrote {md_path}")
    print(f"Rows: {len(combined):,}; pairs: {', '.join(sorted(combined['pair'].unique()))}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
