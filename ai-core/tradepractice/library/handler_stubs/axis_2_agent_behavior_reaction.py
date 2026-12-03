"""Axis 2 — agent-behavior-reaction (sophisticated).

**STATUS: GENERATED STUB — activation logic not yet implemented.**

Signal class: reaction classifier / meta-gate (wraps every other prim)
Timeframes: 1h
Pairs: (any)

Activation summary (from registry):
Delay-and-classify gate between router and composite. Every firing is
held `reaction_delay_bars` (default 2) bars then classified ACCEPTED /
REJECTED / UNCLEAR against ATR-normalized follow-through + volume
signature.

Tiers:
  * ACCEPTED: (current - entry) x direction > 0.3 x ATR AND current_volume > 0.8 x volume_sma_20 -> direction: forward original firing unchanged
  * REJECTED: (current - entry) x direction < -0.1 x ATR OR (|current - entry| < 0.1 x ATR AND current_volume < 0.6 x volume_sma_20) -> direction: flip original direction (fade traps)
  * UNCLEAR_dropped: after 2x delay_bars still UNCLEAR -> direction: drop (not traded)

Regime filters:
  - Per-prim delay override via FiringPrim.meta['reaction_delay_bars']
  - Default delay 2 bars; high-freq prims may set 1; daily regime signals may set 0 (bypass)

Required external data:
  (none listed)

Failure modes (from registry):
  - FM1: False rejection on noise pullback (mitigation: Require weak-volume confirmation for REJECTED)
  - FM2: Late acceptance after move spent (mitigation: Min combined confidence re-evaluated at mature bar)
  - FM3: Volume-spike noise triggers ACCEPTED (mitigation: Handlers set reaction_delay_bars=3 via meta)
  - FM4: UNCLEAR_dropped absorbs edge (mitigation: Monitor drop rate; widen ACCEPT_ATR_MULT if >40%)
  - FM5: Per-prim delay mis-specification (mitigation: Registry reaction_delay_bars per axis)
  - FM6: Regime-dependent threshold drift (mitigation: G4 walk-forward; H4 volatility-conditioned thresholds)
  - FM7: Composite netting on flipped signals (mitigation: Attribution meta flags reaction_flipped_from)
  - FM8: Cross-pair contamination during HIGH_CORR regimes (mitigation: Deferred — single-pair queues only)
  - FM9: Backtest vs live timing drift (mitigation: Snapshot-only mature; no lookahead by construction)
  - FM10: Pending queue memory growth (mitigation: Force-drop at 2x delay max-age)

N_eff correlations (used by composite for ensemble sizing):
  (none declared)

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

AXIS = 2
NAME = "agent-behavior-reaction"
REQUIRED_INDICATORS = frozenset({"atr", "volume_sma_20", "close", "volume"})
CONFIDENCE_BASE = None  # set per registry


def check(dataframe, metadata, context) -> FiringPrim | None:  # noqa: ARG001
    """Activation check for axis 2.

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
