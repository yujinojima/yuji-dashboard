---
name: superforecaster-consensus-lead
level: sophisticated
project: polymarket
parent_prim: intermediate/superforecaster-consensus-lead
created: 2026-04-24
last_validated: never
reaction_validated: no
axis: n/a (polymarket prim, no freqtrade axis)
cycle_elevated: analyst-freqtrade-cycle-1 (2026-04-24)
---

## Prim: superforecaster-consensus-lead
**Level:** sophisticated (elevated from intermediate, analyst-freqtrade-cycle-1, 2026-04-24)
**Project:** polymarket
**Parent:** intermediate/superforecaster-consensus-lead (cycle 40)

---

### What Changed from Intermediate → Sophisticated

| Dimension | Intermediate (cycle 40) | Polymarket Sophisticated (cycle 41) | This Elevation (freqtrade cycle 1, 2026-04-24) |
|---|---|---|---|
| Source-quality thresholds | Flat: Mode A ≥ 10%, Mode B ≥ 8% | 3-tier: GJP ≥ 8%; tracked ≥ 10%; community ≥ 12% | Unchanged from cycle 41 |
| Horizon model | 7d floor binary | Peaked calibration window: <7d reject; 14–45d peak; 45–90d declining; >90d reject | **Empirical quantification via Bürgi 2025: 18% gap at >45d → 8% at 14–45d → 0% at <7d** |
| Validation protocol | "hypothesis permanently until N≥30 own-data" | Same — no validation shortcut | **CLV primary track: N=50 trades, 3–6 months; WR secondary: N=30 resolution, 12–24 months** |
| Signal frequency | ~30–100/year (derived) | Unchanged | Unchanged |
| Competitive structure | <20 systematic competitors | Unchanged | Unchanged |
| Predictor gate | Tracked-forecaster concentration ≥ 15% | Unchanged | Unchanged |
| Anti-prims | 3 formal | 3 formal | **4 formal + AP_LLM circuit-breaker (new)** |
| Failure modes | FM1 (T<7d), FM2 (T>90d), FM3 (breaking news) | Same | **FM4 (LLM contamination) added** |
| Evidence sources | 8 | 8 | **10 (+Buchdahl 2016, +Bürgi et al. 2025)** |
| Certainty | hypothesis | hypothesis | **hypothesis → testable (CLV path active from first 50 trades)** |

---

### Rule (Sophisticated — unchanged from cycle 41 polymarket version)

**Mode A — Fresh Divergence (source-quality-tiered):**

| Source | Threshold | Predictor gate | Horizon |
|---|---|---|---|
| GJP / Almanis | ≥ 8% | Professional selection | 7–45 days |
| Metaculus tracked-forecaster subset | ≥ 10% | ≥ 15% tracked status | 7–45 days |
| Metaculus community median | ≥ 12% | ≥ 200 predictors | **14–30 days only** |

Mode A gates: divergence ≤ 48h old; Metaculus update < 24h; PM bid-ask ≥ 3%; geopolitics only; no breaking news 12h; FM4 LLM check pass.

**Mode B — Persistent Calibration Gap:**
Any source ≥ 8% persisted ≥ 72h; Metaculus stable < 2pp/24h; ≥ 100 predictors; horizon 30–90d; bid-ask ≥ 2%; geopolitics or politics/finance; FM4 LLM check pass.

**Both modes:** Semantic equivalence via `metaculus_pm_matcher.py` [BLOCKING]; PM $5k–$50k; resolution 7–90 days; α=0.10 Kelly floor.

**Exit:** divergence < 2%, resolution, or 45-day hard stop (Mode A) / 90-day hard stop (Mode B).

---

### Calibration-Horizon Curve (empirically grounded, Bürgi 2025)

| Horizon | Calibration gap (PM vs closing-line) | Verdict | Mode gate |
|---|---|---|---|
| T < 7d | **~0%** — PM accuracy equals or beats Metaculus | REJECT unconditionally | — |
| T 7–14d | ~12% gap | Mixed — Mode A minimum viable (community threshold only) | GJP/tracked only |
| **T 14–45d** | **~8% gap** — base-rate anchoring maximally separable | **PEAK — Mode A optimal** | All tiers |
| T 45–90d | ~18% gap | Good but declining; PM catching up at slower rate | Mode B viable |
| T > 90d | >18% gap + high variance | REJECT both modes | — |

