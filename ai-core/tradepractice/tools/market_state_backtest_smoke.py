#!/usr/bin/env python3
"""Group a Freqtrade exported-trades backtest by deterministic market-state labels.

Local/offline helper for market-state prim allocation Stage 4. It reads an existing
Freqtrade backtest zip and a Stage 2 market-state CSV, joins trades to the candle
label at trade open, and emits grouped CSV/markdown evidence. It does not score or
promote strategies.
"""

from __future__ import annotations

import argparse
import json
import math
import zipfile
from pathlib import Path
from typing import Iterable

import numpy as np
import pandas as pd

STATE_COLUMNS = [
    "trend_vs_range",
    "volatility_compression_expansion",
    "relative_strength_vs_btc_eth",
    "reclaim_breakdown",
    "liquidity_sweep_fakeout_proxy",
    "state_key",
]


def load_strategy_result(zip_path: Path, strategy: str | None) -> tuple[str, dict]:
    with zipfile.ZipFile(zip_path) as zf:
        json_names = [n for n in zf.namelist() if n.endswith(".json") and not n.endswith("_config.json")]
        if not json_names:
            raise ValueError(f"No result JSON found in {zip_path}")
        data = json.loads(zf.read(json_names[0]))
    strategies = data.get("strategy") or {}
    if not strategies:
        raise ValueError(f"No strategy results found in {zip_path}")
    if strategy is None:
        if len(strategies) != 1:
            raise ValueError("Multiple strategies present; pass --strategy")
        strategy = next(iter(strategies))
    if strategy not in strategies:
        raise ValueError(f"Strategy {strategy!r} not present in {zip_path}")
    return strategy, strategies[strategy]


def timeframe_floor(series: pd.Series, timeframe: str) -> pd.Series:
    unit = timeframe[-1]
    value = int(timeframe[:-1])
    if unit == "h":
        return series.dt.floor(f"{value}h")
    if unit == "m":
        return series.dt.floor(f"{value}min")
    if unit == "d":
        return series.dt.floor(f"{value}D")
    raise ValueError(f"Unsupported timeframe: {timeframe}")


def max_drawdown_pct(profits: pd.Series) -> float:
    if profits.empty:
        return 0.0
    equity = (1.0 + profits.fillna(0.0)).cumprod()
    running_peak = equity.cummax()
    dd = (equity / running_peak) - 1.0
    return abs(float(dd.min() * 100.0)) if len(dd) else 0.0


def profit_factor(profits: pd.Series) -> float:
    wins = profits[profits > 0].sum()
    losses = profits[profits < 0].sum()
    if abs(losses) < 1e-12:
        return float("inf") if wins > 0 else 0.0
    return float(wins / abs(losses))


def sharpe_by_trade(profits: pd.Series) -> float:
    if len(profits) < 2:
        return 0.0
    sd = profits.std(ddof=0)
    if sd <= 1e-12 or pd.isna(sd):
        return 0.0
    return float(profits.mean() / sd * math.sqrt(len(profits)))


