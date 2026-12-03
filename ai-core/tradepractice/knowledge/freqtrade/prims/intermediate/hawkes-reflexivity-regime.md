---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:53:42+10:00
cycle: 1
status: SUPERSEDED by sophisticated/hawkes-reflexivity-regime.md (cycle 1, 2026-04-24)
---

Committed `6c7cdb0`.

---

## Prim: hawkes-reflexivity-regime
**Level:** intermediate (elevated from naive — cycle 1, 2026-04-24)
**Project:** freqtrade
**Axis:** 38 (proposed)

### What was done

All freqtrade intermediates already had sophisticated counterparts. `hawkes-reflexivity-regime` was the strongest naive-without-intermediate candidate: 4 academic anchors, free data (1h OHLCV), axis 38 formally proposed.

**5 advances implemented over naive:**

| Advance | Change | Grounding |
|---------|--------|-----------|
| Window | 24-bar → 48-bar | Bacry et al. (2015 MMiL): AR(1) proxy requires n≥40–60 for stable branching ratio estimate |
| HIGH threshold | 0.15 → 0.20 | Filimonov & Sornette (2012): n̂ ≈ 0.70 = near-critical zone; AR(1) 0.20 maps to n̂ 0.65–0.75 |
| LOW threshold | −0.10 → −0.08 | Symmetric recalibration for subcritical capture |
| Persistence gate | none → 3-bar confirmation | Reduces single-bar spike false signals; matches axes 35/36 pattern |
| ADX gate | none → ADX_4h ∈ [20, 35] | Axis 38 only informative in transition regimes; deactivate when trend trivially confirmed (>35) or ranging noise (<20) |
| MODE_B | none → Hawkes n̂ MLE via 5m intensity variance ratio | Higher fidelity; 144 observations per estimate vs 48 at 1h |

**New 5th anchor:** Bacry, Mastromatteo & Muzy (2015, MMiL 1:1550006) — validates AR(1) proxy scope to all modern electronic markets; justifies 48-bar minimum window.

**Scalars:** 1.06× trend (MODE_A) / 1.07× dual-confirm / 0.95× MR suppress. Hard axis-25 cascade veto formalised.

**Files written:**
- `knowledge/freqtrade/prims/naive/hawkes-reflexivity-regime.md` (historical)
- `knowledge/freqtrade/prims/intermediate/hawkes-reflexivity-regime.md`
- `knowledge/epistemic-index.md` — naive row marked SUPERSEDED, intermediate row added, bank state updated
- `knowledge/conditions-log.md` — conditions entry appended

**Prim bank after cycle 1:** freqtrade **39 naive** / **40 intermediate** (+1) / **43 sophisticated** (unchanged) — 38 regime axes (axis 38 proposed).