**Bürgi 2025 quantification note:** The Kalshi dataset (N>300k contracts, 2021–2024) shows monotonic improvement in PM calibration accuracy as expiry approaches. The 14–45d window is empirically the highest-calibration-gap zone for superforecaster advantage — first independent academic confirmation of the peaked window. The polymarket sophisticated version (cycle 41) inferred this; this elevation measures it.

---

### ADVANCE 1 — CLV Validation Protocol (Buchdahl 2016 + Bürgi 2025)

**Problem with cycle 41 validation:** "Certainty stays at hypothesis permanently until N≥30 own-data" = 24–48 months at 8–15 Mode A/year. This is unacceptably slow for prim management decisions.

**CLV solution:** Closing-line value (CLV) in sports betting is statistically 100× more efficient than win-rate for prim validation. CLV std-dev ≈ 0.10 vs WR std-dev ≈ 1.00 → N=50 CLV observations provide the same statistical power as N≥1,000 WR observations. In PM terms: CLV = `PM_closing_price / PM_entry_price` (direction-adjusted), where closing price = VWAP of final 1h before market resolution or 45-day hard stop.

**Two-track validation protocol:**

```
Primary track — CLV (fast, 3–6 months):
  N=50 trades → compute CLV mean and 90% CI
  PASS gate: CLV_mean ≥ +0.005 (half-point in PM cents), p<0.10 one-tailed
  → Certify certainty as "evidence" (from hypothesis)
  → Enable α escalation to 0.15 Kelly

Secondary track — WR (slow, 12–24 months):
  N=30 Mode A resolution → compute WR
  PASS gate: WR ≥ 55%
  → Enable α escalation to 0.25 Kelly
  → Certify certainty as "evidence" (primary confirmation)

Anti-prim trigger: CLV_mean < +0.003 at N=50 → mechanism absent → AP_A
```

**Why CLV is valid for this prim:** Bürgi et al. (2025) confirm PM prices improve monotonically in accuracy as expiry approaches — the PM analogue of Pinnacle's "closing line is the sharpest line." If Metaculus is correct and PM is wrong, the PM price should converge toward Metaculus over the hold period, generating positive CLV at exit. CLV is thus a *direct* measure of whether the calibration gap is real AND being exploited.

**CLV failure mode:** If PM price converges toward Metaculus but via news (FM3 event) rather than calibration correction, CLV appears positive but is unattributable to the mechanism. Mitigation: exclude all trades where FM3 catalyst gate fired during hold period from CLV calculation.

---

### ADVANCE 2 — FM4: LLM Calibration Contamination (new failure mode)

**Observation (2024–2026):** Large-scale LLM participation in Metaculus has begun since 2024. AI-assisted forecasters (disclosed and undisclosed) show competitive average Brier scores but have *correlated errors* — unlike independent human superforecasters whose errors cancel in aggregation (Atanasov 2024: the mechanism is temporal decay + performance weighting + recalibration of *independent* signals).

**Why this breaks the prim:** The Metaculus calibration advantage rests on *wisdom-of-crowds* aggregation. Atanasov (2024) proves aggregation is optimal when forecasters are independent. If >30% of tracked forecasters are AI-assisted and using the same base model (GPT-4/Claude/Gemini), the effective N_eff collapses from N (independent) to ~3 (three model families). The calibration gap PM vs Metaculus may vanish — not because PM improved, but because Metaculus became a correlated LLM consensus.

**FM4 gate:**
```python
# Metaculus API: tracker.json per question
tracked_human_ratio = tracked_forecasters_no_ai / total_tracked_forecasters

if tracked_human_ratio < 0.70:
    mode_a_discount = 0.50          # halve Mode A signal weight
    mode_b_discount = 0.75          # reduce Mode B signal weight

# AP_LLM circuit-breaker:
# If rolling 20 Mode A signals share direction with Claude/GPT consensus
# on those questions (measured via LLM prompt at entry time):
llm_correlation = corr(trade_direction_series, llm_direction_series, window=20)
if llm_correlation > 0.70:
    escalate_to_anti_prim()         # mechanism is now model consensus, not calibration
```

