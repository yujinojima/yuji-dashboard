"""Axis 11 — oi-price-divergence-signal (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: positioning exhaustion (OI rate-of-change vs price)
Timeframes: 1h
Pairs: BTC/USDT:USDT, ETH/USDT:USDT

Activation summary (from registry):
Three-tier (A rapid / B dual / C moderate) price new-low + OI decline +
RSI 25-45 + CVD positive + tiered ADX + EMA200 slope + rollover
exclusion + ETF AP gate.

Tiers:
  * Tier A rapid: price 20bar new low + oi_change_10bar<-0.07 + RSI 25-45 + CVD_10bar>0 + regime gate + EMA200 slope>=-2% + NOT rollover + OI freshness≤2 bars -> direction: long; stop -1.5xATR floor -8%
  * Tier B dual: rapid AND oi_change_20bar<-0.05 simultaneously -> direction: long 1.5x size multiplier
  * Tier C moderate: oi_change_20bar<-0.05 + full regime + CVD + post-2024 ETF AP gate |oi_change_10bar|<0.03 -> direction: long (no size multiplier)
  * suppress meta-signal: price 20bar new HIGH + oi_change_20bar<-0.05 -> direction: suppress sister longs 72h

Regime filters:
  - ADX<30 full / ADX 30-35 + falling allow / rising suppress / >35 hard block
  - NOT capitulation-exhaustion active (RSI<25 + N≥5 reds + vol>2.5x)
  - Binance quarterly expiry ±48h exclusion

Required external data:
  - Binance /fapi/v1/openInterestHist (30d fallback)
  - Coinglass 3-year OI archive (subscription)

Failure modes (from registry):
  - L1: No own-data backtest BLOCKING
  - L2: Binance openInterestHist 30-day BLOCKING G1
  - L3: Binance variable OI refresh (GitHub #12583) (mitigation: Pre-backtest <5% missing bars check)
  - L4: ETF AP contamination post-2024 (mitigation: Tier C ETF AP filter)
  - L5: ADX directionality gate heuristic (mitigation: 5-bar shift at 4h resolution)
  - L6: Quarterly rollover precision (mitigation: Binance exact expiry ±48h)
  - L7: McLean-Pontiff OOS (mitigation: IS Sharpe≥1.20 for live≥0.70)
  - L8: CVD gate alignment residual (mitigation: Hatch D monitor)
  - L9: Dual-gate interaction Tier B (mitigation: Empirical verify)
  - L10: Traditional futures → crypto transfer residual (mitigation: 48-cell plateau calibration)

N_eff correlations (used by composite for ensemble sizing):
  - axis_9_LSR: rho=0.4, penalty=-15%
  - axis_7_funding: rho=0.45, penalty=-15%

To promote this stub to a real handler:
  1. Implement the conditional logic in check() per activation summary + tiers.
  2. Ensure the required indicators are populated upstream (indicators.py).
  3. Wire any missing external data in external_data.py.
  4. Move this file into freqtrade/user_data/strategies/swarm/handlers/.
  5. Import it in handlers/__init__.py and add to HANDLERS dict.
  6. Re-run ai-core/tradepractice/library/audit.py to confirm stage shift
     from HANDLER_STUB to HANDLER_REAL.
"""
from __future__ import annotations

import logging

from ..types import FiringPrim

logger = logging.getLogger(__name__)

AXIS = 11
NAME = "oi-price-divergence-signal"
REQUIRED_INDICATORS = frozenset({"oi_change_10bar", "oi_change_20bar", "rsi_14", "cvd_10bar", "adx_4h", "adx_4h_shift5", "ema200_4h_slope_pct", "price_20bar_low"})
CONFIDENCE_BASE = 0.7


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 11.

    Contract matches the rest of swarm/handlers/*.py:
      - Return None when this axis is NOT firing on the current bar.
      - Return a FiringPrim(axis, tier, confidence, direction, meta) when
        the activation conditions are met.

    TODO: implement the conditional logic. This stub currently returns
    None (no signal) so the router stays safe while the real logic is
    written.
    """
    entry = context.get("registry_entry") or {}
    params = entry.get("params") or {}

    if len(dataframe) < 2:
        return None

    if not REQUIRED_INDICATORS.issubset(dataframe.columns):
        # One-shot log so missing-indicator is visible during development.
        logger.debug(
            "axis %d (%s) skipping — missing indicators: %s",
            AXIS, NAME, REQUIRED_INDICATORS - set(dataframe.columns),
        )
        return None

    # TODO: translate activation summary into a pandas check against
    # dataframe.iloc[-1] (and earlier bars as needed).
    #
    # Template:
    #   curr = dataframe.iloc[-1]
    #   prior = dataframe.iloc[-2]
    #   if not (<tier A condition>): return None
    #   confidence = clamp_unit(CONFIDENCE_BASE + <factor adjustments>)
    #   return FiringPrim(
    #       axis=AXIS,
    #       tier="A",  # or "B" / "C" / "D" per registry tiers
    #       confidence=confidence,
    #       direction="long",  # or "short"
    #       meta={"<handler-specific attribution keys>": ...},
    #   )

    return None
