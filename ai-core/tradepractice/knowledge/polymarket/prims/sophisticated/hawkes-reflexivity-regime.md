---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T18:39:34+10:00
cycle: 1
---

---

## Prim: hawkes-reflexivity-regime
**Level:** sophisticated (elevated from intermediate — cycle 1, 2026-04-24)
**Project:** freqtrade
**Axis:** 38
**Parent:** intermediate/hawkes-reflexivity-regime (cycle 1, 2026-04-24)

### Rule
`ar1_48h_38 > +0.20` for ≥ 3 bars + ADX_4h ∈ [20,35] → **HIGH-REFLEXIVITY**: trend ×1.06, dual-confirm ×1.07, MR ×0.95; decay τ_half=24h.
`ar1_48h_38 < −0.08` for ≥ 3 bars → **LOW-REFLEXIVITY**: MR ×1.04; decay τ_half=24h.
NEUTRAL calendar-band → **MODE_C**: volume-clock AR(1) on 50 BFL-buckets → trend ×1.05 (HIGH) or MR ×1.04 (LOW); decay τ_half=12h.
Axis 25 active → hard veto 1.00×.

### 5 Advances Over Intermediate

| # | Advance | Grounding |
|---|---------|-----------|
| 1 | **Exponential decay τ_half=24h** | Bacry-Muzy (2015): branching ratio varies continuously; stale HIGH from 47h = zero predictive value |
| 2 | **Volume-clock MODE_C** | BFL (2009) order-flow power-law autocorrelation cleaner on volume-time; Ané-Geman (2000) volume-clock normalises returns; resolves ~40% NEUTRAL-band bars |
| 3 | **FM1–FM5 taxonomy + EH_38A/B** | FM1 thin-vol distortion → EH_38A volume-clock override; FM2 news-spike inflation → EH_38B decay reset; FM3 ADX boundary; FM4 MODE_B data quality; FM5 altcoin contamination |
| 4 | **H1–H3 + WR ladder** | IS Sharpe delta ≥ +0.25 vs no-modifier; OOS floor ≥ +0.10 (McLean-Pontiff 2016); AP_38A–C retirement triggers |
| 5 | **6-cell CPCV+DSR + N_eff table** | Bailey et al. (2014) DSR ≥ 0.50; ρ(38,36)=0.30 co-fire max(α); axis 25 hard veto |

### Academic Anchors (8 total, +3 over intermediate)
- Hawkes (1971 Biometrika) — foundational
- Filimonov & Sornette (2012 QF) — n̂ threshold calibration; 3× cascade prob at n̂>0.70
- Hardiman, Bercot & Bouchaud (2013 EPJB) — empirical near-criticality
- Bacry & Muzy (2014 MML) — AR(1) as branching ratio proxy
- Bacry, Mastromatteo & Muzy (2015 MMiL) — AR(1) scope to modern markets; 48-bar minimum
- **Bouchaud, Gefen, Potters & Wyart (2004 QF)** — power-law order-flow autocorrelation; grounds HIGH-REFLEXIVITY regime
- **Ané & Geman (2000 JoF)** — volume-clock normalises returns to Gaussian; MODE_C theoretical basis
- **Filimonov, Bicchetti, Maystre & Sornette (2014 JIMF)** — multi-asset endogeneity; cross-asset threshold generalisation

### Bank State After This Cycle
freqtrade **39 naive** / **41 intermediate** (hawkes marked SUPERSEDED) / **47 sophisticated** (+1: axis 38). **39 regime axes** (axis 38 now at sophisticated tier).

### Files Written
- `knowledge/freqtrade/prims/sophisticated/hawkes-reflexivity-regime.md` (288 lines)
- `knowledge/freqtrade/prims/intermediate/hawkes-reflexivity-regime.md` (marked SUPERSEDED)
- `knowledge/conditions-log.md` (sophisticated entry prepended; naive entry marked HISTORICAL)
- `knowledge/epistemic-index.md` (bank state updated)

### Deployment Gate Chain
`G_DATA_38B` (5m quality check) → `G1_38A` (HIGH WR delta ≥ +4pp IS) → `G1_38B` (LOW WR delta ≥ +3pp) → `G1_38C` (MODE_C WR delta ≥ +2pp) → `INDEP_38` (ρ(38,36) < 0.50 empirical) → `G2_38` (6-cell CPCV+DSR ≥ +0.25 Sharpe delta; DSR ≥ 0.50). No new external API required — existing OHLCV only.