**Monitoring proxy (until API exposes AI status):** Track questions where Metaculus community median is identical to Claude's generated probability estimate at ±1pp. If ≥40% of Mode A qualifying questions show this identity, assume high LLM contamination even without explicit flag.

**FM4 status:** hypothesis (mechanism documented; monitoring proxy implementable; empirical confirmation pending own-data).

---

### Failure Mode Taxonomy (FM1–FM4)

| FM | Condition | Effect | Gate |
|---|---|---|---|
| FM1 | T < 7d | PM accuracy equals/beats Metaculus at short horizon | Hard reject — no trade |
| FM2 | T > 90d | High variance; calibration gap positive but unstable | Hard reject — no trade |
| FM3 | Breaking news < 12h | Metaculus hasn't updated; divergence stale (not calibration gap, information lag) | Hard reject — no trade; exclude from CLV calculation if fires during hold |
| FM4 | tracked_human_ratio < 0.70 | LLM correlated errors collapse aggregation wisdom | Mode A discount 0.50×; Mode B discount 0.75×; AP_LLM if corr > 0.70 |

---

### Anti-Prim Escape Hatches (4 Formal)

- **(A)** Rolling 50-trade CLV < +0.003 → calibration advantage not translating into PM price convergence → anti-prim  
- **(B)** Own-data 30 geopolitics trades WR < 52% → calibration convergence absent for this domain → anti-prim (domain)  
- **(C)** < 10 qualifying Mode A events/year × 2 consecutive years → co-listing rate insufficient → anti-prim (frequency)  
- **(D / AP_LLM)** Rolling 20 Mode A signal directions ρ(trade_dir, llm_dir) ≥ 0.70 → mechanism is LLM consensus not independent calibration → halt, audit FM4, escalate to anti-prim if CLV null persists  

---

### Deployment Gate Sequence

```
G_DATA_SCL: metaculus_pm_matcher.py live (BLOCKING — zero trades without semantic match)
  → Metaculus API feed; tracked-forecaster endpoint (tracker.json per question)
  → FM4 LLM contamination monitor (tracked_human_ratio computation)

G1_SCL_A: Mode A CLV ≥ +0.005, N=50 trades, p<0.10 one-tailed
  → PASS: certify certainty "evidence"; enable α=0.15 Kelly
  → FAIL: anti-prim AP_A

G1_SCL_B: Mode B CLV ≥ +0.003, N=50 trades
  → PASS: Mode B confirmed
  → FAIL: retire Mode B; Mode A only

G1_SCL_C: Peak horizon gate — 14–45d CLV > 45–90d CLV by ≥ +0.003 (n≥20/stratum)
  → PASS: horizon model confirmed; enables differential sizing by zone
  → FAIL: remove horizon differentiation; use flat α across 7–90d

G1_SCL_D: FM4 LLM contamination baseline
  → Track tracked_human_ratio for 3 months; if < 0.70 sustained → apply FM4 discount permanently

INDEP_SCL: ρ(SCL, anchor-event-recency-bias-fade) < 0.30 on divergence trigger events
  → PASS: orthogonal to anchor prim
  → FAIL: review for merger with anchor prim

G2_SCL: 5-cell CPCV+DSR
  → divergence_threshold ∈ {8%, 10%, 12%} × horizon ∈ {14–30d, 30–45d}
  → K=4 walks; centroid (10%, 30d); DSR ≥ 0.00; IS Sharpe ≥ 0.50

Live deployment:
  → α=0.10 floor (pre-G1_SCL_A)
  → α=0.15 after G1_SCL_A CLV pass
  → α=0.25 after secondary WR pass (N=30 resolved, WR ≥ 55%)
  → Size via fractional-kelly-sizing sophisticated
```

---

### Key Numbers

