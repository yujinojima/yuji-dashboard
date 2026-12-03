"""Axis 22 — stablecoin-supply-momentum-signal (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: crypto-market liquidity proxy (meta-signal — no standalone entries)
Timeframes: daily
Pairs: BTC/USDT

Activation summary (from registry):
2-window composite (3d+7d, weights 0.60/0.40; dropped 14d post-Merge) +
USDT/USDC mode + saturation gate + duration cap.

Tiers:
  * AMPLIFY_STRONG: composite_z>+1.5 AND z_3d>+1.0 AND z_7d>+1.0 AND NOT saturation AND NOT duration_cap -> direction: 1.08x (BALANCED) / 1.10x (USDC_DOM) / 1.05x (USDT_DOM)
  * AMPLIFY: composite_z>+1.5 AND NOT saturation AND NOT duration_cap -> direction: 1.06x / 1.08x / 1.03x by mode
  * SATURATION_CAP: composite_z>+1.5 AND saturation_gate_active (supply_level_z>2.0) -> direction: 1.03x
  * DURATION_CAP: amplify_count≥42 days -> direction: 1.01x
  * SUPPRESS_STRONG: composite_z<-1.5 AND z_3d<0 AND z_7d<0 -> direction: 0.90x
  * SUPPRESS: composite_z<-1.5 -> direction: 0.92x
  * SUPPRESS_SOFT: composite_z in (-1.5,-1.0) -> direction: 0.97x

Regime filters:
  - Duration cap: 42 days default [30,55]; reset 4 days [2,7]
  - Saturation: supply_level_z>2.0 (2-year baseline)

Required external data:
  - DeFiLlama /stablecoincharts/all?stablecoin=1 (USDT) & stablecoin=2 (USDC)

Failure modes (from registry):
  (none listed)

N_eff correlations (used by composite for ensemble sizing):
  - axis_7_funding: rho=0.3, penalty=None
  - axis_21_ETF: rho=0.55, penalty=None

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

AXIS = 22
NAME = "stablecoin-supply-momentum-signal"
REQUIRED_INDICATORS = frozenset({"composite_z", "z_3d", "z_7d", "usdt_usdc_ratio", "sc_mode", "supply_level_z", "saturation_gate_active", "duration_state", "amplify_day_count"})
CONFIDENCE_BASE = 0.7


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 22.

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
