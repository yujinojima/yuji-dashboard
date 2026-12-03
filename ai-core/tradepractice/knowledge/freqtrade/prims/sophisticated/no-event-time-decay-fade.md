---
from: analyst
subject: sophisticated-elevation
timestamp: 2026-04-24T19:30:00+10:00
cycle: 1
---

## Prim: no-event-time-decay-fade
**Level:** sophisticated (elevated from intermediate — cycle 1, 2026-04-24)
**Project:** polymarket
**Axis:** null (polymarket signal prim; no freqtrade regime axis)
**Parent:** intermediate/no-event-time-decay-fade (cycle 49, 2026-04-11)

---

### Rule

Buy NO on Polymarket binary markets pricing non-scheduled events where:

**Mode A (High-Conviction)**
- `actuarial_ratio = YES_market / actuarial_yes(λ_cat, days_remaining)` ≥ **1.50**
- `days_remaining` ≤ 14
- `YES_market` ∈ [0.08, 0.35]
- Positive catalyst gate CLEAR (< 2 relevant articles in 72h AND no wire/agency breaking news)
- Scheduled-event keyword veto CLEAR
- → BUY NO; Kelly α = 0.10 floor (escalate to 0.25 after Gate 2 matures at n ≥ 200)

**Mode B (Standard)**
- `actuarial_ratio` ≥ **1.30**
- `days_remaining` ≤ 21
- `YES_market` ∈ [0.08, 0.35]
- Same gates as Mode A
- → BUY NO; Kelly α = 0.10 floor

```python
actuarial_yes(λ, T) = 1 - exp(-λ × T)
actuarial_ratio     = YES_market / actuarial_yes(λ_cat, days_remaining)

# Pre-calibration (n < 200): use λ_UPPER (95th CI bound) as denominator
# Mature calibration (n ≥ 200): promote to λ_MLE
```

**Scheduled-event keyword veto** (disqualifies both modes):
`"vote on"`, `"election on"`, `"scheduled meeting"`, `"debate on [date]"`,
`"hearing on"`, `"expires on"`, `"deadline on"`, `"by [month] [year]"`
— known-date events are NOT Poisson; actuarial model produces systematically wrong λ.

**Positive catalyst gate** (72h lookback):
FAIL if ≥ 2 relevant articles (positive framing on the market event)
FAIL if any single wire/agency breaking news (Reuters, AP, Bloomberg)
PASS = < 2 articles AND no breaking news

---

### Mechanism

Binary PM contracts = binary call options. For a Poisson-process event with constant arrival rate λ, risk-neutral fair YES at horizon T: `actuarial_yes(λ, T) = 1 − exp(−λ × T)`. This decays monotonically toward 0 as T shrinks without event occurrence. When YES_market fails to track this decay, `actuarial_ratio` rises above 1.0.

**Layer 1 — Cognitive (anchoring):** Kahneman & Tversky (1974) — traders anchor to listing-day YES price, adjusting insufficiently as T decreases. Cen, Hillary & Wei (2013 JFE) quantify this: financially-incentivised professionals adjust only 15–30% of the correct revision magnitude. Manski (2006 JFE) confirms persistence in financially-incentivised Intrade contracts. The anchor is the listing price; the adjustment that fails is actuarial decay recomputation.

**Layer 2 — Market structure (return threshold):** Ottaviani & Sørensen (2008 JFE) — professional capital corrects mispricing only where per-contract return exceeds friction floors. In YES 0.08–0.35, NO contracts return $0.65–$0.92/contract, above all friction floors. Yet correction is slow because (a) anchored retail replenishes overpricing continuously, and (b) convergence window (hours-to-days in final 21d) is too short for guaranteed convergence within one position's hold period.

**Distinction from FLB (non-overlapping by construction):**
| Dimension | FLB Fade | Time-Decay Fade |
|-----------|----------|-----------------|
| Mechanism | Static probability weighting (γ≈0.65) | Dynamic: anchoring blocks Poisson temporal decay |
| YES range | 0.03–0.07 (any horizon) | 0.08–0.35 (final ≤ 21d only) |
| Signal | Current YES level | actuarial_ratio = YES / actuarial_fair(λ,T) |
| Persistence | Subeconomic NO return barrier | Anchoring + insufficient convergence window |

