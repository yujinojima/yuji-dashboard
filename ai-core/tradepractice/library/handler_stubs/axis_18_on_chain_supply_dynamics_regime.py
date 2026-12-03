"""Axis 18 — on-chain-supply-dynamics-regime (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: blockchain-native supply dynamics (meta-signal — no standalone entries)
Timeframes: daily (broadcast to 4h)
Pairs: BTC/USDT, ETH/USDT (0.80x discount)

Activation summary (from registry):
MVRV Velocity Gate + LTH/STH disaggregation + Mode A/B/C three-mechanism
architecture + Zone 6 (MVRV<0.75).

Tiers:
  * Zone 6 ultra-deep: MVRV<0.75 + LTH-MVRV<0.80 + SOPR<0.90 -> direction: 1.15x (velocity bypass)
  * Zone 5 capitulation: MVRV 0.75-1.0 + velocity≥0 + DUAL_AMPLIFY LTH<1.10 AND STH<1.10 -> direction: 1.10x (SOPR<0.98) / 1.05x
  * Zone 5 neutral_hot: MVRV<1.0 + velocity<0 (crash continuing) -> direction: 1.00x (amplify withheld)
  * Zone 4 mild accum: MVRV 1.0-1.10 -> direction: 1.05x (dual/LTH) / 1.02x
  * Zone 3 distribution: MVRV≥2.5 + DUAL_SUPPRESS + SOPR>1.15 -> direction: 0.85x (dual) / 0.88x (LTH-only)
  * Zone 2 mild distribution: MVRV 2.0-2.5 -> direction: 0.92x (dual) / 0.94x (LTH-only)
  * Mode B netflow tactical: |netflow_7d shock_ratio|>2.5 regardless of MVRV -> direction: 1.04x/1.06x amplify (outflow) or 0.92x/0.95x suppress (inflow)
  * Mode C SOPR pivot: SOPR crosses above 1.0 after ≥7 days below -> direction: 1.05x for 7 days

Regime filters:
  - 90d suppress / 30d amplify duration + soft-cap decay (4%/week)
  - Zone 6 45-day duration cap

Required external data:
  - Glassnode mvrv
  - Glassnode mvrv_z_score
  - Glassnode mvrv_long_term_holder_momentum (Advanced)
  - Glassnode mvrv_short_term_holder (Advanced)
  - Glassnode sopr
  - Glassnode exchange balance

Failure modes (from registry):
  - L1: G_DATA paid tier for Advanced metrics
  - L2: G1 frequency scan pending Zone 2 ≥10
  - L3: SOPR practitioner metric (ADDRESSED H6 Hong-Stein)
  - L4: ETH MVRV reliability (mitigation: 0.80x discount)
  - L5: N_eff 2 axes (RESOLVED) (mitigation: 9 overlapping axes with tiers)
  - L6: Duration gate fixed (RESOLVED) (mitigation: 81-cell CPCV hyperopt)
  - L7: Velocity gate absent (RESOLVED) (mitigation: mvrv_velocity_7d≥0 mandatory Z5)
  - L8: Aggregate MVRV conflation (RESOLVED) (mitigation: LTH/STH disaggregation)
  - L9: Mode B additive (RESOLVED) (mitigation: Standalone state machine)
  - L10: SOPR zone-only (RESOLVED) (mitigation: Mode C standalone pivot)
  - L11: Zone 5 amplifies into declining (RESOLVED) (mitigation: Velocity gate H4)
  - L12: Ultra-deep informal (RESOLVED) (mitigation: Zone 6 formalised)

N_eff correlations (used by composite for ensemble sizing):
  - axis_6_CER: rho=0.45, penalty=None
  - axis_7_funding: rho=0.4, penalty=None
  - axis_9_LSR: rho=0.3, penalty=None
  - axis_11_OI: rho=0.35, penalty=None
  - axis_15_IV: rho=0.25, penalty=None
  - axis_16_GEX: rho=0.15, penalty=None
  - axis_20_VRP: rho=0.3, penalty=None
  - axis_21_ETF: rho=0.2, penalty=None
  - axis_22_stablecoin: rho=0.35, penalty=None
  - axis_23_netflow: rho=0.55, penalty=None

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

AXIS = 18
NAME = "on-chain-supply-dynamics-regime"
REQUIRED_INDICATORS = frozenset({"mvrv", "mvrv_z", "lth_mvrv", "sth_mvrv", "mvrv_velocity_7d", "sopr", "sopr_streak_below_1", "netflow_7d_shock_ratio"})
CONFIDENCE_BASE = 0.75


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 18.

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
