"""Axis 24 — order-book-depth-imbalance (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: microstructure / resting-order pressure (meta-signal — no standalone entries)
Timeframes: 15m poll, 4h strategy
Pairs: BTC/USDT, ETH/USDT

Activation summary (from registry):
Multi-venue OBI composite (Binance 70% / Coinbase 20% / OKX 10%) with
Mode A spike (onset) and Mode B sustained (6 polls); Bouchaud decay +
CVD proxy co-fire.

Tiers:
  * Mode A ABSORPTION: composite ratio>2.0 with onset 3-poll confirmation + VWAP_4h anchor + adx<25 -> direction: amplify decay [1.08,1.04,1.01] (ADX<15 factor 1.12; ADX>25 factor 0.85)
  * Mode A DISTRIBUTION: composite ratio<0.50 onset 3-poll -> direction: suppress decay [0.92,0.96,0.99]
  * Mode B ABSORPTION: composite ratio>1.50 mean over 6 polls all>1.30 -> direction: 1.05x while active + tail [1.03,1.01]
  * Mode B DISTRIBUTION: composite<0.67 mean 6 polls all<0.77 -> direction: 0.95x while active + tail [0.97,0.99]

Regime filters:
  - CVD co-fire bonus: Mode A + cvd_z>+0.5 → +0.02x (cap 1.10x); <-0.5 → -0.02x (floor 1.00x)
  - VWAP_4h distance decay: far>1.5% neutral; partial>0.5% 0.50x
  - Thin-book FM5: composite depth<$5M neutral
  - Basis FM4: basis_modifier<0.90 neutral

Required external data:
  - Binance /api/v3/depth limit=500
  - Coinbase product_book limit=50
  - OKX /api/v5/market/books sz=20
  - Binance /api/v3/aggTrades (CVD proxy)

Failure modes (from registry):
  - FM1: Spoofed walls (mitigation: Onset-detection + multi-venue composite)
  - FM2: REST polling lag (mitigation: Decay schedule 15m->4h horizon)
  - FM3: Cross-exchange blind (mitigation: Multi-venue composite + disagreement protocol)
  - FM4: Funding dislocation (mitigation: axis 13 output<0.90 disable)
  - FM5: Thin-book regime (mitigation: Total depth<$5M neutral)
  - FM6: CVD wash-trade inflation (mitigation: Matched-pair filter (<1s, ±1% size); AP5 if>30%)

N_eff correlations (used by composite for ensemble sizing):
  - axis_6_VWAP: rho=0.3, penalty=None
  - axis_7_funding: rho=0.35, penalty=None
  - axis_11_OI: rho=0.25, penalty=None
  - axis_13_basis: rho=0.2, penalty=None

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

AXIS = 24
NAME = "order-book-depth-imbalance"
REQUIRED_INDICATORS = frozenset({"composite_ratio", "bnb_ratio", "cbp_ratio", "okx_ratio", "cvd_15m_z", "mode_a_direction", "mode_b_active", "candle_counter", "adx_1h", "vwap_4h"})
CONFIDENCE_BASE = 0.75


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 24.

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
