"""Axis 32 — cross-exchange-funding-divergence-signal (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: cross-venue leverage fragmentation (meta-signal — no standalone entries)
Timeframes: 8h settlement
Pairs: BTC/USDT, ETH/USDT, SOL/USDT

Activation summary (from registry):
Cross-venue funding rate MAD spread >2x 30d rolling with 2x2 venue-tier
x OI-direction regime matrix and Bouchaud t^-0.5 decay.

Tiers:
  * R1_STRONG: retail high-funding venue + OI rising ≥+2% -> direction: bearish SUPPRESS 0.88x
  * R1_WEAK: retail venue + OI flat/falling -> direction: mild SUPPRESS 0.93x
  * R2_MODERATE: institutional venue + OI rising -> direction: momentum AMPLIFY 1.07x
  * NEUTRAL: institutional venue + OI flat/falling -> direction: 1.00x

Regime filters:
  - Bouchaud t^-0.5 decay (tau_half 4h or 8h)
  - Hard reset at 8h settlement
  - venues_reporting ≥3 (stale guard 30min)
  - spot-perp basis <0.5%

Required external data:
  - Binance /fapi/v1/fundingRate + openInterest
  - OKX /api/v5/public/funding-rate-history + open-interest
  - Bybit /v5/market/funding/history + open-interest

Failure modes (from registry):
  - FM1: 8h settlement discretisation (mitigation: OI_LOOKBACK hyperopt 1/4/8h)
  - FM2: Regime misclassification (~40% to ~25%) (mitigation: 2x2 matrix F1≥0.60 gate)
  - FM3: OI data quality (wash-trading inflation) (mitigation: 2% threshold directional gate)
  - FM4: Venue basket staleness (mitigation: Quarterly review + venue_change_event flag)
  - FM5: Bouchaud gamma calibration (mitigation: H4 gate vs flat modifier)

N_eff correlations (used by composite for ensemble sizing):
  - axis_7: rho=0.45, penalty=None
  - axis_11: rho=0.35, penalty=None
  - axis_13: rho=0.2, penalty=None
  - axis_6: rho=0.25, penalty=None
  - axis_25: rho=0.15, penalty=None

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

AXIS = 32
NAME = "cross-exchange-funding-divergence-signal"
REQUIRED_INDICATORS = frozenset({"cross_funding_mad_ratio", "high_funding_venue", "oi_delta_pct", "venue_tier", "regime", "t_elapsed_h"})
CONFIDENCE_BASE = 0.7


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 32.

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