def summarize_group(df: pd.DataFrame, dimension: str, label: str, total_days: float, strategy: str, candidate_prim: str, timerange: str) -> dict:
    profits = df["profit_ratio"].astype(float)
    months = max(total_days / 30.4375, 1e-9)
    wins = (profits > 0).sum()
    gross_profit = profits[profits > 0].sum()
    gross_loss = profits[profits < 0].sum()
    mfe = df["mfe_pct"].replace([np.inf, -np.inf], np.nan).dropna()
    mae = df["mae_pct"].replace([np.inf, -np.inf], np.nan).dropna()
    capture = df["mfe_capture_pct"].replace([np.inf, -np.inf], np.nan).dropna()
    return {
        "strategy": strategy,
        "candidate_prim": candidate_prim,
        "timerange": timerange,
        "state_dimension": dimension,
        "state_label": label,
        "pairs": ",".join(sorted(df["pair"].unique())),
        "trades": int(len(df)),
        "profit_total_pct": float(profits.sum() * 100.0),
        "profit_total_abs": float(df["profit_abs"].sum()),
        "monthly_geo_return_pct": float((((1.0 + profits).prod()) ** (30.4375 / total_days) - 1.0) * 100.0) if total_days > 0 else 0.0,
        "max_dd_pct": max_drawdown_pct(profits),
        "sharpe_trade_approx": sharpe_by_trade(profits),
        "profit_factor": profit_factor(profits),
        "trades_per_month": float(len(df) / months),
        "win_rate_pct": float(wins / len(df) * 100.0) if len(df) else 0.0,
        "gross_profit_pct": float(gross_profit * 100.0),
        "gross_loss_pct": float(gross_loss * 100.0),
        "mfe_pct": float(mfe.mean()) if len(mfe) else np.nan,
        "mae_pct": float(mae.mean()) if len(mae) else np.nan,
        "mfe_capture_pct": float(capture.mean()) if len(capture) else np.nan,
        "premature_exit_pct": "not_available",
        "missed_continuation_pct": "not_available",
        "promotion_gate": "not_a_promotion_gate",
    }


def build_markdown(grouped: pd.DataFrame, result: dict, csv_path: Path, zip_path: Path, state_csv: Path) -> str:
    top_dims = [c for c in STATE_COLUMNS if c != "state_key"]
    lines = [
        "# Prim × market-state smoke results — Stage 4",
        "",
        "This is validation-path evidence only. It is not a promotion gate and does not replace `primitive_scores.csv` / `final_score`.",
        "",
        "## Run",
        "",
        f"- Strategy: `{result['strategy_name']}`",
        "- Candidate prim/proxy: `structural-pivot-breakout` / breakout continuation",
        f"- Timeframe: `{result['timeframe']}`",
        f"- Timerange: `{result['timerange']}`",
        "- Config: `freqtrade/user_data/config-binance-usdt.json`",
        f"- Backtest zip: `{zip_path}`",
        f"- State CSV: `{state_csv}`",
        f"- Grouped CSV: `{csv_path}`",
        "- Data/source: local Binance OHLCV + local Freqtrade exported trades only.",
        "",
        "## Overall Freqtrade metrics",
        "",
        "| Metric | Value |",
        "|---|---:|",
        f"| Trades | {result.get('total_trades', 0)} |",
        f"| Profit total % | {float(result.get('profit_total', 0)) * 100:.4f} |",
        f"| Profit total abs | {float(result.get('profit_total_abs', 0)):.6f} |",
        f"| CAGR % | {float(result.get('cagr', 0)) * 100:.4f} |",
        f"| Sharpe | {float(result.get('sharpe', 0)):.4f} |",
        f"| Profit factor | {float(result.get('profit_factor', 0)):.4f} |",
        f"| Max drawdown abs | {float(result.get('max_drawdown_abs', 0)):.6f} |",
        f"| Max underwater % | {float(result.get('max_drawdown_account', result.get('max_relative_drawdown', 0)) or 0):.6f} |",
        f"| Trades/month | {float(result.get('total_trades', 0)) / max(float(result.get('backtest_days', 1)), 1) * 30.4375:.4f} |",
        "",
        "## Grouped summaries",
        "",
    ]
    for dim in top_dims:
        sub = grouped[grouped["state_dimension"] == dim].copy().sort_values(["trades", "profit_total_pct"], ascending=[False, False])
        lines.extend([f"### {dim}", "", "| Label | Trades | Profit % | Max DD % | Sharpe approx | Profit factor | Trades/month | Win % |", "|---|---:|---:|---:|---:|---:|---:|---:|"])
        for _, row in sub.iterrows():
            pf = row["profit_factor"]
            pf_s = "inf" if np.isinf(pf) else f"{pf:.4f}"
            lines.append(
                f"| {row['state_label']} | {int(row['trades'])} | {row['profit_total_pct']:.4f} | "
                f"{row['max_dd_pct']:.4f} | {row['sharpe_trade_approx']:.4f} | {pf_s} | "
                f"{row['trades_per_month']:.4f} | {row['win_rate_pct']:.2f} |"
            )
        lines.append("")
    lines.extend([
        "## Limitations",
        "",
        "- Grouped Sharpe is a trade-level approximation because Freqtrade reports portfolio-level Sharpe for the whole run, not per market-state bucket.",
        "- Grouped max drawdown is computed on each bucket's trade sequence only; it is not the same as portfolio equity drawdown.",
        "- MFE/MAE are approximated from exported trade `max_rate`/`min_rate` relative to `open_rate`; path-level premature-exit and missed-continuation diagnostics are marked `not_available`.",
        "- State labels are assigned at trade open candle. This smoke does not yet analyze state changes during trade lifetime.",
    ])
    return "\n".join(lines) + "\n"


