"""Axis 27 — social-sentiment-narrative-momentum (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: behavioral / sentiment (meta-signal — no standalone entries)
Timeframes: daily refresh, 1h/4h entries
Pairs: BTC/USDT:USDT, ETH/USDT:USDT (0.75x)

Activation summary (from registry):
Multi-source composite (F&G 60% + Santiment social_vol 25% + Google
Trends 15%) z-score with 3 modes (A extremes, B social velocity, C
Trends velocity); weekend stratification.

Tiers:
  * Mode A-Long full: composite_z>+2.0 + ADX<25 + BTC.D 42-68% -> direction: amplify 1.12x (1.18x weekend)
  * Mode A-Long partial: composite_z +1.5 to +2.0 -> direction: 1.08x / 1.14x weekend
  * Mode A-Short full: composite_z<-2.0 + gates -> direction: suppress 0.82x (0.78x weekend)
  * Mode B-Suppress: social_vol_z>+2.5 + price_chg_24h<-1% + composite_z neutral -> direction: 0.88x (Santiment) / 0.94x (proxy)
  * Mode B-Amplify: social_vol_z<-1.5 + price_chg_24h<-3% + composite_z neutral -> direction: 1.07x / 1.035x proxy
  * Mode C-Amplify: gtrends_z<-1.8 + price_change_7d<-10% + composite_z in [0,+1.5] -> direction: 1.05x (14d)
  * Mode C-Suppress: gtrends_z>+2.2 + price_change_7d>+15% + composite_z in [-1.5,0] -> direction: 0.93x (10d)

Regime filters:
  - DOW multipliers: Monday 1.025, Friday 0.975
  - Pair discount BTC 1.00 / ETH 0.90 / other 0.75
  - Class A vs Class B weights

Required external data:
  - Alternative.me F&G API
  - Santiment social_volume_total (paid)
  - pytrends Google Trends BTC-USD

Failure modes (from registry):
  - FM1: Trending regime ADX>25 (mitigation: Mode A deactivated)
  - FM2: Major macro event (GDELT>500 articles/24h) (mitigation: All modes neutral)
  - FM3: Alternative.me API outage (mitigation: Retain <48h stale else 1.00x)
  - FM4: Altseason BTC.D<42% (mitigation: All modes neutral)
  - FM5: composite_z sustained >14d/10d (mitigation: Duration cap + cooldown 7d)
  - FM6: Santiment unavailable (mitigation: Mode B 0.50x scalar + Trends proxy)
  - FM7: Google Trends gap (pytrends rate limit) (mitigation: Mode C deactivate)
  - FM8: Post-2022 IS Sharpe decay (AP-E) (mitigation: Kelly α cap 0.08)

N_eff correlations (used by composite for ensemble sizing):
  - axis_7_funding: rho=0.35, penalty=None
  - axis_11_OI: rho=0.4, penalty=None
  - axis_18_supply: rho=0.2, penalty=None
  - axis_21_ETF: rho=0.25, penalty=None
  - axis_25_cascade: rho=0.15, penalty=None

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

AXIS = 27
NAME = "social-sentiment-narrative-momentum"
REQUIRED_INDICATORS = frozenset({"composite_z", "fg_z", "social_vol_z", "gtrends_z", "adx_4h", "btc_dom", "is_weekend", "price_change_24h", "price_change_7d"})
CONFIDENCE_BASE = 0.7


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 27.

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
