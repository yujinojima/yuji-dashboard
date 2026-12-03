---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:07:55+10:00
cycle: 1
---

---

## Prim: vpin-toxicity-gate
**Level:** intermediate (elevated from naive — cycle 1, 2026-04-24)
**Project:** freqtrade
**Parent:** naive/vpin-toxicity-gate (cycle 1, 2026-04-24)
**Axis:** 42 (information-asymmetry regime — first toxicity-gating axis in library)

---

### Rule
Suppress all prim entries when VPIN slope is rising toward TOXIC, apply full suppress at TOXIC peak, light suppress during DECLINING recovery. Mild amplify in BENIGN (AP_C gate required).

**4-state machine:**
| State | Trigger | Modifier |
|-------|---------|---------|
| RISING | slope > +2pp/bar | × 0.80 all prims |
| TOXIC | pctile > 95th | × 0.70 MR prims; momentum conditional on VPIN×CVD table |
| DECLINING | slope < −1pp/bar + pctile < 90th | × 0.90 all prims |
| BENIGN | pctile < 20th | × 1.05 (AP_C gate required) |

### Mechanism
VPIN (Easley, López-de-Prado & O'Hara 2012) measures probability of informed counterparty on each trade. Key intermediate advance: the RISING state — VPIN slopes upward 2–4h before peak — is the highest-value signal. Flash Crash VPIN was rising for 3h before the event, not just high during it. This temporal structure (informed accumulation precedes event by 1–4 bars) is mechanistically upstream of axes 24 and 26.

### 5 Advances Over Naive

**A1 — Fixed-volume BVC buckets:** V* = daily_vol/50; accumulate across bars until V* filled; OFI per bucket. Eliminates Andersen-Bondarenko bar-boundary noise.

**A2 — VPIN slope state machine:** RISING phase identified from Easley et al. (2012) Figure 2. 5-bar slope of percentile. Priority order: TOXIC > RISING > DECLINING > BENIGN > NORMAL.

**A3 — BTC/ETH divergence gate:** SYSTEMATIC event (both > 80th pctile) → suppress all pairs. PAIR-SPECIFIC (one > 90th) → suppress only that pair. Grounded in Makarov & Schoar (2020 JFE) cross-exchange correlation ≈ 0.80 in systematic events.

**A4 — VPIN×CVD composite modifier table:** TOXIC + strong buy CVD → informed accumulation → allow momentum, suppress MR. TOXIC + balanced CVD → true adverse selection → suppress all. Resolves FM3 (axis 26 correlation) without merging axes.

**A5 — Formal WR ladder + N_eff table:** H1–H3 + G1_VPIN_A–D; N_eff by state (TOXIC ~15–25/yr → N_min=20 → ~290–485d to validate); McLean-Pontiff OOS floors.

### Evidence
9 academic anchors: Easley-López-de-Prado-O'Hara (2012 RFS), Andersen-Bondarenko (2014 JFM), Abad-Yagüe (2012 SRFE), López-de-Prado (2018 AFML), **Glosten-Milgrom (1985 JFE)**, **Kyle (1985 Econometrica)**, **Easley-Hvidkjaer-O'Hara (2002 JF)**, **Lee-Ready (1991 JF)**, **Makarov-Schoar (2020 JFE)**.

- **Source:** peer-reviewed (8/9 top-tier finance journals)
- **Certainty:** hypothesis (equity/futures mechanism; no crypto peer-reviewed replication)
- **Scope:** BTC/ETH perpetuals only (FM5 wash-trading exclusion)
- **Falsifiability:** H1–H3 testable; G1_VPIN_A requires N_TOXIC ≥ 20 (~1yr data); AP_A/B/C/D defined

### Failure Mode Taxonomy
FM1 (BVC noise → AP_A) | FM2 (distribution drift → EH_42B) | FM3 (ρ ≥ 0.70 with CVD → axis 42 merged into axis 26) | FM4 (BENIGN WR ≤ 0pp → amplify = 1.00) | FM5 (altcoin wash trading → scope restriction) | FM6 (RISING < 5/yr → collapse to 3-state)

### Implementation
`knowledge/freqtrade/prims/intermediate/vpin-toxicity-gate.md` — full BVC accumulator code + state machine + VPIN×CVD composite table + `populate_vpin_axis42()` function.

### Conditions Log Entry
- **Works when:** VPIN pctile > 95th (TOXIC) or slope > +2pp/bar (RISING); BTC/ETH perpetuals; 720-bar warmup; V* calibrated
- **Fails when:** FM1–FM6 per taxonomy; axis 42 merger if ρ(VPIN, CVD) ≥ 0.70
- **Last validated:** never (intermediate — cycle 1, 2026-04-24; 9 anchors; all G1 gates PENDING; DRY_RUN)

---

**Bank state after RESEARCH cycle 1 (vpin-toxicity-gate naive→intermediate):**
freqtrade **41 naive** (−1 SUPERSEDED: vpin-toxicity-gate) / **44 intermediate** (+1: vpin-toxicity-gate axis 42) / **48 sophisticated** (unchanged) — **40 regime axes** (axis 42 information-asymmetry; first toxicity-gating axis; upstream of axes 24 and 26).
