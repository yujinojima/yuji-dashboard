# Decision: vwap-deviation-mean-reversion → anti-prim

**Date:** 2026-04-26
**Cycle:** Freqtrade Cycle 7 (REFINE)
**Escape Hatch:** A — IS WR below breakeven across parameter cells at n ≥ 100

---

## Decision

`vwap-deviation-mean-reversion` (sophisticated tier, cycle 74) is permanently reclassified as **anti-prim**. No further refinement cycles will be run.

## Evidence

| Cycle | Entry | R:R | Breakeven WR | Actual WR | n | Verdict |
|-------|-------|-----|-------------|-----------|---|---------|
| 5 (2026-04-25) | −1.25σ | 1.67:1 | 37.5% | 16.5% | 461 | FAIL |
| 7 (2026-04-26) | −1.50σ | 3.0:1 | 25.0% | 12.0% | 291 | FAIL — Escape Hatch A |

## Mechanism Autopsy

The VWAP reversion mechanism **does** activate correctly: 33 of 291 trades (11.3%) exited via `vwap_reversion_complete` with 100% WR and avg +0.72% — the institutional gravity hypothesis is real.

The problem: 87.6% of trades exit via `trailing_stop_loss` before VWAP is reached. At 1h timeframe on BTC/ETH, directional continuation after a VWAP deviation is the dominant regime outcome, not mean reversion. The mechanism is too rare to overcome the stop-out rate even at optimistic R:R=3.0:1.

## Why Deeper Entry Didn't Help

Tightening entry from 1.25σ to 1.50σ reduced n (from 461 to 291) but did not improve WR (16.5% → 12.0%). Deeper entries do not select "more exhausted" momentum — they select rarer events that remain dominated by the same directional continuation failure mode.

## What Cannot Be Fixed

- Directional continuation at 1h is not addressable with entry parameter tuning
- CVD gate already filters informed selling; the remaining entries are structurally losing
- Reducing breakeven WR further (deeper R:R) would require entries so rare they produce n < 30

## Retained Knowledge

1. **Anti-prim signal:** Any strategy entering VWAP − Nσ at 1h on BTC/ETH without a regime-switch filter should expect WR ~12–17%, not the 67.2% naive baseline
2. **Naive baseline overfit:** The naive 67.2% WR (cycle 51, no filters) was a lookback artifact — filters that should improve signal actually reveal the base mechanism doesn't hold at IS
3. **Mechanism validity in isolation:** vwap_reversion_complete winners are real (100% WR). A signal that fires only when ADX turns down mid-trade (momentum exhaustion confirmation) might salvage the mechanism — but that would be a new prim, not a refinement of this one

## Related Prims

- `rsi-oversold-mean-reversion` — overlapping mechanism; check for same anti-prim signal
- Any prim using VWAP deviation as entry gate should incorporate this evidence