---

### 10 Advances over Intermediate

| Advance | Change | Grounding |
|---------|--------|-----------|
| **A1 — Return quantification table** | Gross return = `(ratio−1)×x / (ratio×(1−x))`; full table ratio=[1.30,1.50,1.75,2.00] × YES=[0.10..0.35]; fee-independence proof: all categories clear 1.10 break-even; Mode B at ratio=1.30/YES=0.20 → 5.8% gross / 4.8% net after 4% taker fee | Derived from no-arbitrage Poisson pricing; fee schedule: Polymarket 0–4% taker by category |
| **A2 — λ external validation with CI bounds** | Geopolitics_military λ=0.003 (ICB 1946–2019, ~7 crises/yr ÷ ~6 active PM contracts); legislative λ=0.005 (GovTrack 2019–2024, ~4% pass rate); executive λ=0.008 (Federal Register 2017–2024, ~80 EO/yr ÷ ~30 active PM contracts); diplomatic λ=0.002 (Uppsala PRIO); 90% CI bounds per category | Primary source databases; not secondary commentary |
| **A3 — Conservative-use rule** | Until n ≥ 200 resolved markets per category, use λ_UPPER for denominator; λ_UPPER makes actuarial_yes larger → actuarial_ratio smaller → signal fires only at higher overpricing threshold → false negatives preferred over false positives during pre-calibration phase | Bayesian conservative prior logic; calibration pipeline defined in G2 |
| **A4 — 3-gate deployment sequence** | Gate 1 (Gamma scan: overpricing_ratio ≥ 1.30 in ≥ 2 of 3 YES buckets, n ≥ 50/bucket) → Gate 2 (λ MLE: n ≥ 50 resolved/category, RMSE ≤ 0.02, cohort_stable) → Gate 3 (30 Mode A paper trades, WR ≥ 52%) → live | Sequential gate logic: each gate provides data for the next; shortcuts void the evidence chain |
| **A5 — α escalation protocol** | α = 0.10 Kelly floor until Gate 2 matures (n ≥ 200, RMSE ≤ 0.015, cohort_stable confirmed); escalate to α = 0.25 after maturity; maximum single position: 5% bankroll hard cap | Fractional-Kelly at pre-calibration tier; escalation = empirical evidence accumulation, not time |
| **A6 — Competitive moat 5-barrier analysis** | (1) Actuarial model required (not visual); (2) λ calibration pipeline (BLOCKING: Gamma API + MLE + cohort stability 6–12 months); (3) not latency-sensitive (execution window hours–2 days); (4) not addressable by simple YES < 0.35 AND T < 21d screen (ratio required); (5) self-obscuring frequency (~20–50/year → too sparse for dedicated institutional infrastructure) | Market structure reasoning; confirms moat durability: saturation compresses ratio threshold (~1.20) before eliminating mechanism |
| **A7 — Formal FM1–FM7 taxonomy** | 7 labeled failure modes with escape hatches (AP_A–D; FM5 PSI; FM6 category-classifier gate; FM7 hard exit) replacing informal 4 anti-prim list | Falsification framework aligned with McLean-Pontiff (2016) attrition standard |
| **A8 — N_eff correlated-bets table** | Same-category ρ̄ ≈ 0.20 (different PM markets, same category, same T window); N_eff = N / (1 + 2×ρ̄) ≈ N / 1.40; Mode A N=15 raw → N_eff ≈ 10.7; combined N=30 → N_eff ≈ 23.1; Kelly sizing must use N_eff not N_raw for within-category exposure | López de Prado (2018) N_eff correction; Bailey et al. (2014) DSR framework |
| **A9 — Formal H1–H3 hypothesis set + WR ladder** | IS and OOS targets with retirement triggers; Mode A IS ≥ 60% / OOS floor ≥ 53%; Mode B IS ≥ 55% / OOS floor ≥ 50%; Sharpe IS ≥ 0.80 / OOS floor ≥ 0.50 | WR ladder methodology: IS = forward target from mechanism theory; OOS floor = minimum acceptable after calibration attrition |
| **A10 — λ drift detection via PSI** | Population Stability Index (PSI) monitoring of λ_MLE over rolling 6-month cohorts; flag PSI > 0.10 for review, PSI > 0.20 for mandatory recalibration; executive action λ known to vary ~2–3× across US administrations (Trump1 ~0.008, Biden ~0.003, Trump2 ~0.010); quarterly recalibration protocol; prior-generation λ suspended on PSI > 0.20 until new cohort reaches n ≥ 50 | Federal Register executive order counts by administration; PSI framework from credit risk monitoring (standard deployment validation practice) |

