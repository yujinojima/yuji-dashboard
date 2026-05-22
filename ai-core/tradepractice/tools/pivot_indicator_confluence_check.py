#!/usr/bin/env python3
"""Local PivotBreakout indicator + orderflow-proxy confluence check.

Research-only. Uses existing local OHLCV/proxy artifacts; does not fetch data,
start Freqtrade, place trades, or use exchange keys.
"""
from __future__ import annotations

import argparse
import csv
import math
from datetime import datetime, timezone
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import pandas as pd

REPO_ROOT = Path(__file__).resolve().parents[3]
DEFAULT_DATA_DIR = REPO_ROOT / "freqtrade/user_data/data/binance"
DEFAULT_PROXY = REPO_ROOT / "ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv"
DEFAULT_OUT_DIR = REPO_ROOT / "ai-core/plays/outputs/strategy-check"
PAIRS = ["BTC/USDT", "ETH/USDT", "SOL/USDT"]


def safe_float(value: Any) -> float | None:
    try:
        if value is None or pd.isna(value):
            return None
        return float(value)
    except Exception:
        return None


def ema(s: pd.Series, span: int) -> pd.Series:
    return s.ewm(span=span, adjust=False).mean()


def rsi(close: pd.Series, period: int = 14) -> pd.Series:
    delta = close.diff()
    gain = delta.clip(lower=0).ewm(alpha=1 / period, adjust=False).mean()
    loss = (-delta.clip(upper=0)).ewm(alpha=1 / period, adjust=False).mean()
    rs = gain / loss.replace(0, math.nan)
    return 100 - (100 / (1 + rs))


def atr(df: pd.DataFrame, period: int = 14) -> pd.Series:
    prev_close = df["close"].shift(1)
    tr = pd.concat([
        df["high"] - df["low"],
        (df["high"] - prev_close).abs(),
        (df["low"] - prev_close).abs(),
    ], axis=1).max(axis=1)
    return tr.ewm(alpha=1 / period, adjust=False).mean()


def stochastic(df: pd.DataFrame, k_period: int = 14, d_period: int = 3) -> tuple[pd.Series, pd.Series]:
    low = df["low"].rolling(k_period).min()
    high = df["high"].rolling(k_period).max()
    k = 100 * (df["close"] - low) / (high - low).replace(0, math.nan)
    d = k.rolling(d_period).mean()
    return k, d


def adx(df: pd.DataFrame, period: int = 14) -> pd.Series:
    up = df["high"].diff()
    down = -df["low"].diff()
    plus_dm = up.where((up > down) & (up > 0), 0.0)
    minus_dm = down.where((down > up) & (down > 0), 0.0)
    tr_atr = atr(df, period)
    plus_di = 100 * plus_dm.ewm(alpha=1 / period, adjust=False).mean() / tr_atr.replace(0, math.nan)
    minus_di = 100 * minus_dm.ewm(alpha=1 / period, adjust=False).mean() / tr_atr.replace(0, math.nan)
    dx = 100 * (plus_di - minus_di).abs() / (plus_di + minus_di).replace(0, math.nan)
    return dx.ewm(alpha=1 / period, adjust=False).mean()


def ichimoku(df: pd.DataFrame) -> pd.DataFrame:
    high9 = df["high"].rolling(9).max()
    low9 = df["low"].rolling(9).min()
    high26 = df["high"].rolling(26).max()
    low26 = df["low"].rolling(26).min()
    high52 = df["high"].rolling(52).max()
    low52 = df["low"].rolling(52).min()
    out = pd.DataFrame(index=df.index)
    out["tenkan"] = (high9 + low9) / 2
    out["kijun"] = (high26 + low26) / 2
    out["span_a"] = ((out["tenkan"] + out["kijun"]) / 2).shift(26)
    out["span_b"] = ((high52 + low52) / 2).shift(26)
    return out


def fib_context(df: pd.DataFrame, lookback: int = 120) -> dict[str, float | str | None]:
    recent = df.tail(lookback)
    swing_high = safe_float(recent["high"].max())
    swing_low = safe_float(recent["low"].min())
    close = safe_float(df["close"].iloc[-1])
    if swing_high is None or swing_low is None or close is None or swing_high <= swing_low:
        return {"fib_zone": None, "fib_position_pct": None}
    pos = (close - swing_low) / (swing_high - swing_low)
    levels = {"0.236": 0.236, "0.382": 0.382, "0.5": 0.5, "0.618": 0.618, "0.786": 0.786}
    nearest = min(levels.items(), key=lambda kv: abs(pos - kv[1]))[0]
    if pos > 0.786:
        zone = "upper_breakout_zone"
    elif pos >= 0.618:
        zone = "golden_upper_zone"
    elif pos >= 0.382:
        zone = "middle_retracement_zone"
    else:
        zone = "deep_retracement_zone"
    return {"fib_zone": zone, "fib_position_pct": pos, "nearest_fib": nearest, "swing_high": swing_high, "swing_low": swing_low}


