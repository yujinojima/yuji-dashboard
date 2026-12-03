#!/usr/bin/env python3
"""
trust_scorer.py — Beta-Binomial trust posteriors per (book × regime × prim_tag).

Reads state/learning/trades.jsonl, applies a 30-day rolling window, computes a
Beta(α=2 + wins, β=2 + losses) posterior mean as the trust score, and writes
state/learning/trust_scores.json.

The allocator multiplies its matrix-derived book weight by the trust score so
underperforming combinations get continuously down-weighted while keeping a
small exploration floor (handled by the allocator, not here).

Designed to be cron-safe: zero deps beyond stdlib, idempotent, atomic write.

Usage:
    python3 trust_scorer.py
"""

from __future__ import annotations

import json
import logging
import os
import sys
import tempfile
from collections import defaultdict
from dataclasses import dataclass, field
from datetime import datetime, timedelta, timezone
from pathlib import Path
from typing import Iterable

logger = logging.getLogger(__name__)
logging.basicConfig(level=os.environ.get("LOG_LEVEL", "INFO"))


REPO_ROOT = Path(__file__).resolve().parents[3]
LEARNING_DIR = REPO_ROOT / "ai-core" / "millionaire" / "state" / "learning"
TRADES_LEDGER = LEARNING_DIR / "trades.jsonl"
TRUST_SCORES = LEARNING_DIR / "trust_scores.json"

# Beta(2, 2) prior — neutral 0.5 mean, ~equivalent to "I've seen 2 wins and 2 losses"
PRIOR_ALPHA = 2.0
PRIOR_BETA = 2.0
WINDOW_DAYS = 30


@dataclass(frozen=True)
class Bucket:
    """A unique (book, regime, enter_tag) trust bucket."""
    book: str
    regime: str
    enter_tag: str


@dataclass
class Counts:
    wins: int = 0
    losses: int = 0
    trades: list[dict] = field(default_factory=list)

    @property
    def n(self) -> int:
        return self.wins + self.losses

    def posterior_mean(self) -> float:
        alpha = PRIOR_ALPHA + self.wins
        beta = PRIOR_BETA + self.losses
        return alpha / (alpha + beta)

    def credible_interval_95(self) -> tuple[float, float]:
        """Approximate 95% credible interval for the Beta posterior using
        the beta distribution's quantile function. Falls back to normal
        approximation when scipy is unavailable."""
        alpha = PRIOR_ALPHA + self.wins
        beta = PRIOR_BETA + self.losses
        try:
            from scipy.stats import beta as beta_dist  # type: ignore
            return float(beta_dist.ppf(0.025, alpha, beta)), float(beta_dist.ppf(0.975, alpha, beta))
        except ImportError:
            mean = alpha / (alpha + beta)
            var = alpha * beta / ((alpha + beta) ** 2 * (alpha + beta + 1))
            sd = var ** 0.5
            lo = max(0.0, mean - 1.96 * sd)
            hi = min(1.0, mean + 1.96 * sd)
            return lo, hi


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


def _read_trades() -> list[dict]:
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


def _bucket_trades(
    trades: Iterable[dict], cutoff: datetime
) -> dict[Bucket, Counts]:
    """Group trades by (book × regime × enter_tag) and count wins/losses
    within the rolling window."""
    buckets: dict[Bucket, Counts] = defaultdict(Counts)
    for t in trades:
        close_ts = _parse_ts(t.get("close_date") or t.get("ts"))
        if close_ts is None or close_ts < cutoff:
            continue
        bucket = Bucket(
            book=str(t.get("book") or "unknown"),
            regime=str(t.get("regime_label") or "unknown"),
            enter_tag=str(t.get("enter_tag") or "untagged"),
        )
        c = buckets[bucket]
        if t.get("win"):
            c.wins += 1
        else:
            c.losses += 1
        c.trades.append({
            "ts": t.get("close_date"),
            "pair": t.get("pair"),
            "pnl": t.get("profit_abs"),
            "exit_reason": t.get("exit_reason"),
        })
    return buckets


def _aggregate(buckets: dict[Bucket, Counts]) -> dict:
    """Build an output structure indexed by book → regime → enter_tag → stats,
    plus aggregated views (book-level, book×regime-level)."""
    by_full: dict = {}
    by_book_regime: dict = defaultdict(Counts)
    by_book: dict = defaultdict(Counts)

    for b, c in buckets.items():
        by_full.setdefault(b.book, {}).setdefault(b.regime, {})[b.enter_tag] = {
            "wins": c.wins,
            "losses": c.losses,
            "n": c.n,
            "posterior_mean": round(c.posterior_mean(), 4),
            "ci_95": [round(x, 4) for x in c.credible_interval_95()],
        }
        # roll up
        br = by_book_regime[(b.book, b.regime)]
        br.wins += c.wins
        br.losses += c.losses
        bo = by_book[b.book]
        bo.wins += c.wins
        bo.losses += c.losses

    book_regime_summary: dict = {}
    for (book, regime), c in by_book_regime.items():
        book_regime_summary.setdefault(book, {})[regime] = {
            "wins": c.wins,
            "losses": c.losses,
            "n": c.n,
            "posterior_mean": round(c.posterior_mean(), 4),
            "ci_95": [round(x, 4) for x in c.credible_interval_95()],
        }

    book_summary: dict = {}
    for book, c in by_book.items():
        book_summary[book] = {
            "wins": c.wins,
            "losses": c.losses,
            "n": c.n,
            "posterior_mean": round(c.posterior_mean(), 4),
            "ci_95": [round(x, 4) for x in c.credible_interval_95()],
        }

    return {
        "by_book": book_summary,
        "by_book_regime": book_regime_summary,
        "by_book_regime_tag": by_full,
    }


def _atomic_write(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        "w", encoding="utf-8", dir=str(path.parent), delete=False, suffix=".tmp"
    ) as tmp:
        json.dump(payload, tmp, indent=2, default=str)
        tmp_path = Path(tmp.name)
    os.replace(tmp_path, path)


def main() -> int:
    trades = _read_trades()
    cutoff = datetime.now(tz=timezone.utc) - timedelta(days=WINDOW_DAYS)
    buckets = _bucket_trades(trades, cutoff)
    aggregated = _aggregate(buckets)

    payload = {
        "ts": datetime.now(tz=timezone.utc).isoformat(),
        "window_days": WINDOW_DAYS,
        "prior": {"alpha": PRIOR_ALPHA, "beta": PRIOR_BETA},
        "trades_in_window": sum(c.n for c in buckets.values()),
        "buckets": len(buckets),
        **aggregated,
    }
    _atomic_write(TRUST_SCORES, payload)
    logger.info(
        "trust_scorer wrote %s — %d trades in last %dd, %d buckets",
        TRUST_SCORES, payload["trades_in_window"], WINDOW_DAYS, payload["buckets"],
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