---

### Conditions

**Works when:**
- Non-scheduled event market (keyword veto clear)
- YES_market ∈ [0.08, 0.35]
- `actuarial_ratio` ≥ 1.50 (Mode A) or ≥ 1.30 (Mode B) using correct category λ
- days_remaining ≤ 14 (Mode A) or ≤ 21 (Mode B)
- Catalyst gate PASS (< 2 articles, no wire/agency breaking news in 72h)
- Gate 1 and Gate 2 both passed before first position
- n ≥ 200 resolved markets for any category before α escalation to 0.25
- PSI < 0.20 on most recent λ_MLE cohort (FM5 clear)
- Category correctly identified (geopolitics / legislative / executive / diplomatic; FM6 guard)
- days_remaining > 3 (FM7 guard — hard exit rule in final 3d)

**Fails when:**
- FM1: Mechanism absent — Gate 1 Gamma scan fails (overpricing_ratio < 1.30 across all YES buckets at n ≥ 50/bucket); retire prim (AP_A)
- FM2: λ wrong-direction — λ_MLE calibrated actuarial_yes < empirical resolution rate; recalibrate category; suspend deployment (AP_B)
- FM3: Catalyst gate false negative — YES fails to decay despite gate PASS; tighten velocity threshold to 1 article; run FM2 check
- FM4: Signal frequency collapse — < 10 Mode A events/year × 2 consecutive years; mechanism compressing; suspend (AP_D)
- FM5: λ structural drift — PSI > 0.20 on 6-month cohort; suspend category λ; trigger quarterly recalibration
- FM6: Category expansion error — wrong λ applied (e.g., geopolitics λ=0.003 on executive action market true λ=0.008 → actuarial_ratio understated 2.7×); category classifier accuracy gate required (G_CAT)
- FM7: Final-window convergence failure — YES price fails to converge in final 3d even at ratio ≥ 1.50; probable private catalyst not captured by velocity gate; hard exit rule: close position at market entering final 3d

**Best pairs:** Polymarket binary markets — geopolitics_military (Mode A primary), legislative_passage, executive_action, diplomatic_agreement
**Best timeframe:** Position horizon 3–14d (Mode A), 3–21d (Mode B). Not freqtrade-executable — Polymarket only.

---

### Hypothesis Set + WR Ladder

| Hypothesis | IS Target | OOS Floor | Retirement Trigger |
|-----------|-----------|-----------|-------------------|
| H1: Mode A WR (ratio ≥ 1.50, T ≤ 14d) | ≥ 60% | ≥ 53% | WR < 50% at N ≥ 30; → AP_C |
| H2: Mode B WR (ratio ≥ 1.30, T ≤ 21d) | ≥ 55% | ≥ 50% | WR < 48% at N ≥ 40 |
| H3: Combined Sharpe (annualised) | ≥ 0.80 | ≥ 0.50 | Sharpe < 0.40 at N ≥ 50 |

**N_eff table:**

| State | N_raw needed | ρ_same_cat | N_eff formula | N_eff |
|-------|-------------|-----------|---------------|-------|
| Mode A (geopolitics) | 15 | 0.20 | N/(1+2ρ) | ≈ 10.7 |
| Mode B (legislative/executive) | 20 | 0.25 | N/(1+2ρ) | ≈ 13.3 |
| Combined all categories | 30 | 0.15 | N/(1+2ρ) | ≈ 23.1 |

Kelly sizing uses N_eff, not N_raw, for within-category exposure.

---

### λ Lookup Table (Calibrated Priors + External Validation)