def add_indicators(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()
    close = df["close"]
    df["sma20"] = close.rolling(20).mean()
    df["sma50"] = close.rolling(50).mean()
    df["sma200"] = close.rolling(200).mean()
    df["ema50"] = ema(close, 50)
    df["ema200"] = ema(close, 200)
    df["rsi14"] = rsi(close, 14)
    macd_line = ema(close, 12) - ema(close, 26)
    signal = ema(macd_line, 9)
    df["macd"] = macd_line
    df["macd_signal"] = signal
    df["macd_hist"] = macd_line - signal
    mid = df["sma20"]
    std = close.rolling(20).std()
    df["bb_upper"] = mid + 2 * std
    df["bb_lower"] = mid - 2 * std
    df["bb_position"] = (close - df["bb_lower"]) / (df["bb_upper"] - df["bb_lower"]).replace(0, math.nan)
    df["volume_sma20"] = df["volume"].rolling(20).mean()
    df["volume_ratio"] = df["volume"] / df["volume_sma20"].replace(0, math.nan)
    k, d = stochastic(df)
    df["stoch_k"] = k
    df["stoch_d"] = d
    df["atr14"] = atr(df)
    df["atr_pct"] = df["atr14"] / close
    ichi = ichimoku(df)
    for col in ichi.columns:
        df[f"ichimoku_{col}"] = ichi[col]
    df["adx14"] = adx(df)
    return df


def indicator_votes(row: pd.Series, fib: dict[str, Any], proxy: dict[str, Any]) -> tuple[int, int, list[str], list[str]]:
    bull = 0
    caution = 0
    reasons: list[str] = []
    cautions: list[str] = []
    close = row["close"]

    if close > row["sma50"] > row["sma200"] and close > row["ema50"] > row["ema200"]:
        bull += 1; reasons.append("MA trend stack bullish")
    elif close < row["sma50"] or row["sma50"] < row["sma200"]:
        caution += 1; cautions.append("MA trend stack weak")

    r = row["rsi14"]
    if 45 <= r <= 70:
        bull += 1; reasons.append("RSI constructive 45-70")
    elif r > 78 or r < 38:
        caution += 1; cautions.append("RSI stretched/weak")

    if row["macd_hist"] > 0 and row["macd"] > row["macd_signal"]:
        bull += 1; reasons.append("MACD positive")
    else:
        caution += 1; cautions.append("MACD not confirming")

    bbp = row["bb_position"]
    if 0.55 <= bbp <= 1.15:
        bull += 1; reasons.append("Bollinger upper-half/breakout zone")
    elif bbp < 0.25:
        caution += 1; cautions.append("Bollinger lower-band weakness")

    if row["volume_ratio"] > 1.05:
        bull += 1; reasons.append("Volume above 20-period average")
    elif row["volume_ratio"] < 0.75:
        caution += 1; cautions.append("Volume light")

    if row["stoch_k"] > row["stoch_d"] and row["stoch_k"] < 85:
        bull += 1; reasons.append("Stochastic rising without extreme")
    elif row["stoch_k"] > 90:
        caution += 1; cautions.append("Stochastic overbought")

    if 0.015 <= row["atr_pct"] <= 0.08:
        bull += 1; reasons.append("ATR volatility usable")
    elif row["atr_pct"] > 0.10:
        caution += 1; cautions.append("ATR volatility high")

    if fib.get("fib_zone") in {"golden_upper_zone", "upper_breakout_zone"}:
        bull += 1; reasons.append(f"Fibonacci {fib.get('fib_zone')}")
    elif fib.get("fib_zone") == "deep_retracement_zone":
        caution += 1; cautions.append("Fibonacci deep retracement")

    cloud_top = max(row["ichimoku_span_a"], row["ichimoku_span_b"])
    if close > cloud_top and row["ichimoku_tenkan"] > row["ichimoku_kijun"]:
        bull += 1; reasons.append("Ichimoku above cloud + tenkan/kijun bullish")
    elif close < cloud_top:
        caution += 1; cautions.append("Ichimoku cloud not cleared")

    if row["adx14"] >= 20:
        bull += 1; reasons.append("ADX trend strength >=20")
    else:
        caution += 1; cautions.append("ADX trend weak")

    if proxy.get("confirmation_count", 0) > proxy.get("filter_count", 0):
        bull += 1; reasons.append("Local orderflow proxy net confirmation")
    elif proxy.get("filter_count", 0) > 0:
        caution += 1; cautions.append("Local orderflow proxy danger/filter")

    return bull, caution, reasons, cautions


def load_proxy(proxy_path: Path) -> dict[tuple[str, str], dict[str, Any]]:
    if not proxy_path.exists():
        return {}
    usecols = ["pair", "timeframe", "candle_open_ts", "feature_role", "feature_label", "feature_name", "reason_codes"]
    df = pd.read_csv(proxy_path, usecols=lambda c: c in usecols)
    out: dict[tuple[str, str], dict[str, Any]] = {}
    for (pair, timeframe, ts), group in df.groupby(["pair", "timeframe", "candle_open_ts"], dropna=False):
        labels = group["feature_label"].fillna("").astype(str).str.lower()
        roles = group["feature_role"].fillna("").astype(str).str.lower()
        confirmations = int(((roles == "confirmation") & labels.isin(["confirming", "bullish"])).sum())
        filters = int(((roles == "filter") | labels.isin(["filtering", "danger", "bearish"])).sum())
        out[(str(pair), str(ts))] = {
            "timeframe": timeframe,
            "confirmation_count": confirmations,
            "filter_count": filters,
            "feature_count": int(len(group)),
        }
    return out


def pair_to_file(pair: str) -> str:
    return pair.replace("/", "_").replace("USDT", "USDT") + "-4h.feather"


def classify(score: int, caution: int) -> str:
    if score >= 9 and caution <= 2:
        return "A_confluence"
    if score >= 7 and caution <= 4:
        return "B_watch"
    if score >= 5:
        return "C_mixed"
    return "D_weak"


def candle_age_days(candle_ts: str) -> float | None:
    try:
        parsed = datetime.fromisoformat(candle_ts.replace("Z", "+00:00"))
    except ValueError:
        return None
    return (datetime.now(timezone.utc) - parsed).total_seconds() / 86400


def analyze_pair(pair: str, data_dir: Path, proxy_map: dict[tuple[str, str], dict[str, Any]], stale_days: float) -> dict[str, Any]:
    path = data_dir / pair_to_file(pair)
    if not path.exists():
        raise FileNotFoundError(path)
    df = pd.read_feather(path).sort_values("date")
    df = add_indicators(df)
    row = df.iloc[-1]
    ts = pd.Timestamp(row["date"]).strftime("%Y-%m-%dT%H:%M:%SZ")
    # Proxy candle_open_ts uses ISO Z strings.
    proxy = proxy_map.get((pair, ts), {"confirmation_count": 0, "filter_count": 0, "feature_count": 0})
    fib = fib_context(df)
    score, caution, reasons, cautions = indicator_votes(row, fib, proxy)
    age_days = candle_age_days(ts)
    stale = age_days is None or age_days > stale_days
    if stale:
        cautions.append(f"Local OHLCV stale: {age_days:.1f}d old" if age_days is not None else "Local OHLCV timestamp invalid")
    return {
        "pair": pair,
        "timeframe": "4h",
        "latest_candle_utc": ts,
        "close": safe_float(row["close"]),
        "candle_age_days": age_days,
        "stale_data": stale,
        "stale_threshold_days": stale_days,
        "confluence_score": score,
        "caution_score": caution,
        "classification": classify(score, caution),
        "reasons": "; ".join(reasons),
        "cautions": "; ".join(cautions),
        "sma50": safe_float(row["sma50"]),
        "sma200": safe_float(row["sma200"]),
        "ema50": safe_float(row["ema50"]),
        "ema200": safe_float(row["ema200"]),
        "rsi14": safe_float(row["rsi14"]),
        "macd_hist": safe_float(row["macd_hist"]),
        "bb_position": safe_float(row["bb_position"]),
        "volume_ratio": safe_float(row["volume_ratio"]),
        "stoch_k": safe_float(row["stoch_k"]),
        "stoch_d": safe_float(row["stoch_d"]),
        "atr_pct": safe_float(row["atr_pct"]),
        "fib_zone": fib.get("fib_zone"),
        "fib_position_pct": fib.get("fib_position_pct"),
        "ichimoku_above_cloud": bool(row["close"] > max(row["ichimoku_span_a"], row["ichimoku_span_b"])),
        "adx14": safe_float(row["adx14"]),
        "proxy_confirmation_count": proxy.get("confirmation_count", 0),
        "proxy_filter_count": proxy.get("filter_count", 0),
        "proxy_feature_count": proxy.get("feature_count", 0),
        "proxy_boundary": "local_ohlcv_proxy_not_true_orderflow",
    }


def write_csv(path: Path, rows: list[dict[str, Any]]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fields = list(rows[0].keys()) if rows else []
    with path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


def write_md(path: Path, rows: list[dict[str, Any]]) -> None:
    lines = [
        "# PivotBreakout indicator + local orderflow-proxy team strategy check",
        "",
        "- Scope: local research-only strategy check; no paper/live launch.",
        "- Data: existing local Binance 4h OHLCV plus local OHLCV-derived proxy features.",
        "- Boundary: local proxy is **not true orderflow**; it does not observe CVD, taker side, OI, funding, liquidations, or book depth.",
        "- Indicators checked: moving averages, RSI, MACD, Bollinger Bands, volume, stochastic oscillator, ATR, Fibonacci retracement, Ichimoku Cloud, ADX, and local orderflow proxy.",
        "",
        "## Summary",
        "",
        "| Pair | Candle UTC | Age d | Stale? | Class | Score | Caution | RSI | MACD hist | Vol ratio | ATR % | ADX | Fib zone | Proxy + / - |",
        "|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|",
    ]
    for r in rows:
        lines.append(
            f"| {r['pair']} | {r['latest_candle_utc']} | {r['candle_age_days']:.1f} | {r['stale_data']} | {r['classification']} | {r['confluence_score']} | {r['caution_score']} | "
            f"{r['rsi14']:.2f} | {r['macd_hist']:.4f} | {r['volume_ratio']:.2f} | {100*r['atr_pct']:.2f}% | {r['adx14']:.2f} | {r['fib_zone']} | {r['proxy_confirmation_count']} / {r['proxy_filter_count']} |"
        )
    lines.extend(["", "## Freshness warning", ""])
    stale_rows = [r for r in rows if r.get("stale_data")]
    if stale_rows:
        lines.append("- ⚠️ One or more local OHLCV candles are stale. Treat this as historical/context research, not current-market evidence.")
    else:
        lines.append("- ✅ Local OHLCV candles are within the configured freshness threshold.")
    lines.extend(["", "## Pair notes", ""])
    for r in rows:
        lines.extend([
            f"### {r['pair']}",
            "",
            f"- Classification: `{r['classification']}`",
            f"- Bullish/confluence reasons: {r['reasons'] or 'none'}",
            f"- Cautions: {r['cautions'] or 'none'}",
            f"- Candle age: `{r['candle_age_days']:.1f} days` (stale threshold `{r['stale_threshold_days']}` days; stale=`{r['stale_data']}`)",
            f"- Proxy boundary: `{r['proxy_boundary']}`",
            "",
        ])
    lines.extend([
        "## Bot Lab review",
        "",
        "- Kairo: this is a scouting/confluence layer, not proof or execution approval.",
        "- Rook: use it to form hypotheses, then validate with Freqtrade/walk-forward evidence.",
        "- Vega: no live/paper launch, no keys, no active config changes, no network backfills.",
        "- Iris: if used for paper observation, append findings through the paper observation workflow.",
        "",
    ])
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--data-dir", type=Path, default=DEFAULT_DATA_DIR)
    parser.add_argument("--proxy", type=Path, default=DEFAULT_PROXY)
    parser.add_argument("--out-dir", type=Path, default=DEFAULT_OUT_DIR)
    parser.add_argument("--pairs", nargs="+", default=PAIRS)
    parser.add_argument("--stale-days", type=float, default=2.0, help="Warn when latest local candle is older than this many days.")
    args = parser.parse_args()

    proxy = load_proxy(args.proxy)
    rows = [analyze_pair(pair, args.data_dir, proxy, args.stale_days) for pair in args.pairs]
    csv_path = args.out_dir / "pivot-indicator-orderflow-confluence.csv"
    md_path = args.out_dir / "pivot-indicator-orderflow-confluence.md"
    write_csv(csv_path, rows)
    write_md(md_path, rows)
    print(f"wrote csv: {csv_path}")
    print(f"wrote markdown: {md_path}")
    for r in rows:
        print(f"{r['pair']}: {r['classification']} score={r['confluence_score']} caution={r['caution_score']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
