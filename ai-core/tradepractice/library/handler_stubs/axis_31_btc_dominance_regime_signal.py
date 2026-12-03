"""Axis 31 — btc-dominance-regime-signal (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: intra-crypto capital rotation (meta-signal — no standalone entries)
Timeframes: daily
Pairs: (any)

Activation summary (from registry):
BTC.D_adj z-score (stablecoin-excluded denominator) triggers SUPPRESS
non-BTC when >+1.5 and AMPLIFY when <-1.5, with ETH lag model and
post-ETF conditional scalars.

Tiers:
  * MODE_A_RISING (SUPPRESS): btcd_z_adj>+1.5 AND BTC.D_adj in [42%,72%] -> direction: suppress non-BTC
  * MODE_A_FALLING (AMPLIFY): btcd_z_adj<-1.5 AND BTC.D_adj in [42%,72%] -> direction: amplify non-BTC (ETH delayed)

Regime filters:
  - pre-ETF scalars AMPLIFY 1.07x / SUPPRESS 0.87x
  - post-ETF scalars AMPLIFY 1.05x / SUPPRESS 0.88x (provisional)
  - ETH lag ramp: day0 1.00x, days1-2 1.03x, day≥3 full AMPLIFY

Required external data:
  - CoinGecko /api/v3/global
  - CoinGecko /api/v3/coins/categories?id=stablecoins
  - CMC pro (fallback)

Failure modes (from registry):
  - FM1: Stablecoin supply distortion (mitigation: Stablecoin-adjusted denominator (CoinGecko categories endpoint))
  - FM2: Continuous threshold noise (mitigation: ±1.5σ gate with HyperOpt 1.2/1.5/1.8)
  - FM3: New chain dilution (mitigation: 90d rolling baseline absorbs)
  - FM4: Post-ETF regime shift (mitigation: Epoch-conditional scalars (pre/post Jan 2024))
  - FM5: CoinGecko API outage (mitigation: CMC fallback + prior-day stablecoin_mcap)

N_eff correlations (used by composite for ensemble sizing):
  - axis_17: rho=0.3, penalty=None
  - axis_27: rho=0.2, penalty=None
  - axis_29: rho=0.38, penalty=None
  - axis_30: rho=0.15, penalty=None
  - axis_25: rho=0.2, penalty=None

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

AXIS = 31
NAME = "btc-dominance-regime-signal"
REQUIRED_INDICATORS = frozenset({"btc_mcap", "stablecoin_mcap", "total_mcap_adj", "btcd_adj", "btcd_z_adj", "rho_dynamic_31_29"})
CONFIDENCE_BASE = 0.7


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 31.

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
