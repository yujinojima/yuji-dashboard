#!/usr/bin/env python3
"""
param_tuner.py — Nightly parameter tuner for the live strategies.

Reads:
  - state/learning/trades.jsonl       — per-trade outcomes
  - state/learning/trust_scores.json  — current Beta posteriors

Writes:
  - state/learning/params.<strategy>.json — proposed param overrides
  - state/learning/tuner_decisions.jsonl  — append-only audit log

Strategy: per (strategy × regime × enter_tag) bucket, compute mean PnL and
win-rate within a 30-day rolling window. Compare against the bucket's prior
performance and propose param shifts in the direction that historically
correlates with profit.

Sample-size gating: a bucket needs **>= MIN_SAMPLE** trades before any param
move is proposed; below that, the tuner only writes status='collecting'. This
prevents thrashing on noise during the first weeks of live data.

Today the actionable params are limited (the strategies hardcode most), but
the scaffold is in place so that as more knobs become tunable (via env vars
or a params.json read in bot_loop_start), this file is the single place that
adjusts them. Pure stdlib, cron-safe.

Usage:
    python3 param_tuner.py
    python3 param_tuner.py --apply       # actually propose; default is dry-run
"""

from __future__ import annotations

import argparse
import json
import logging
import os
import sys
import tempfile
from collections import defaultdict
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from pathlib import Path

logger = logging.getLogger(__name__)
logging.basicConfig(level=os.environ.get("LOG_LEVEL", "INFO"))


REPO_ROOT = Path(__file__).resolve().parents[3]
LEARNING_DIR = REPO_ROOT / "ai-core" / "millionaire" / "state" / "learning"
TRADES_LEDGER = LEARNING_DIR / "trades.jsonl"
DECISIONS_LEDGER = LEARNING_DIR / "tuner_decisions.jsonl"

WINDOW_DAYS = 30
MIN_SAMPLE = 30          # need this many trades in a bucket before tuning
TARGET_WIN_RATE = 0.55   # break-even for typical R:R ~1
PARAM_STEP = 0.10        # ±10% per nightly move when tuning is active


@dataclass
class Bucket:
    strategy: str
    regime: str
    enter_tag: str

    @property
    def key(self) -> tuple[str, str, str]:
        return self.strategy, self.regime, self.enter_tag


@dataclass
class BucketStats:
    bucket: Bucket
    n: int = 0
    wins: int = 0
    pnl_sum: float = 0.0
    pnl_neg_sum: float = 0.0
    pnl_pos_sum: float = 0.0
    holding_hours: list[float] = field(default_factory=list)

    @property
    def win_rate(self) -> float:
        return (self.wins / self.n) if self.n else 0.0

    @property
    def avg_pnl(self) -> float:
        return (self.pnl_sum / self.n) if self.n else 0.0

    @property
    def avg_win(self) -> float:
        wins = self.wins or 1
        return self.pnl_pos_sum / wins

    @property
    def avg_loss(self) -> float:
        losses = (self.n - self.wins) or 1
        return self.pnl_neg_sum / losses

    @property
    def expectancy(self) -> float:
        return self.avg_pnl


def _parse_ts(ts: str | None) -> datetime | None:
    if not ts:
        return None
    try:
        dt = datetime.fromisoformat(ts.replace("Z", "+00:00"))
    except (ValueError, AttributeError):
        return None
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    return dt


def _load_trades() -> list[dict]:
    if not TRADES_LEDGER.exists():
        return []
    out = []
    with TRADES_LEDGER.open("r", encoding="utf-8") as fh:
        for line in fh:
            line = line.strip()
            if not line:
                continue
            try:
                out.append(json.loads(line))
            except json.JSONDecodeError:
                continue
    return out


def _bucket_trades(trades: list[dict], cutoff: datetime) -> dict[tuple[str, str, str], BucketStats]:
    out: dict[tuple[str, str, str], BucketStats] = {}
    for t in trades:
        close_ts = _parse_ts(t.get("close_date") or t.get("ts"))
        if close_ts is None or close_ts < cutoff:
            continue
        b = Bucket(
            strategy=str(t.get("strategy") or "unknown"),
            regime=str(t.get("regime_label") or "unknown"),
            enter_tag=str(t.get("enter_tag") or "untagged"),
        )
        s = out.setdefault(b.key, BucketStats(bucket=b))
        s.n += 1
        pnl = float(t.get("profit_abs") or 0)
        s.pnl_sum += pnl
        if t.get("win"):
            s.wins += 1
            s.pnl_pos_sum += pnl
        else:
            s.pnl_neg_sum += pnl
        hb = t.get("holding_bars")
        if hb is not None:
            s.holding_hours.append(float(hb))
    return out