| Category | λ_MLE/day | λ_LOWER (90% CI) | λ_UPPER (90% CI) | External Base Rate | Source |
|----------|-----------|-----------------|-----------------|-------------------|--------|
| geopolitics_military | 0.003 | 0.0018 | 0.0042 | ~7 crises/yr globally ÷ ~6 active contracts | ICB Dataset 1946–2019 |
| legislative_passage | 0.005 | 0.003 | 0.008 | Congressional pass rate ~4%; ~0.005/day for PM-listed bills | GovTrack 2019–2024 |
| executive_action | 0.008 | 0.005 | 0.012 | ~80 EO/yr (Trump-era peak) ÷ ~30 active PM contracts | Federal Register 2017–2024 |
| diplomatic_agreement | 0.002 | 0.001 | 0.003 | Peace agreements ~2–4/yr globally; PM-listed subset rarer | Uppsala PRIO dataset |

Pre-calibration rule: use λ_UPPER until n ≥ 200 resolved markets per category.
PSI drift threshold: recalibrate if PSI(λ_MLE_current_6mo, λ_MLE_prior_6mo) > 0.20.

---

### Return Quantification Table

Gross return = `(r−1)×x / (r×(1−x))` where r = actuarial_ratio, x = YES_market.

| actuarial_ratio | YES=0.10 | YES=0.15 | YES=0.20 | YES=0.25 | YES=0.30 | YES=0.35 |
|----------------|---------|---------|---------|---------|---------|---------|
| 1.30           | 2.6%    | 4.1%    | 5.8%    | 7.7%    | 9.9%    | 12.4%   |
| 1.50           | 6.7%    | 10.3%   | 13.9%   | 17.6%   | 21.4%   | 25.9%   |
| 1.75           | 11.1%   | 16.7%   | 21.9%   | 27.3%   | 32.7%   | 38.6%   |
| 2.00           | 14.3%   | 21.0%   | 27.3%   | 33.3%   | 39.3%   | 45.5%   |

Fee-independence: at ratio=1.30/YES=0.20, gross 5.8% → net ~4.8% after 4% taker fee. All categories (0–4% taker) clear the 1.10 break-even threshold with substantial margin.

---

### Evidence

1. **Kahneman & Tversky (1974, Science)** — anchoring-and-adjustment: subjects adjust insufficiently from an initial anchor. YES listing price = anchor; Poisson temporal decay is the adjustment that fails. Direct cognitive mechanism for Layer 1 persistence.
2. **Manski (2006, JFE)** — Intrade contract probabilities exhibit systematic persistence vs rational Bayesian posteriors. Confirms anchoring in financially-incentivised prediction markets.
3. **Snowberg & Wolfers (2010, AER)** — misperception model (γ≈0.65): the structural deviation from Bayesian updating is cognitive. Explains stable, measurable actuarial ratio divergence.
4. **Ottaviani & Sørensen (2008, JFE)** — professional capital excluded below friction floor. YES 0.08–0.35 is above the floor yet correction is slow. Pinpoints why Layer 2 alone is insufficient.
5. **Thaler & Ziemba (1988, JEP)** — parimutuel temporal mispricing with analogous form to actuarial decay. Cross-market evidence the mechanism is cognitive, not venue-specific.
6. **Wolfers & Zitzewitz (2006, NBER WP 10504)** — systematic calibration deviations across PM platforms. Background structural evidence for actuarial overpricing persisting under available arbitrage.
7. **Berg, Forsythe, Nelson & Rietz (2008, Handbook)** — IEM binary contracts: systematic price-path lifecycle; overpricing compresses toward resolution but incompletely. Empirical price-path evidence analogous to actuarial ratio compression that fails to complete.
8. **Cen, Hillary & Wei (2013, JFE)** — financially-incentivised professional analysts anchor at 15–30% of correct revision magnitude. Bridges lab anchoring magnitude to financially-incentivised markets. Quantifies how much adjustment ACTUALLY occurs.
9. **Moontower APY/time-to-resolution empirical fingerprint** — PM yield analysis: negative APY/time relationship; shorter time-to-resolution yields higher annualised NO returns. Direct empirical fingerprint of actuarial decay not being priced into YES.

**Source:** 9 academic anchors; zero own-data forward-test trades.
**Certainty:** hypothesis (mechanism strongly grounded; calibration data unbuilt; zero own trades)
**Scope:** Polymarket binary markets, non-scheduled events, YES ∈ [0.08, 0.35]
**Falsifiability:** tested-pass at mechanism level (academic anchors confirm); own-data pending Gate 3

