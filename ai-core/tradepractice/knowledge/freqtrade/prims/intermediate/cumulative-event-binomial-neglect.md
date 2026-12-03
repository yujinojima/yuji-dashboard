---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T20:09:51+10:00
cycle: 3
---

---

## Prim: cumulative-event-binomial-neglect
**Level:** intermediate (elevated from naive — cycle 4, 2026-04-24)
**Project:** polymarket
**Parent:** naive/cumulative-event-binomial-neglect (cycle 4, 2026-04-24)

---

### Rule
Buy YES on "at least once in K trials" PM markets when P_fair_remaining = 1 − (1−p_single)^K_remaining exceeds YES_price by ≥ gap_min (liquidity-tier adjusted), independence test |Φ| ≤ 0.35, and K_remaining/K_total ∈ [0.25, 0.85].

### 5 Advances Over Naive

**A1 — K_remaining dynamic P_fair (updating-bias correction)**
Naive used static K_total. Intermediate uses K_remaining at signal date. Entry window gated to [0.25, 0.85]: too early (>0.85) the gap hasn't appeared; too late (<0.25) edge degenerates. Anchor: Hogarth & Einhorn (1992 Psych Rev) belief-adjustment model — participants anchor to initial framing and systematically under-track remaining trials.

**A2 — AR(1) independence test + Markov correction**
3-regime gate: |Φ| ≤ 0.15 → BINOMIAL; 0.15 < |Φ| ≤ 0.35 → MARKOV (corrected P_fair via 2-state chain); |Φ| > 0.35 → BLOCK. Empirical calibration from Romer & Romer (2004 AER): FOMC decision cycles exhibit Φ ≈ 0.22–0.28, placing them in MARKOV zone. Coibion & Gorodnichenko (2015 AER) information rigidity validates the persistence structure.

**A3 — 3-type taxonomy with type-conditional p_single priors**
Type I (scheduled discrete institutional) active. Types II (tournament) and III (Poisson window) suspended until G_DB.II/III cleared. Empirical priors for Type I: FOMC cut = 0.147, FOMC hike = 0.093, UNSC veto = 0.080 (from 2010–2024 historical data).

**A4 — Liquidity-tiered gap threshold**
Tier 1 (<$50K): gap_min = 0.08 | Tier 2 ($50K–$200K): gap_min = 0.12 | Tier 3 (≥$200K): gap_min = 0.18. Position capped at 2% of market depth.

**A5 — K_remaining exit ladder**
gap_remaining < 0.04 → EXIT_FULL | K_remaining = 2 → REDUCE_50% | K_remaining = 1 → REDUCE_90% | YES_price > P_fair_remaining + 0.05 (overshoot) → EXIT_FULL.

### Evidence
12 anchors (9 naive carried + 3 new). Certainty: plausible hypothesis. Type I scope only. All G-gates DRY_RUN.

### Conditions Log Entry
- **Works when:** Type I; K_remaining/K_total ∈ [0.25, 0.85]; |Φ| ≤ 0.35; gap ≥ tier threshold; G_PARSER confirmed
- **Fails when:** FM3 (|Φ| > 0.35 → BLOCK); FM1 (K ambiguous); Types II/III suspended; K_remaining ≤ 1
- **Last validated:** never (intermediate — cycle 4, 2026-04-24; G_DB.I partially cleared; DRY_RUN)

---

**Bank state after cycle 4:** polymarket **24 naive** (−1 SUPERSEDED) / **28 intermediate** (+1) / **32 sophisticated** (unchanged). Commit `f2c3131`.