def main(argv: Iterable[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Group Freqtrade backtest trades by market-state labels.")
    parser.add_argument("--backtest-zip", type=Path, required=True)
    parser.add_argument("--state-csv", type=Path, required=True)
    parser.add_argument("--strategy", default=None)
    parser.add_argument("--candidate-prim", default="structural-pivot-breakout")
    parser.add_argument("--timeframe", default="4h")
    parser.add_argument("--timerange", default="20231222-20240619")
    parser.add_argument("--out-dir", type=Path, default=Path("ai-core/plays/outputs/market-state-smoke"))
    args = parser.parse_args(list(argv) if argv is not None else None)

    strategy, result = load_strategy_result(args.backtest_zip, args.strategy)
    trades = pd.DataFrame(result.get("trades") or [])
    if trades.empty:
        raise SystemExit("Backtest result has no trades to group")
    trades["open_date"] = pd.to_datetime(trades["open_date"], utc=True)
    trades["state_date"] = timeframe_floor(trades["open_date"], args.timeframe)
    trades["mfe_pct"] = np.where(trades["is_short"], (trades["open_rate"] / trades["min_rate"] - 1.0) * 100.0, (trades["max_rate"] / trades["open_rate"] - 1.0) * 100.0)
    trades["mae_pct"] = np.where(trades["is_short"], (trades["open_rate"] / trades["max_rate"] - 1.0) * 100.0, (trades["min_rate"] / trades["open_rate"] - 1.0) * 100.0)
    trades["mfe_capture_pct"] = np.where(trades["mfe_pct"] > 0, (trades["profit_ratio"] * 100.0) / trades["mfe_pct"] * 100.0, np.nan)

    states = pd.read_csv(args.state_csv, parse_dates=["date"])
    states["date"] = pd.to_datetime(states["date"], utc=True)
    keep = ["date", "pair", *STATE_COLUMNS]
    merged = trades.merge(states[keep], left_on=["pair", "state_date"], right_on=["pair", "date"], how="left", validate="many_to_one")
    missing = merged[STATE_COLUMNS].isna().any(axis=1).sum()
    if missing:
        raise SystemExit(f"Missing state labels for {missing} trades; check timeframe/state CSV alignment")

    total_days = float(result.get("backtest_days") or ((merged["close_timestamp"].max() - merged["open_timestamp"].min()) / 86400_000))
    rows = []
    for dim in STATE_COLUMNS:
        for label, group in merged.groupby(dim, dropna=False):
            rows.append(summarize_group(group, dim, str(label), total_days, strategy, args.candidate_prim, args.timerange))

    grouped = pd.DataFrame(rows).sort_values(["state_dimension", "trades", "profit_total_pct"], ascending=[True, False, False])
    args.out_dir.mkdir(parents=True, exist_ok=True)
    csv_path = args.out_dir / f"{strategy}-{args.timerange}-by-market-state.csv"
    md_path = args.out_dir / f"{strategy}-{args.timerange}-by-market-state.md"
    grouped.to_csv(csv_path, index=False)
    md_path.write_text(build_markdown(grouped, result, csv_path, args.backtest_zip, args.state_csv), encoding="utf-8")
    print(f"Wrote {csv_path}")
    print(f"Wrote {md_path}")
    print(f"Grouped {len(merged)} trades across {len(grouped)} state buckets")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