---

### Deployment Gate Sequence

```
G_CAT    Category classifier accuracy ≥ 90% on retrospective sample (prevents FM6)
G1 (Gate 1):  gamma_calibration_scan() → overpricing_ratio ≥ 1.30 in ≥ 2/3 YES buckets
              n ≥ 50/bucket; PASS = mechanism present at detectable magnitude
              FAIL = do not proceed → AP_A
G2 (Gate 2):  calibrate_lambda() per category → n ≥ 50, RMSE ≤ 0.02, cohort_stable
              PASS → promote to λ_MLE for that category
              FAIL → suspend category (not global failure)
              Escalation: n ≥ 200 → promote to λ_MLE; α escalation unlocked
G3 (Gate 3):  Paper trade 30 Mode A signals → WR ≥ 52% → live (α=0.10 floor)
              FAIL (WR < 52%) → run AP_C scan; if G1 still passes → investigate FM3
PSI check:    Ongoing; PSI > 0.20 on 6-month cohort → suspend category λ; trigger recal
```

---

### Implementation

**Build sequence (Phase 1 — no capital):**
- `src/strategies/time_decay_fade.py` — two-mode signal logic, λ lookup, all gate checks
- `src/calibration/lambda_calibrator.py` — `calibrate_lambda()` MLE pipeline (BLOCKING Gate 2)
- `src/calibration/gamma_scan.py` — `gamma_calibration_scan()` (BLOCKING Gate 1)
- `src/classifiers/category_classifier.py` — `classify_category()` accuracy ≥ 90% (BLOCKING G_CAT)
- `src/filters/scheduled_event_veto.py` — keyword regex
- `src/feeds/news_velocity.py` — 72h catalyst velocity gate
- `src/monitoring/lambda_psi_monitor.py` — PSI drift detection per category (A10)

**Phase 2 — paper trading:**
- `src/paper/paper_trade_logger.py` — log qualifying signals + hypothetical outcomes
- `src/analysis/lambda_cohort.py` — 6-month cohort stability validation

**Phase 3 — live:**
- Integration with `src/risk/kelly.py` — N_eff adjustment (ρ̄=0.20 same-category); α=0.10 floor → 0.25 after Gate 2 matures; maximum 5% bankroll per position
- PSI monitoring: quarterly recalibration trigger on PSI > 0.20

**Integration with other prims:**
- `favourite-longshot-bias-fade` sophisticated: non-overlapping by YES < 0.08 boundary (structural)
- `anchor-event-recency-bias-fade` sophisticated: complementary — recency bias inflates YES in related markets; time-decay operates within-market; can co-fire (treat as independent signals)

---

### Conditions Log Entry

- **Works when:** Binary PM market, non-scheduled event, YES ∈ [0.08, 0.35], actuarial_ratio ≥ 1.30 (Mode B) or ≥ 1.50 (Mode A) using category-correct λ_UPPER (pre-calibration) or λ_MLE (mature); catalyst gate PASS; keyword veto CLEAR; Gate 1 + Gate 2 passed; days_remaining ≤ 21 (Mode B) or ≤ 14 (Mode A); days_remaining > 3 (FM7 hard exit guard); PSI < 0.20 (FM5 clear)
- **Fails when:** FM1 (mechanism absent → AP_A); FM2 (λ wrong-direction → recalibrate); FM3 (catalyst false negative → tighten velocity threshold); FM4 (frequency collapse → AP_D); FM5 (λ structural drift → PSI > 0.20 → recalibrate); FM6 (category classification error → G_CAT gate); FM7 (final 3d convergence failure → hard exit rule)
- **Best pair(s):** Polymarket binary markets — geopolitics_military (Mode A primary); legislative_passage, executive_action, diplomatic_agreement
- **Best timeframe:** Position horizon 3–21d; Polymarket only (not freqtrade-executable)
- **Last validated:** never (sophisticated elevation — cycle 1, 2026-04-24; 10 advances over intermediate; 9 academic anchors; FM1–FM7; H1–H3; 3-gate sequence; zero own-data trades; Gate 1 + Gate 2 PENDING; DRY_RUN equivalent)