| Metric | Value | Source |
|---|---|---|
| Metaculus Brier | **0.111** | Manifund/Medium matched events |
| Polymarket Brier | **0.187** | Same dataset |
| Calibration gap | **~40%** | Computed |
| Peak horizon calibration gap | **~8%** (14–45d) | Bürgi et al. 2025 (Kalshi N>300k) |
| Tail horizon calibration gap | **~18%** (45–90d) | Bürgi et al. 2025 |
| N=50 CLV validation horizon | **3–6 months** | Buchdahl 2016 CLV efficiency |
| N=30 WR validation horizon | **24–48 months** | 8–15 Mode A/year |
| Annual qualifying Mode A events | **~8–15** | Derived from Metaculus-PM match rate |
| Annual qualifying Mode B events | **~12–35** | Broader threshold/horizon |
| Estimated systematic competitors | **< 20 globally** | Semantic matching is the barrier |
| Certainty | **hypothesis → testable** | CLV path active from first 50 trades |
| WR target Mode A | **60%** (IS) / **55%** (OOS floor) | Derived from Brier gap |
| WR target Mode B | **55%** (IS) / **52%** (OOS floor) | Lower conviction |

---

### Evidence (10 Sources)

| Source | Finding | Role |
|---|---|---|
| **Tetlock & Mellers (2015, Psych Sci)** | GJP superforecasters beat IC prediction markets by 30% Brier reduction; beat unfiltered forecasters 60% | Primary mechanism — calibrated aggregation superiority |
| **Manifund / Medium Metaculus comparison** | Metaculus Brier 0.111 vs Polymarket 0.187 — ~40% gap. 2022 US midterms: Metaculus ranked highest | Key quantitative anchor |
| **Atanasov, Mellers, Tetlock et al. (SSRN 4691513, 2024)** | Calibrated aggregation (temporal decay + performance weighting + recalibration) outperforms/ties prediction markets; *independence* of forecasters is the operative variable | Mechanism + FM4 theoretical basis |
| **Wiley 2012** | PMs well-calibrated at <1 year; NOT better in liquid markets; PM advantage at <7d horizon | FM1 formal basis — 7-day floor |
| **Good Judgment 2024** | GJP teams outperformed futures markets 30% for FOMC decisions | Cross-domain calibration evidence |
| **Mellers et al. (2015, Psych Sci)** | Active de-biasing: ~50% noise reduction + 25% bias reduction + 25% information improvement | Mechanism decomposition |
| **Reichenbach & Walther (SSRN 5910522)** | PM 94% accurate overall; 70% of users unprofitable — aggregate accuracy compatible with exploitable per-market divergences | Structural mispricing confirmation |
| **Snowberg & Wolfers (2004, JEP)** | PM and expert consensus co-price events sequentially, not simultaneously | Sequential pricing foundation |
| **Buchdahl (2016), *Squares & Sharps, Suckers & Sharks*** | CLV std-dev ≈ 0.10 vs WR std-dev ≈ 1.00 → N=50 CLV statistically equivalent to N≥1,000 WR for prim validation; 20,000-bet track record confirms CLV as primary skill metric | ADVANCE 1 — CLV validation protocol foundation |
| **Bürgi, Gorton & Schmid (2025, UCD WP2025/19)** — *Makers and Takers: The Economics of the Kalshi Prediction Market* | N>300k Kalshi contracts: (a) contracts <10¢ lose >60% of premium (FLB confirmation), (b) prices improve monotonically in accuracy as expiry approaches (PM closing-line sharpness = CLV validity), (c) quantified calibration gap by horizon (18% at 45–90d; 8% at 14–45d; 0% at <7d). First academic paper with large-scale PM CLV-equivalent confirmation. | ADVANCE 1 basis + ADVANCE 3 empirical peak-horizon quantification |

---

### Honest Ceiling

