"""Axis 33 — token-vesting-unlock-signal (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: token vesting / supply unlock (meta-signal)
Timeframes: 1h/4h entries, daily refresh
Pairs: SOL, ARB, OP, STRK, AVAX, APT, SUI, INJ, TIA

Activation summary (from registry):
Exponential time-decay suppressor(t)=S_min+(1-S_min)*(1-exp(-t/τ)); VC
fund-cluster amplifier; OTC absorption discount.

Tiers:
  * Mode A seed/VC/private (S_min 0.85, τ=2.5d): cliff_pct≥5% + days_to_unlock≤7d + recipient VC + unlock_usd≥$10M -> direction: suppress 0.85x decaying
  * Mode A private_large (S_min 0.82, τ=2.0d): cliff_pct≥10% -> direction: deeper suppress 0.82x decaying fast
  * Mode A team/foundation (S_min 0.91, τ=5.0d): cliff_pct≥5% + team/foundation recipient -> direction: suppress 0.91x slower decay
  * Mode B VC class (S_min 0.91): (cliff_pct 2-5% + days_to_unlock≤14d) OR (linear_pct_7d≥2% + 14d) -> direction: suppress 0.91x flat (linear)
  * Mode B team class (S_min 0.94): Mode B + team/foundation -> direction: 0.94x flat

Regime filters:
  - VC fund cluster: ≥2 tokens same fund ±14d → cluster_factor (ρ=0.45, δ=0.08)
  - OTC absorption: unlock≥$50M + otc_fraction proxy
  - Hard floor axis-25 co-active 0.88x
  - Cluster absolute floor 0.78x

Required external data:
  - TokenUnlocks.app /api/v1/unlocks
  - DeFiLlama /protocol/{slug}/unlocks
  - Kaiko large-trade filter (OTC proxy)
  - Arkham entity labels (OTC wallet proxy)

Failure modes (from registry):
  (none listed)

N_eff correlations (used by composite for ensemble sizing):
  - axis_23_netflow: rho=0.25, penalty=None
  - axis_25_cascade: rho=0.1, penalty=None
  - axis_31_BTC_dom: rho=0.05, penalty=None
  - axis_22_stablecoin: rho=0.1, penalty=None
  - intra_33_cluster: rho=0.45, penalty=None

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

AXIS = 33
NAME = "token-vesting-unlock-signal"
REQUIRED_INDICATORS = frozenset({"cliff_date", "cliff_pct", "recipient_class", "unlock_usd", "days_since_cliff", "fund_name", "otc_fraction"})
CONFIDENCE_BASE = 0.72


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 33.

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
