---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T18:42:25+10:00
cycle: 1
---

All files are complete. Final output:

---

## Prim: hawkes-reflexivity-regime
**Level:** sophisticated (elevated from intermediate — cycle 1, 2026-04-24; RESEARCH additions cycle 1)
**Project:** freqtrade
**Axis:** 38
**Parent:** intermediate/hawkes-reflexivity-regime (cycle 1, 2026-04-24)

### Rule
When 48-bar **detrended** AR(1) of 1h signed returns > +0.20 for ≥3 consecutive bars AND ADX_4h ∈ [20,35] AND not in FM1–FM6 gates → **HIGH-REFLEXIVITY**: trend prims ×1.06 (single) / ×1.07 (MODE_C dual-confirm), MR prims ×0.95; decay τ_half=24h.
When detrended AR(1) < −0.08, same gates → **LOW-REFLEXIVITY**: MR prims ×1.04; decay τ_half=24h.
MODE_C (volume-clock AR(1)_50bucket): fires when MODE_A/B NEUTRAL or vol < P20 → trend ×1.05 / MR ×1.04.

### Mechanism
Hawkes (1971) branching ratio n̂ = fraction of activity that is endogenous (orders beget orders). AR(1) proxy: positive ≈ high n̂ → momentum; negative ≈ subcritical → mean-reversion. Detrend step (Hardiman & Bouchaud 2014 PRE) removes +0.10–0.15 upward bias from price drift. MODE_C (volume-clock, Bouchaud-Farmer-Lillo 2009) captures Hawkes structure in the NEUTRAL calendar band where thin-volume tick noise dominates.

### 7 Advances over Intermediate

| # | Advance | Grounding |
|---|---|---|
| 1 | Exponential modifier decay τ_half=24h, max 72h | Bacry-Muzy 2015: branching ratio varies continuously |
| 2 | Volume-clock MODE_C (50 vol-buckets) — fires in NEUTRAL calendar band | BFL 2009 + Ané-Geman 2000 JF |
| 3 | FM1–FM5 taxonomy + EH_38A (vol-clock override) + EH_38B (spike decay reset) | Formal falsification framework |
| 4 | H1–H3 hypothesis set + WR ladder IS Sharpe delta ≥ +0.25; OOS floor ≥ +0.10 | McLean-Pontiff 2016 JF |
| 5 | 6-cell CPCV+DSR + N_eff correction vs axis 36 (ρ≈0.30) | Bailey 2014 + López de Prado 2018 |
| **6** | **Detrend step (ret − rolling_mean(ret,48)) before AR(1)** | **Hardiman & Bouchaud (2014 PRE 90:062807)** |
| **7** | **FM6: 8h perp settlement blackout (60m pre + 30m post × 3 ticks/day)** | **Makarov & Schoar (2020 JFE 155:428)** |

### Evidence
10 academic anchors: Hawkes 1971 · Filimonov & Sornette 2012 QF · Hardiman-Bercot-Bouchaud 2013 EPJB · Bacry & Muzy 2014 · Bacry-Mastromatteo-Muzy 2015 MMiL · Bouchaud-Gefen-Potters-Wyart 2004 QF · Ané & Geman 2000 JF · Filimonov-Bicchetti-Maystre-Sornette 2014 JIMF · **Hardiman & Bouchaud 2014 PRE 90:062807** · **Makarov & Schoar 2020 JFE 155:428**

### Failure Modes
FM1–FM6 (thin-volume · news spike · ADX boundary · 5m data gap · altcoin ρ < 0.70 · **8h settlement blackout**). Axis-25 hard veto. Anti-prims AP_38A/B/C retire direction/mode if G1 WR deltas fail.

---

**Files written:**
- `knowledge/freqtrade/prims/sophisticated/hawkes-reflexivity-regime.md` — 7 advances, 10 anchors, FM1–FM6, detrend implementation
- `knowledge/freqtrade/prims/intermediate/hawkes-reflexivity-regime.md` — already marked SUPERSEDED
- `knowledge/conditions-log.md` — updated to reflect 7 advances + FM6 + 10 anchors
- `knowledge/epistemic-index.md` — bank state updated

**Bank state after RESEARCH cycle 1:** freqtrade **39 naive** / **41 intermediate** (hawkes marked SUPERSEDED) / **47 sophisticated** (+1: hawkes-reflexivity-regime axis 38). **39 regime axes** (axis 38 at sophisticated tier). Polymarket unchanged (29 sophisticated).

**2 advances over the existing sophisticated file written earlier in this session:** ADVANCE 6 (detrend step — removes FM-bias from trending-market AR(1), grounded in Hardiman & Bouchaud 2014 PRE — the only paper that explicitly quantifies the bias magnitude) + ADVANCE 7 (FM6 settlement blackout — ~19% of BTC perp bars affected; mechanism identical to the contamination already documented in axis 37, applied here as a suppressor not a signal).
