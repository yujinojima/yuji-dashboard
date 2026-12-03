"""Axis 25 — liquidation-cascade-regime-signal (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: liquidation cascade event detector (meta-signal)
Timeframes: 1h
Pairs: BTC/USDT:USDT, ETH/USDT:USDT (0.85x weight)

Activation summary (from registry):
Long/Short liquidation detection with Phase 1 cascade propagation
(candles +0 to +phase1) and Phase 2 exhaustion mean-reversion (+3 to
+8).

Tiers:
  * LC Phase 1: long liquidation>$50M/1h AND >2.5x 30d MA -> direction: SUPPRESS longs (Candle+0: 0.88x decay to 0.98x)
  * LC Phase 2: Candles +3 to +8 post-LC -> direction: AMPLIFY longs (1.06x decay to 1.01x)
  * SC Phase 1: short liquidation>$50M/1h AND >2.5x MA -> direction: AMPLIFY longs (1.08x decay to 1.01x)
  * SC Phase 2: Candles +3 to +8 post-SC -> direction: SUPPRESS longs (0.94x decay to 0.99x)
  * MC: LC AND SC both >$30M in same 1h -> direction: NEUTRAL 1.00x (FM2)

Regime filters:
  - Tier 1 small $10-50M: 0.50x weight scaling
  - Tier 2 $50-200M: full weight
  - Tier 3 >$200M: 1.15x escalation cap 1.25x / floor 0.80x
  - ADX_1h>25: Phase 1 extended +1 candle
  - ADX_1h>35: Phase 2 cancelled (parabolic bypass)
  - FM3 systemic: >$1B/24h suppress all

Required external data:
  - CoinGlass /public/v2/liquidation_history
  - Binance allForceOrders (30-day fallback)

Failure modes (from registry):
  - FM1: Cascade extension Phase 2 re-triggers Phase 1 (mitigation: cascade_active flag reset)
  - FM2: Mixed cascade (MC) - directional wash (mitigation: NEUTRAL 1.00x)
  - FM3: Systemic event (hack/contagion) >$1B/24h (mitigation: FM3 flag suppress all)
  - FM4: Thin liquidity 02-04 UTC (mitigation: OI_total<$5B halve thresholds)
  - FM5: Stale API >30min (mitigation: Neutral + Binance fallback)
  - FM6: Parabolic regime ADX>35 (mitigation: Phase 2 cancelled)

N_eff correlations (used by composite for ensemble sizing):
  - axis_11_OI_div: rho=0.65, penalty=None
  - axis_7_funding: rho=0.45, penalty=None
  - axis_13_basis: rho=0.35, penalty=None
  - axis_24_OBI: rho=0.4, penalty=None
  - axis_18_supply: rho=0.15, penalty=None
  - axis_21_ETF: rho=0.2, penalty=None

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

AXIS = 25
NAME = "liquidation-cascade-regime-signal"
REQUIRED_INDICATORS = frozenset({"long_liq_usd_1h", "short_liq_usd_1h", "liq_ma_30d", "oi_delta", "atr_14", "adx_1h"})
CONFIDENCE_BASE = 0.75


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 25.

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
