"""Axis 21 — btc-etf-institutional-flow (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: institutional demand flow (meta-signal — no standalone entries)
Timeframes: daily (broadcast)
Pairs: BTC/USDT, ETH/USDT (secondary 0.70x)

Activation summary (from registry):
Net US BTC ETF flow (GBTC-excluded, AUM-normalized, 30d z-score) with
day-indexed Coval-Stafford decay; ETH co-fire bonus; RSI_4h≥38 direction
gate for amplify.

Tiers:
  * IMPULSE_STD: btc_flow_pct_z>+1.5, 3-day window -> direction: amplify
  * IMPULSE_LARGE: btc_flow_pct_z>+2.5, 5-day window -> direction: amplify
  * CLUSTER_ACTIVE: 3+ consecutive days btc_flow_pct_z>+0.75 (1.10x non-decaying) -> direction: amplify
  * SUPPRESS_STD: btc_flow_pct_z<-1.5, 3-day window -> direction: suppress
  * SUPPRESS_LARGE: btc_flow_pct_z<-2.5, 5-day window -> direction: suppress

Regime filters:
  - Decay schedule IMPULSE_STD [1.08,1.06,1.04]
  - IMPULSE_LARGE [1.12,1.09,1.06,1.04,1.02]
  - ETH co-fire bonus +0.04x (cap 1.16x)
  - ETH-only echo 1.04x

Required external data:
  - CoinGlass ETF flow + AUM per product
  - Binance spot ETF products (IBIT, FBTC, ARKB, BITB)
  - ETH ETF products (ETHA, FETH, ETHW)

Failure modes (from registry):
  - F1: Data lag (mitigation: Decay schedule models residual drift T+1-T+5)
  - F2: Momentum conflict (mitigation: RSI_4h≥38 gate)
  - F3: Short data history (27 months) (mitigation: Sub-period stability gate in G2)
  - F4: AUM scale dependency (mitigation: Flow_pct normalization)
  - F5: Non-AP secondary market noise (mitigation: AUM normalization + high-z threshold)
  - F6: GBTC distortion (mitigation: GBTC excluded)
  - F7: Flat modifier overstates days 2+ (mitigation: Coval-Stafford decay schedule)
  - F8: ETH co-fire false positive (coordinated noise) (mitigation: Co-fire bonus amplify-only)

N_eff correlations (used by composite for ensemble sizing):
  - axis_7: rho=0.35, penalty=None
  - axis_18: rho=0.2, penalty=None
  - axis_22: rho=0.55, penalty=None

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

AXIS = 21
NAME = "btc-etf-institutional-flow"
REQUIRED_INDICATORS = frozenset({"btc_flow_pct_z", "eth_flow_pct_z", "rsi_4h", "decay_index", "cluster_consecutive"})
CONFIDENCE_BASE = 0.75


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 21.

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