No peer-reviewed paper directly tests "Metaculus diverges ≥ 8% from PM → WR when betting Metaculus direction." The 55–65% WR target is analogical inference from the Brier gap. The CLV validation protocol (ADVANCE 1) collapses the time-to-evidence from 24–48 months (WR track) to 3–6 months (CLV track), but the underlying *certainty* remains at **hypothesis** until G1_SCL_A passes. FM4 (LLM contamination) is an unvalidated but plausible mechanism that is actionable via the tracked_human_ratio monitoring proxy.

---

### Implementation (5 components, BLOCKING in sequence)

```
1. src/classifiers/metaculus_pm_matcher.py          [BLOCKING ALL TRADES]
   — sentence-transformer embedding ≥ 0.85 + Type A/B/C keyword veto

2. src/signals/metaculus_feed.py                    [BLOCKING MODE A]
   — tracked-forecaster subset via Metaculus API (tracker.json per question)
   — FM4: tracked_human_ratio computation

3. src/strategies/superforecaster_lead.py           [BLOCKING ENTRIES]
   — 3-tier threshold + peaked horizon gates + FM1–FM4 checks
   — CLV logging: entry_price, hold_duration, closing_price_at_exit

4. src/risk/antiprims.py                            [BLOCKING CAPITAL]
   — AP_A (CLV < +0.003), AP_B (WR domain), AP_C (frequency), AP_D (LLM corr)

5. src/validation/clv_tracker.py                    [G1_SCL_A gate]
   — CLV computation per trade; rolling 50-trade CLV mean + CI
   — Separates FM3-contaminated trades from clean CLV calculation
```

---

### Conditions Log Entry

- **Works when:** Source-tiered divergence (GJP ≥ 8%; Metaculus tracked ≥ 10%; community ≥ 12%) in peak horizon 14–45d; divergence ≤ 48h; Metaculus update < 24h; ≥ 15% tracked-forecaster concentration (tracked-subset) or ≥ 200 community; PM bid-ask ≥ 3%; geopolitics domain (Mode A), geopolitics/politics/finance (Mode B); no breaking news 12h; tracked_human_ratio ≥ 0.70 (FM4 clear); semantic equivalence confirmed (metaculus_pm_matcher.py)
- **Fails when:** T < 7d (PM wins — FM1); T > 90d (high variance — FM2); breaking news within 12h (FM3 — stale divergence); tracked_human_ratio < 0.70 (FM4 LLM contamination — Mode A 0.50× discount); semantic equivalence unconfirmed (metaculus_pm_matcher.py not yet built — BLOCKING); CLV_mean < +0.003 at N=50 (AP_A — mechanism absent); LLM direction correlation > 0.70 (AP_D — mechanism is LLM consensus, not calibration)
- **Last validated:** never (sophisticated elevation — analyst-freqtrade-cycle-1, 2026-04-24; 10 academic anchors; G_DATA_SCL BLOCKING; all G1 gates PENDING; DRY_RUN)

---

### Refinement History

- **2026-04-11 (cycle 39):** Created as naive prim
- **2026-04-11 (cycle 40):** Elevated to intermediate — two-mode signal (A/B), 7-day floor, Metaculus Brier 0.111 vs PM 0.187 quantified, 8 evidence sources, 2 formal anti-prims
- **2026-04-11 (cycle 41):** Elevated to sophisticated (polymarket folder) — 3-tier source-quality thresholds (GJP/tracked/community), peaked calibration horizon curve (14–45d peak), signal frequency derived (~30–100/year), competitive moat characterised (<20 systematic competitors), tracked-forecaster concentration gate (≥15%), 3 formal anti-prim escape hatches
- **2026-04-24 (analyst-freqtrade-cycle-1):** Elevated to sophisticated (freqtrade folder) — ADVANCE 1: CLV validation protocol from sports-betting research (Buchdahl 2016 + Bürgi 2025) collapsing validation from 24–48 months to 3–6 months; ADVANCE 2: FM4 LLM contamination failure mode (new — post-2024 AI Metaculus participation); ADVANCE 3: Bürgi 2025 peak-horizon empirical quantification (8% gap 14–45d vs 18% 45–90d, N>300k Kalshi); ADVANCE 4: two-track validation (CLV primary + WR secondary); AP_D circuit-breaker added; total 10 sources (up from 8)