def _propose(stats: BucketStats) -> dict:
    """Return a proposal dict for this bucket: status + recommended deltas."""
    if stats.n < MIN_SAMPLE:
        return {
            "status": "collecting",
            "n": stats.n,
            "needs": MIN_SAMPLE - stats.n,
            "win_rate": round(stats.win_rate, 4),
            "expectancy": round(stats.expectancy, 4),
            "deltas": {},
        }

    deltas: dict[str, float] = {}
    # If win rate is below target AND avg_loss > avg_win, tighten stoploss
    if stats.win_rate < TARGET_WIN_RATE and abs(stats.avg_loss) > abs(stats.avg_win):
        deltas["stoploss"] = -PARAM_STEP   # 10% tighter stop
    # If average hold > 18h on losers, shorten the loser_time_stop
    if stats.holding_hours:
        avg_hold = sum(stats.holding_hours) / len(stats.holding_hours)
        if avg_hold > 18 and stats.win_rate < TARGET_WIN_RATE:
            deltas["loser_time_stop_bars"] = -2  # cut 2 bars (2h on 1h tf)
    # If win rate is high AND avg_win < |avg_loss|, loosen ROI table to let winners run
    if stats.win_rate >= TARGET_WIN_RATE and abs(stats.avg_win) < abs(stats.avg_loss):
        deltas["minimal_roi_scale"] = +PARAM_STEP  # 10% looser ROI

    return {
        "status": "active" if deltas else "no_change",
        "n": stats.n,
        "win_rate": round(stats.win_rate, 4),
        "avg_win": round(stats.avg_win, 4),
        "avg_loss": round(stats.avg_loss, 4),
        "expectancy": round(stats.expectancy, 4),
        "avg_holding_hours": round(sum(stats.holding_hours) / len(stats.holding_hours), 2)
            if stats.holding_hours else None,
        "deltas": deltas,
    }


def _atomic_write(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        "w", encoding="utf-8", dir=str(path.parent), delete=False, suffix=".tmp"
    ) as tmp:
        json.dump(payload, tmp, indent=2, default=str)
        tmp_path = Path(tmp.name)
    os.replace(tmp_path, path)


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Nightly parameter tuner")
    p.add_argument("--apply", action="store_true",
                   help="Write params.<strategy>.json (default: only audit log)")
    args = p.parse_args(argv)

    trades = _load_trades()
    cutoff = datetime.now(tz=timezone.utc) - timedelta(days=WINDOW_DAYS)
    stats = _bucket_trades(trades, cutoff)

    proposals: dict[str, dict] = {}
    for key, s in stats.items():
        proposals[f"{s.bucket.strategy}|{s.bucket.regime}|{s.bucket.enter_tag}"] = _propose(s)

    summary = {
        "ts": datetime.now(tz=timezone.utc).isoformat(),
        "window_days": WINDOW_DAYS,
        "min_sample": MIN_SAMPLE,
        "trades_in_window": sum(s.n for s in stats.values()),
        "buckets": len(stats),
        "buckets_collecting": sum(1 for p in proposals.values() if p["status"] == "collecting"),
        "buckets_active": sum(1 for p in proposals.values() if p["status"] == "active"),
        "proposals": proposals,
    }

    DECISIONS_LEDGER.parent.mkdir(parents=True, exist_ok=True)
    with DECISIONS_LEDGER.open("a", encoding="utf-8") as fh:
        fh.write(json.dumps(summary) + "\n")

    if args.apply:
        # Group active proposals by strategy and write params.<strategy>.json
        by_strat: dict[str, dict] = defaultdict(dict)
        for key, p in proposals.items():
            if p["status"] != "active":
                continue
            strat, regime, tag = key.split("|", 2)
            by_strat[strat].setdefault(regime, {})[tag] = p["deltas"]
        for strat, payload in by_strat.items():
            path = LEARNING_DIR / f"params.{strat}.json"
            _atomic_write(path, {"ts": summary["ts"], "params_by_regime_tag": payload})
            logger.info("param_tuner wrote %s", path)

    logger.info(
        "param_tuner: %d trades in %dd, %d buckets (%d collecting, %d active)",
        summary["trades_in_window"], WINDOW_DAYS, summary["buckets"],
        summary["buckets_collecting"], summary["buckets_active"],
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
