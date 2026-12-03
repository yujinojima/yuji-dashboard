"""Axis 23 — exchange-netflow-regime-signal (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: on-chain supply dynamics / selling intent proxy (meta-signal — no standalone entries)
Timeframes: daily (weekly refresh)
Pairs: BTC/USDT

Activation summary (from registry):
BTC exchange reserve 7d net change z-score (90d baseline) two-mode +
SUPPLY_FLOOR_TAIL; day-indexed Coval-Stafford/Frazzini-Lamont decay.

Tiers:
  * MODE_A_AMP: netflow_z<-1.5 AND multi_exchange_outflow AND NOT institutional_settlement -> direction: amplify [1.06,1.04,1.02,1.01] over 4 days
  * MODE_AB_AMP: Mode A within active Mode B -> direction: amplify [1.10,1.08,1.06] over 3 days then back to MODE_B_AMP
  * MODE_B_AMP: netflow_z<-1.0 for ≥3 consecutive weeks -> direction: 1.05x non-decaying while active
  * MODE_B_TAIL: Mode B (3-4 weeks) ended -> direction: 1.03x wk1, 1.02x wk2
  * SUPPLY_FLOOR_TAIL: Mode B (≥5 weeks) ended -> direction: 1.03x wk1, 1.02x wk2
  * MODE_A_SUP: netflow_z>+1.5 -> direction: suppress [0.92,0.94,0.96] over 3 days

Regime filters:
  - INSTITUTIONAL_SETTLEMENT_MODE filter withholds suppress + caps amplify at 1.03x
  - multi_exchange outflow confirmation (Binance AND OKX 7d reserve decrease)

Required external data:
  - Glassnode balance_exchanges (BTC aggregate + per-exchange: binance, coinbase, okex)

Failure modes (from registry):
  - F1: OTC settlement (mitigation: INSTITUTIONAL_SETTLEMENT_MODE filter)
  - F2: Arb flows (mitigation: Multi-exchange confirmation)
  - F3: Miner confound (mitigation: N_eff Tier B axis 19)
  - F4: LTH cap lag (mitigation: Decay vector schedule)
  - F5: Coverage gaps (Hyperliquid) (mitigation: Z-score robust to level)
  - F6: Mode B false continuation (mitigation: Binance-specific filter)
  - F7: Mode AB sample size (mitigation: 1.10x cap + transition to MODE_B_AMP)
  - F8: SUPPLY_FLOOR_TAIL false activation (low-level drift) (mitigation: Require max netflow_z<-1.3 at least once in 5w window)

N_eff correlations (used by composite for ensemble sizing):
  - axis_7_funding: rho=0.25, penalty=None
  - axis_18_on_chain: rho=0.35, penalty=None
  - axis_19_miner: rho=0.4, penalty=None
  - axis_22_stablecoin: rho=0.1, penalty=None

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

AXIS = 23
NAME = "exchange-netflow-regime-signal"
REQUIRED_INDICATORS = frozenset({"netflow_z", "mode_b_weeks_active", "supply_floor_eligible", "multi_exchange_outflow", "institutional_settlement_mode"})
CONFIDENCE_BASE = 0.75


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 23.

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
