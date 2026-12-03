"""Axis 19 — miner-supply-profitability-regime (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: blockchain-native miner supply dynamics (meta-signal — no standalone entries)
Timeframes: daily
Pairs: BTC/USDT

Activation summary (from registry):
Four-zone Puell Multiple (subsidy-only) gradient + Hash Ribbon
dual-confirm + FM5 halving exclusion + asymmetric duration gate + PEW
lead-lag state machine.

Tiers:
  * Zone 4 capitulation amplify: Puell<0.60 + NOT fm5 + velocity gate -> direction: amplify 1.07-1.10x (HR RECOVERING: 1.10, DECLINING: 1.07)
  * Zone 6 ultra-deep (NEW): Puell<0.75 + LTH-MVRV<0.80 + SOPR<0.90 -> direction: 1.15x (velocity bypass)
  * Zone 3 distribution suppress: Puell≥2.00 + HR NORMAL -> direction: suppress 0.87x (HR normal) / 0.91x (unconfirmed)
  * Zone 2 moderate suppress: Puell 1.50-2.00 -> direction: 0.93x
  * Zone 1 neutral: Puell 0.60-1.50 -> direction: 1.00x

Regime filters:
  - 60d suppress / 45d amplify duration gate
  - FM5 30d post-halving exclusion for Zone 4
  - PEW early warning: Zone 4 fires + axis 18 NOT Zone 5 → MVRV Zone 5 expected within 1-4 months
  - MINER_HIGH_FEE_PERIOD flag: fees>30% → Zone 3 0.87→0.90

Required external data:
  - Glassnode /v1/metrics/mining/puell_multiple
  - Glassnode /v1/metrics/mining/hash_rate

Failure modes (from registry):
  (none listed)

N_eff correlations (used by composite for ensemble sizing):
  - axis_6_CER: rho=None, penalty=None
  - axis_18_MVRV: rho=None, penalty=None
  - axis_20_VRP: rho=0.45, penalty=None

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

AXIS = 19
NAME = "miner-supply-profitability-regime"
REQUIRED_INDICATORS = frozenset({"puell_multiple_subsidy_only", "hash_ribbon_30d_60d", "hr_state", "fm5_post_halving", "days_in_amplify", "days_in_suppress", "pew_state", "axis_18_zone"})
CONFIDENCE_BASE = 0.7


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 19.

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
