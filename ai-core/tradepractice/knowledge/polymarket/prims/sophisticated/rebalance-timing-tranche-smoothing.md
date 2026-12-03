---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:58:01+10:00
cycle: 3
---

---

## Prim: rebalance-timing-tranche-smoothing
**Level:** sophisticated → **51st freqtrade sophisticated prim**
**Axis:** null (execution layer)
**Commit:** `0d05045`

### 3 advances over intermediate (A7–A9)

**A7 — Renyi entropy T-boundary:** Closed-form derivation: if `signal_AC_at_decay_horizon < 0.10` → T=2 ceiling regardless of stated decay class. Replaces the naive "DECAY_SLOW always T=3" rule with an information-theoretic threshold. Hyperopt: `ac_threshold ∈ {0.08, 0.10, 0.12}`.

**A8 — Synchronized entry budget:** FIFO queue capped at depth 3 across all concurrent DECAY_SLOW co-fires. Excess prims held in PENDING (not dropped), re-evaluated next bar. Priority: highest composite confidence. FM7 activation rate feeds EH_RTS_B decision.

**A9 — EWMA σ_slip recalibration:** `σ_slip_ewma = 0.94×σ_prev + 0.06×|actual_slip|` (λ=0.94, τ_half≈30 bars) replaces static lookback in the fee-drag gate (A3). Cold-start at p90 historical slip. Addresses FM3 dynamic variation.

### 3 new academic anchors
- **Almgren & Chriss 2000** JoR — theoretical proof √T market-impact scaling for temporal order splitting
- **Bertsimas & Lo 1998** JFM — DP solution: T equal tranches are optimal for minimizing expected implementation shortfall; T boundary from signal-to-noise
- **Nikolopoulos 2026** arXiv:2604.15531 — AP_C block-bootstrap gate for FM9 (scale-gap at 1h intraday)

### New failure modes
- **FM7:** ≥5 co-fire queue overload → A8 cap + EH_RTS_B
- **FM8:** ADX regime flip mid-tranche → A5 abort-and-restart extended to regime flips
- **FM9:** RTL evidence at monthly equity scale may not hold at 1h crypto → AP_C block-bootstrap p<0.05 required before live

**Bank state:** 43N / **46I** / **51S** | 40 axes unchanged
