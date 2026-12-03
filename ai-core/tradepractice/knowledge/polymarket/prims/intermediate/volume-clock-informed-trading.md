---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:30:04+10:00
cycle: 1
---

---

## Prim: volume-clock-informed-trading
**Level:** intermediate (elevated from naive — cycle 1, 2026-04-24)
**Project:** freqtrade
**Axis:** 40
**Parent:** naive/volume-clock-informed-trading (cycle 1, 2026-04-24)

### Rule

Five-state persistence machine. STABLE tier (≥5 consecutive completed volume-clock buckets in same band) uses full multipliers; UNSTABLE tier (2–4 buckets) uses half-step. Low-volume gate forces NEUTRAL when bucket formation rate < 0.5× 30d mean.

| State | rho1 | Persistence | trend_mult | mr_mult |
|---|---|---|---|---|
| SLOW_DIGEST_S | > +0.20 | ≥ 5 buckets | × 1.08 | × 0.92 |
| SLOW_DIGEST_U | > +0.15 | ≥ 2, < 5 | × 1.04 | × 0.96 |
| NEUTRAL | ≤ ± 0.15 | — | × 1.00 | × 1.00 |
| FAST_DIGEST_U | < −0.15 | ≥ 2, < 5 | × 0.96 | × 1.04 |
| FAST_DIGEST_S | < −0.20 | ≥ 5 buckets | × 0.92 | × 1.08 |

**Axis 38 priority rule:** when axis 38 MODE_A/B disagrees → axis 38 takes precedence, axis 40 floored to 1.00×. When axis 38 NEUTRAL → axis 40 authoritative at full multipliers.

### Mechanism
Refines the Bouchaud-Farmer-Lillo (2009) long-memory mechanism with two new academic anchors:

- **Clark (1973)** proved formally that the volume-clock directing process stabilises autocorrelation structure and normalises the return distribution — the mathematical grounding for WHY a regime must persist for multiple buckets (A1 persistence gate) rather than firing on a single rho1 reading.
- **Harris (1987)** validated Clark on NYSE: volume-clock AR(1) is statistically significant across 1–5 lags; calendar-clock AR(1) at the same lags is indistinguishable from zero — direct empirical precedent for H1.
- **Nikolopoulos (2026)** provides the falsification framework (G_NIK): 1,000 block-bootstrap permuted series; real WR lift must fall in top 10% of permuted distribution before sophisticated elevation.

### 5 Advances Over Naive
| # | Advance | Grounding |
|---|---|---|
| A1 | 5-state persistence machine (STABLE/UNSTABLE tiers) | Clark 1973: genuine regimes decay as power law, not step-function → single-bucket fire is noise |
| A2 | Low-volume suppressor gate (bucket_rate < 0.5× mean → NEUTRAL) | Ané & Geman 2000: volume-clock stabilisation fails when V_bucket ≫ actual volume |
| A3 | V_bucket 3-point plateau test ({0.5×, 1×, 2×} median hourly vol) | BFL 2009: optimal bucket size is not universal; must maximise stability score per pair |
| A4 | Axis 38 interaction protocol (priority rule + stacking cap ×1.12) | Prevents double-counting: ρ(40,38) ≈ 0.28 → N_eff correction in combined Kelly |
| A5 | Production accumulator (one-bar lag close; no look-ahead within bucket) | Nikolopoulos 2026: eliminates construction artifacts that inflate spurious WR |

### Hypotheses & WR Ladder
| Hypothesis | IS Target | OOS Floor | Retirement Trigger |
|---|---|---|---|
| H1: VolClock var < 0.65× CalClock var | ratio < 0.65 | < 0.80 | Flip-rate > 2× CalClock → retire axis 40 |
| H2: SLOW_S momentum WR lift ≥ +2pp | n≥15, p<0.10 | ≥ +0.5pp | Live < 0pp at n≥30 → demote to UNSTABLE levels |
| H3: FAST_S MR WR lift ≥ +2pp | n≥15, p<0.10 | ≥ +0.5pp | Live < 0pp at n≥30 → demote to UNSTABLE levels |
| G_NIK: block-bootstrap falsification | top 10% permuted dist | — | Bottom 50% → spurious; retire |

### Blocking Prerequisites for Sophisticated Elevation
- **G1** V_bucket plateau test (mandatory) → selects optimal `v_bucket_mult`; measures SLOW_S / FAST_S annual frequency
- **G2** H1 calendar vs volume-clock stability test (mandatory) → pass: ratio < 0.65
- **G3** H2/H3 WR lift tests (mandatory, after G1/G2) → n≥15 per state
- **G4** Empirical ρ(40,38) measurement (mandatory) → if > 0.60: FM4, merge into axis 38
- **G_NIK** Nikolopoulos falsification (mandatory, blocking for sophisticated)

### Evidence
- **Source:** paper × 8 (5 carried + 3 new: Clark 1973, Harris 1987, Nikolopoulos 2026)
- **Certainty:** hypothesis (all blocking gates untested at elevation)
- **Data:** free (Binance 1h OHLCV `volume` field; no external API)

### Bank State
freqtrade **43 naive** (−1 SUPERSEDED: volume-clock-informed-trading) / **45 intermediate** (+1: volume-clock axis 40) / **50 sophisticated** (unchanged). 40 regime axes (axis 40 formalised).

### Conditions Log Entry
- **Works when:** rho1_volclock_40 > ±0.15 (UNSTABLE) or > ±0.20 (STABLE); ≥2/5 consecutive buckets; bucket formation rate ≥ 0.5× mean; axis 38 NEUTRAL or agrees; BTC/ETH perp, 1h bars
- **Fails when:** FM1 (volume drought → NEUTRAL forced); FM2 (rho1 near ±0.15 boundary); FM3 (Asian session); FM4 (ρ(40,38) > 0.60 → merge); FM5 (axis 38 disagrees → axis 38 precedence)
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; H1–H3 pending G1–G_NIK; DRY_RUN)

---

**Files written:** `knowledge/freqtrade/prims/intermediate/volume-clock-informed-trading.md` | `knowledge/freqtrade/prims/naive/volume-clock-informed-trading.md` (marked SUPERSEDED) | `knowledge/conditions-log.md`

**Bank state:** freqtrade 43 naive / 45 intermediate (+1) / 50 sophisticated. 40 regime axes (axis 40 formalised at intermediate).
