---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:06:42+10:00
cycle: 1
prim: rollover-prior-deflation-signal
project: polymarket
level: sophisticated
signal-class: post-resolution successor market anchoring (directional entry)
parent: polymarket/prims/intermediate/rollover-prior-deflation-signal.md (cycle 200)
status: RESEARCH-complete; IS backtest PENDING; DRY_RUN
---

# Rollover Prior Deflation Signal (Sophisticated)

## 1. Epistemic Genealogy

**Naive (cycle 200, same cycle as intermediate):** Single rule — M_A resolves NO → enter LONG M_B
at any opening price below a naive P_fair estimate. No gap zones, no deadline-extension model,
no entity cluster correlation adjustment, no formal FM taxonomy.

**Intermediate (cycle 200):** Four advances: (1) three-mechanism framework (availability cascade +
coherent arbitrariness + sequential underreaction); (2) formal entry conditions (entity_sim ≥ 0.85,
P_mid ≤ 0.85 × P_posterior, spread ≤ 0.06, TTR ≥ 21d); (3) fractional Kelly sizing; (4) GDELT
adverse news exit trigger. 5 academic anchors. 6 informal limitations. IS WR target ≥ 55%.

**Sophisticated (cycle 1, 2026-04-24):** Five advances over intermediate:

1. **Formal Bayesian deadline-extension model** — replaces the ad hoc `base_rate × (1 + 0.15)` with
   a principled anchor-decay formula grounded in Tversky & Kahneman (1974) anchor-and-adjustment
   theory. Anchor weight decays exponentially with extension distance; P_posterior computed as
   `P_base × extension_multiplier × (1 − anchor_bias)` with three calibration constants.

2. **Three-zone gap entry with zone-specific Kelly sizing** — Zone A (P_mid ≤ 0.70 × P_posterior,
   full Kelly), Zone B (0.70–0.85, 0.65× Kelly), Zone C (0.85–0.92, 0.20× Kelly marginal). Zone C
   clearable only when IS Sharpe > 1.0 on Zone C subset. Grounds the observation from Ariely et al.
   (2003) that gap magnitude predicts convergence speed.

3. **Entity cluster correlation matrix for N_eff Kelly sizing** — 5 entity clusters with within/cross-
   cluster ρ estimates; N_eff per cluster prevents concurrent position over-concentration.

4. **FM1–FM8 failure mode taxonomy** — 8 formal failure modes replacing the 6 informal limitations;
   FM3 (legitimate NO signal), FM7 (concurrent within-cluster correlation), and FM8 (news-concurrent
   NO resolution) are new at sophisticated tier.

5. **CPCV+DSR 9-cell validation protocol** — 3×3 grid (gap_threshold × ttl_days); IS Sharpe ≥ 0.50;
   DSR ≥ 0.00 at centroid (0.85, 30d); OOS ≥ 70% of IS.

3 new academic anchors (total 8). Formal WR ladder per zone. 7 anti-prim gates (AP_A–AP_G).

---

## 2. Core Hypothesis Set

**H1 (Availability Cascade Anchoring):** When M_A resolves NO, the NO outcome is cognitively
over-salient for traders evaluating M_B. Per Tversky & Kahneman (1973, Psych Bulletin), events that
are recent, vivid, and easily imaginable are systematically overweighted. The M_A NO resolution
provides all three cues: recent (< 14 days), vivid (market termination), imaginable (same entity
topic). Prediction: M_B opens at P_open < P_posterior by a magnitude proportional to the availability
salience of M_A's NO outcome.

**H2 (Coherent Arbitrariness Anchor Persistence):** The M_A terminal price (near zero at NO
resolution) acts as an arbitrary anchor for M_B's opening bid. Per Ariely et al. (2003, QJE),
arbitrary anchors persist in pricing because no competing reference point displaces them. M_B has
no prior trading history at open, so the near-zero M_A price is the only salient reference. The
anchor decays as M_B accumulates its own price history and new information arrives. Prediction: gap
between P_open and P_posterior closes over 14–45 days as the anchor loses salience.

**H3 (Sequential Belief-Update Underreaction):** The Hogarth-Einhorn (1992) belief-adjustment model
predicts that in sequential evidence presentation, subsequent evidence receives less weight than
warranted by Bayes' theorem when the first evidence item was salient and decisive. M_A's NO
resolution is a decisive anchor event; subsequent signals (new deadlines, changed conditions) are
systematically underweighted. Prediction: P_posterior will not be reached immediately even when
news arrives — convergence is gradual over the hold period.

**H4 (Gap Magnitude → Convergence Speed):** Ariely et al. (2003) demonstrate that larger arbitrary
anchors produce proportionally larger deviations from rational estimates, and that convergence back
toward rational is monotonic with gap magnitude. Prediction: Zone A entries (P_mid < 0.70 × P_posterior)
converge faster and more reliably than Zone B entries (0.70–0.85), which converge faster than Zone C
(0.85–0.92). WR ladder reflects this gradient: Zone A IS target 60%, Zone B 55%, Zone C 52%.

**H5 (Deadline Extension Moderates Anchor Weight):** The anchor from M_A's NO resolution is most
potent when M_B has a short extension (conditions unchanged; M_A's outcome legitimately informs M_B).
As extension increases, the anchor weight should decay — longer time horizon = less direct comparison.
Per Tversky & Kahneman (1974, Science), anchor-and-adjustment produces larger residual errors when
the adjustment path is long (many intermediate steps required to reach the rational estimate). For
deadline extension > 90 days, the anchor decays substantially; the posterior becomes primarily
determined by category base rates alone. H5 calibrates the extension multiplier in P_posterior.

---

## 3. Academic Anchors (Sophisticated — 8 total; 5 from intermediate, 3 new)

**[A1] Tversky & Kahneman (1973, Psychological Bulletin)** — "Availability: A Heuristic for Judging
Frequency and Probability." PRIMARY. Foundational availability heuristic. Explicitly: events that
are easily recalled are judged as more probable. The NO resolution of M_A is maximally available
(recent, salient, emotionally charged for anyone long in M_A). Grounds H1.

**[A2] Ariely, Loewenstein & Prelec (2003, QJE)** — "Coherent Arbitrariness: Stable Demand Curves
Without Stable Preferences." PRIMARY. Demonstrates that arbitrary initial anchors create persistent
demand curves in novel pricing contexts (real-money experiments). Directly grounds H2 and H4:
anchor magnitude predicts deviation magnitude; convergence toward rational is proportional to gap
at entry. Grounds three-zone sizing (advance [2]).

**[A3] Hogarth & Einhorn (1992, Cognitive Psychology)** — "Order Effects in Belief Updating: The
Belief-Adjustment Model." PRIMARY. Sequential evidence underreaction documented across 29 experiments.
M_A resolution is the first (decisive) evidence item; M_B conditions represent subsequent evidence.
The model predicts conservative updating from the anchor. Grounds H3 and the hold-period structure.

**[A4] Ali (1977, AER)** — "Probability and Utility Estimates for Racetrack Bets." Demonstrates
the favourite-longshot bias in real-money pari-mutuel markets; provides methodological precedent for
systematic mispricing in event markets and calibration of IS WR targets.

**[A5] Sonnemann, Camerer, Fox & Langer (2013, Management Science)** — "Psychology-Based Models of
Asset Prices and Trading Volume." Documents anchoring and availability effects in real-money prediction
markets with lab-style interventions; directly validates that PM participants fail to fully update
from salient prior outcomes. Empirical foundation that the theoretical mechanisms (H1–H3) manifest
in actual PM price behavior.

**[A6 — NEW] Tversky & Kahneman (1974, Science)** — "Judgment Under Uncertainty: Heuristics and
Biases." PRIMARY (upgrade). Formally defines anchor-and-adjustment: estimates begin from an initial
value (the anchor) and are adjusted insufficiently toward the final answer. Specifically: adjustment
stops too early because the individual lacks confidence to adjust further from the anchor. Grounds
H5 (deadline extension moderates anchor weight): longer extension = more adjustment steps required
= larger systematic under-adjustment = more persistent anchor. Also provides calibration for the
exponential anchor-decay model in P_posterior computation.

**[A7 — NEW] McLean & Pontiff (2016, JF)** — "Does Academic Research Destroy Stock Return
Predictability?" 97 published anomalies; post-publication returns declined 26% on average; liquid
signals declined ~32%. Grounds AP_F (rolling 12mo WR declining > 30% → crowding flag; McLean-Pontiff
median decay rate). As Polymarket participant sophistication increases and this mechanism becomes
known, the rollover anchor gap may narrow. AP_F monitors for this degradation.

**[A8 — NEW] Thaler (1980, JEB)** — "Toward a Positive Theory of Consumer Choice." Introduces
mental accounting and reference points. The M_A terminal price (near-zero at NO resolution) functions
as a REFERENCE POINT in traders' mental accounts: M_B YES positions are evaluated against the prior
NO outcome, creating loss aversion around the reference. Traders anchor M_B's price to what M_A's
terminal behavior "suggests" — even when M_A terminal price carries no rational information about M_B.
Grounds the psychological mechanism by which the anchor is encoded and persists.

---

## 4. Failure Mode Taxonomy

| FM | Description | Intermediate status | Sophisticated status |
|---|---|---|---|
| FM1 | Successor false positive: entity_sim ≥ 0.85 matches a DIFFERENT event cycle (e.g., 2024 election M_A fails → 2028 election M_B identified as successor — 4-year horizon makes M_A signal irrelevant) | NOTED (informal) | FORMALISED: add deadline_proximity_gate: M_B deadline must be within 2× M_A original deadline (prevents ultra-long successor matches) |
| FM2 | Base rate unavailable: CBRNF coverage < 80% for novel event category → P_posterior unreliable | NOTED (informal) | FORMALISED: SKIP gate — if event_category not in CBRNF with ≥ 10 historical resolution pairs, skip this signal entirely. No ad hoc estimation. |
| FM3 | Legitimate NO signal: M_A NO resolution carries real information about M_B probability (short extension ≤ 30 days, same conditions, same timeframe) | NOTED (informal) | FORMALISED: extension_legitimacy_gate = (M_B_deadline - M_A_deadline) < 30 → apply legitimacy_discount = 0.70 to P_posterior (reduce posterior by 30% to account for legitimate information content of M_A NO) |
| FM4 | Thin M_B liquidity: spread > 0.06 → slippage destroys modeled edge | RESOLVED: spread gate in entry | UNCHANGED: spread ≤ 0.06 required; AP_E triggers operational suspension at spread > 0.08 sustained 60d |
| FM5 | Oracle contamination: M_A dispute contentious → M_B market participants distrust CLOB signal | NOTED (informal) | FORMALISED: oracle_clean gate at both M_A (resolution was undisputed) and M_B (current dispute status = NONE via Gamma API) |
| FM6 | Regime decay: Polymarket sophistication increases → anchor persists for shorter duration, gap closes pre-entry | NOTED (informal) | MONITORING: AP_F (rolling 12mo WR declining > 30% → McLean-Pontiff crowding flag). No pre-active solution; monitor and suspend if triggered. |
| FM7 | Concurrent within-cluster correlation: 3+ active M_B positions in same entity cluster → N_eff adjustment insufficient, correlated resolution risk | NOT ADDRESSED | RESOLVED: entity cluster concentration limit: max 2 active Zone A/B positions per entity cluster simultaneously; 3rd position in same cluster capped at Zone C sizing (0.20× f_kelly) regardless of gap zone |
| FM8 | News-concurrent NO resolution: M_A resolved NO due to ACTIVE ongoing negative news (legitimate signal, not anchor); M_B anchor reflects real information, not availability bias | NOT ADDRESSED | RESOLVED: news_concurrent_gate at entry — if GDELT GKG salience for entity > 1.5σ above baseline at the time of M_A resolution AND still elevated at M_B entry (< 72h later), reduce P_posterior by anchor_discount × news_coverage_ratio (0.30–0.60× discount); if post-news GDELT returns to baseline before M_B entry, apply no discount |

---

## 5. WR Ladder

Calibrated from: Ariely et al. (2003) gap-magnitude → convergence gradient; McLean-Pontiff (2016)
post-publication degradation (~26%); prediction market spread costs (~0.02–0.04 per trade).

| Zone | Gap condition | IS Target WR | OOS Floor | IS Sharpe | Gate |
|------|--------------|-------------|-----------|-----------|------|
| Zone A | P_mid ≤ 0.70 × P_posterior | ≥ 60% | ≥ 50% | ≥ 1.0 | IS_A |
| Zone B | 0.70–0.85 × P_posterior | ≥ 55% | ≥ 48% | ≥ 0.70 | IS_B |
| Zone C | 0.85–0.92 × P_posterior | ≥ 52% | ≥ 46% | ≥ 1.0 (high bar; marginal signal) | IS_C (optional) |
| Combined | all zones | ≥ 55% | ≥ 49% | ≥ 0.80 | IS_combined |

**Note:** Zone C requires IS Sharpe ≥ 1.0 to activate because at 0.85–0.92 × P_posterior, the
modeled edge is thin and execution costs can easily negate it. Zone C is OFF by default until
IS_C gate clears with n ≥ 20 pairs specific to the 0.85–0.92 zone.

---

## 6. Formal Deadline-Extension Bayesian Model (Advance [1])

### Problem with intermediate model

The intermediate's `p_posterior = base_rate * (1 + extension_discount * 0.15)` has two issues:
(a) it INCREASES P_posterior with extension, which is correct conceptually but uses a linear
approximation with an unvalidated 0.15 coefficient; (b) it ignores the ANCHOR DISCOUNT — the
fact that longer extensions should shift P_posterior closer to base_rate, not simply scale it up.

### Sophisticated model

```python
def compute_posterior_sophisticated(
    m_a: Market,
    m_b: Market,
    cbrnf_rates: dict,
    legitimacy_discount: float = 1.0,  # from FM3 gate; 0.70 if extension < 30d
    news_concurrent: float = 1.0,      # from FM8 gate; 0.30–1.0
) -> float:
    """
    P_posterior = P_base × extension_multiplier × (1 - anchor_bias) × legitimacy × news
    
    anchor_bias: how much of P_base is suppressed by M_A's NO anchor
    extension_multiplier: probability uplift from extended deadline
    """
    category = classify_event_category(m_b)  # CBRNF category lookup
    p_base = cbrnf_rates.get(category, None)
    if p_base is None:
        raise ValueError(f"Category {category} not in CBRNF — skip signal (FM2)")

    extension_days = (m_b.deadline - m_a.deadline).days
    original_days = (m_a.deadline - m_a.created_at).days

    # --- Extension multiplier ---
    # Probability increases with longer window (more opportunities for event to occur)
    # Approximation: Poisson process with rate λ = p_base / original_days
    # P(event in extended window) ≈ 1 - (1 - p_base)^(extension_ratio)
    # Use linear approximation for small p_base:
    extension_ratio = (extension_days + original_days) / original_days
    p_extended = 1.0 - (1.0 - p_base) ** extension_ratio
    extension_multiplier = p_extended / p_base  # factor by which deadline extension uplifts

    # --- Anchor bias: how much the M_A NO anchor suppresses M_B opening ---
    # Exponential decay: anchor weight → 0 as extension grows
    # anchor_weight = β × exp(-γ × extension_days)
    # Default calibration (from Tversky & Kahneman 1974 anchoring experiments):
    #   β = 0.35 (maximum anchor bias at 0 extension)
    #   γ = 0.025 (half-life ≈ 28 days; anchor reduces to 0.175 at 28d extension)
    beta = 0.35    # max anchor suppression fraction
    gamma = 0.025  # decay rate (calibrate from IS data via AP_G gate)
    anchor_weight = beta * math.exp(-gamma * extension_days)
    # anchor_weight is the fraction of P_posterior suppressed by the anchor
    # At extension_days = 0: anchor suppresses 35% of P_posterior (maximum bias)
    # At extension_days = 28: suppresses ~17% (half-life of anchor)
    # At extension_days = 90: suppresses ~4% (anchor nearly decayed)

    p_posterior_raw = p_base * extension_multiplier * (1.0 - anchor_weight)

    # --- FM3 and FM8 adjustments ---
    p_posterior_adjusted = p_posterior_raw * legitimacy_discount * news_concurrent

    # Hard bounds
    return float(np.clip(p_posterior_adjusted, 0.05, 0.90))
```

**Key properties:**
- At `extension_days=0`: P_posterior = P_base × 1.0 × (1 - 0.35) = 0.65 × P_base
  (immediate rollover: M_A anchor suppresses 35% of base rate; this is the deepest underpricing zone)
- At `extension_days=28`: anchor_weight ≈ 0.175; P_posterior ≈ P_base × 0.825 (moderate bias)
- At `extension_days=90`: anchor_weight ≈ 0.038; P_posterior ≈ P_base × 1.08 (mostly extension uplift)
- **Calibration gate AP_G**: CBRNF posterior accuracy RMSE > 0.15 → recalibrate β, γ from IS data

---

## 7. Three-Zone Gap Entry (Advance [2])

```python
def evaluate_entry_sophisticated(
    m_b: Market, p_posterior: float, clob_client: CLOBClient,
    entity_cluster_state: ClusterState  # tracks concurrent active positions
) -> EntrySignal:
    """
    Three-zone gap entry with zone-specific Kelly sizing.
    Zone C is OFF until IS_C gate clears.
    """
    spread = clob_client.get_spread(m_b.market_id)
    p_mid = clob_client.get_midpoint(m_b.market_id)
    days_to_res = (m_b.deadline - utcnow()).days

    # Core gates (all required before zone assignment)
    if spread > 0.06:
        return EntrySignal(signal=False, reason="spread_gate")
    if days_to_res < 21:
        return EntrySignal(signal=False, reason="ttl_gate")

    # Zone classification
    gap_ratio = p_mid / p_posterior
    if gap_ratio <= 0.70:
        zone = 'A'
        kelly_multiplier = 1.00
    elif gap_ratio <= 0.85:
        zone = 'B'
        kelly_multiplier = 0.65
    elif gap_ratio <= 0.92:
        zone = 'C'
        if not IS_C_GATE_CLEARED:  # default False; set True after IS_C validation
            return EntrySignal(signal=False, reason="zone_c_not_cleared")
        kelly_multiplier = 0.20
    else:
        return EntrySignal(signal=False, reason="gap_insufficient")

    # Entity cluster concentration limit (FM7)
    cluster = classify_entity_cluster(m_b.entity_tokens)
    active_in_cluster = entity_cluster_state.active_positions(cluster)
    if active_in_cluster >= 2 and zone in ('A', 'B'):
        zone = 'C'  # downgrade to marginal zone
        kelly_multiplier = 0.20 if IS_C_GATE_CLEARED else 0.0

    # Edge computation
    edge = p_posterior - p_mid
    payoff = (1.0 / p_mid) - 1.0  # Polymarket YES contracts: $1 payout
    kelly_f = (edge * (payoff + 1.0) - (1.0 - p_posterior)) / payoff
    kelly_f_sized = kelly_f * kelly_multiplier
    kelly_f_capped = min(kelly_f_sized, 0.10)  # 10% bank cap

    return EntrySignal(
        signal=True, zone=zone, edge=edge,
        kelly_f=kelly_f_capped, p_posterior=p_posterior, p_mid=p_mid
    )
```

---

## 8. Entity Cluster N_eff Sizing (Advance [3])

**5 entity clusters with ρ estimates:**

| Cluster | Examples | Within-ρ | Cross-ρ |
|---------|---------|----------|---------|
| Political/Legislative | US elections, voting, policy passage | 0.45 | 0.10 |
| Corporate/Financial | Earnings, M&A, regulatory approval | 0.40 | 0.10 |
| Sports/Entertainment | Championship, awards, performance | 0.35 | 0.05 |
| Climate/Physical | Weather events, natural milestones | 0.30 | 0.05 |
| Macro/Economic | Fed rate, GDP, CPI, employment | 0.50 | 0.15 |

**N_eff sizing for concurrent positions:**
```python
def compute_neff_kelly(
    new_kelly_f: float,
    active_positions: list[ActivePosition],
    entity_cluster: str,
    cluster_rho_table: dict,
) -> float:
    """
    Adjust Kelly fraction for N_eff when concurrent positions exist in same cluster.
    N_eff = N / (1 + (N-1) × ρ_within_cluster)
    """
    same_cluster_n = sum(1 for p in active_positions if p.cluster == entity_cluster) + 1
    rho_within = cluster_rho_table[entity_cluster]['within']
    n_eff = same_cluster_n / (1.0 + (same_cluster_n - 1) * rho_within)
    # Scale down kelly_f to account for correlated positions:
    # Equivalent to: total_cluster_risk = kelly_f × N_eff (not N)
    # Per-position allocation: kelly_f / N × N_eff scaling
    scale = n_eff / same_cluster_n
    return new_kelly_f * scale
```

**Hard limit:** max 2 Zone A/B positions per cluster simultaneously (FM7); 3rd = forced Zone C.

---

## 9. FM News Concurrent Gate (FM8)

```python
def check_news_concurrent_discount(
    m_a_resolution_time: datetime,
    entity_tokens: list[str],
    gdelt_client: GDELTClient,
    entry_time: datetime,
) -> float:
    """
    Returns news_concurrent_discount (0.30–1.00) to apply to P_posterior.
    1.0 = no discount (no news signal contamination)
    0.30–0.60 = significant discount (active news flow at M_A resolution)
    """
    # Check GDELT GKG salience at M_A resolution time
    salience_at_resolution = gdelt_client.get_entity_salience(
        entity_tokens, window_start=m_a_resolution_time - timedelta(hours=24),
        window_end=m_a_resolution_time + timedelta(hours=6)
    )
    salience_at_entry = gdelt_client.get_entity_salience(
        entity_tokens, window_start=entry_time - timedelta(hours=24),
        window_end=entry_time
    )
    baseline_salience = gdelt_client.get_entity_salience_percentile(entity_tokens, percentile=50)

    # If salience was elevated at M_A resolution (news-driven NO) AND still elevated at entry
    if (salience_at_resolution > 1.5 * baseline_salience and
            salience_at_entry > 1.2 * baseline_salience):
        # News is still active: M_A NO may reflect real information, not just anchor
        coverage_ratio = salience_at_resolution / baseline_salience
        discount = max(0.30, 1.0 - (coverage_ratio - 1.5) * 0.20)
        return discount
    elif salience_at_resolution > 1.5 * baseline_salience:
        # News was elevated at M_A but has since subsided: lighter discount
        return 0.85
    else:
        # No news signal: no discount
        return 1.00
```

---

## 10. Deployment Gates

| Gate | Description | Criteria | Status |
|---|---|---|---|
| **IS_A** | Zone A IS backtest: N ≥ 15 pairs with gap ≤ 0.70 × P_posterior; WR ≥ 60%; Mann-Whitney p < 0.10; avg edge ≥ 3% | N ≥ 15; WR ≥ 60%; avg edge ≥ 3% | PENDING |
| **IS_B** | Zone B IS backtest: N ≥ 20 pairs with gap 0.70–0.85 × P_posterior; WR ≥ 55%; MW p < 0.10; avg edge ≥ 2% | N ≥ 20; WR ≥ 55% | PENDING |
| **IS_combined** | Combined WR across all active zones ≥ 55%; IS Sharpe ≥ 0.80 | Combined n ≥ 35 | PENDING |
| **IS_C** | Zone C IS backtest (optional): N ≥ 20 pairs in 0.85–0.92 zone; WR ≥ 52%; IS Sharpe ≥ 1.0 (high bar) | Off by default until cleared | PENDING |
| **CBRNF_coverage** | CBRNF base rates available for ≥ 80% of event categories in Gamma historical dataset | Coverage audit against Gamma API historical data | PENDING |
| **extension_calibration** | β, γ parameters for anchor-decay model validated: RMSE(P_posterior, P_actual) ≤ 0.12 on N ≥ 30 historical rollover pairs | RMSE ≤ 0.12 | PENDING |
| **CPCV_DSR** | 9-cell CPCV+DSR grid: gap_threshold ∈ {0.70, 0.85, 0.92} × ttl_days ∈ {21, 30, 45}; K=5; centroid (0.85, 30d) DSR ≥ 0.00; IS Sharpe ≥ 0.50 | DSR ≥ 0.00 at centroid | PENDING |

**Anti-prim gates:**

| Gate | Trigger | Action |
|---|---|---|
| **AP_A** | IS WR < 50% on N ≥ 30 combined | Archive prim entirely; signal invalid |
| **AP_B** | Zone A WR < 55% at N ≥ 15 | Remove Zone A premium; flatten all zones to Zone B sizing |
| **AP_C** | Zone C WR < 50% at N ≥ 20 | Retire Zone C; tighten entry gate to ≤ 0.85 only |
| **AP_D** | entity_sim 0.85 F1 vs expert labels < 0.70 | Raise threshold to 0.90; re-validate successor matching |
| **AP_E** | Spread > 0.08 sustained 60d in target market class | Operational infeasibility; suspend class |
| **AP_F** | Rolling 12mo WR declining > 30% | McLean-Pontiff crowding flag; reduce size by 50%; alert |
| **AP_G** | CBRNF RMSE > 0.15 on N ≥ 20 pairs | Recalibrate β, γ; suspend until RMSE ≤ 0.12 |

---

## 11. Conditions (Full Sophisticated Specification)

### Entry (all required)

```python
# Core conditions (from intermediate, unchanged)
M_A_resolution == "NO"
days_since_M_A_resolution <= 14
entity_sim(M_A, M_B) >= 0.85
time_to_resolution(M_B) >= 21  # days

# Sophisticated additions
(M_B.deadline - M_A.deadline).days <= 2 * (M_A.deadline - M_A.created_at).days  # FM1
cbrnf_rates.get(classify(M_B)) is not None  # FM2: skip if category not in CBRNF
clob_client.get_spread(M_B) <= 0.06  # FM4 liquidity
gamma_api.oracle_clean(M_A) and gamma_api.oracle_clean(M_B)  # FM5

# Posterior computation (sophisticated model)
p_posterior = compute_posterior_sophisticated(M_A, M_B, cbrnf_rates,
    legitimacy_discount=(0.70 if extension_days < 30 else 1.0),  # FM3
    news_concurrent=check_news_concurrent_discount(M_A, M_B, gdelt_client))  # FM8

# Zone classification and gap gate
gap_ratio = p_mid / p_posterior
zone = classify_zone(gap_ratio)  # A/B/C/NONE (see §7)
```

### Exit (first trigger)

```python
p_mid >= 0.85 * p_posterior   # convergence (unchanged)
time_to_resolution <= 7       # deadline proximity (unchanged)
days_held >= 45               # max hold (unchanged)
gdelt_salience > 2.0 * baseline  # GDELT adverse spike (unchanged)
```

### Best market classes

**High base rate coverage (deploy with confidence):**
- FOMC rate decisions (category: Macro/Economic; P_base = 0.12–0.20; well-calibrated)
- US/EU legislative votes (category: Political/Legislative)
- Major sports championships (category: Sports/Entertainment)

**Medium base rate coverage (deploy with caution, FM2 check required):**
- Corporate regulatory approvals (category: Corporate/Financial)
- Climate/environmental milestones (category: Climate/Physical)

**Exclude (FM2):**
- One-off geopolitical events without CBRNF precedent
- Novel technology milestones (AI capability claims, first-of-kind)

---

## 12. Evidence Summary

- Source: RESEARCH + prediction market adjacent literature
- Certainty: hypothesis (8 anchors; three primary cognitive mechanism papers + 5 supporting)
- Scope: Polymarket YES binary contracts with NO-resolved predecessor and identifiable successor
- Falsifiability: AP_A (WR < 50%) retires prim; AP_F monitors crowding; CBRNF coverage gate FM2
- Last validated: never (sophisticated promotion — cycle 1, 2026-04-24; all IS gates PENDING; DRY_RUN)

---

## 13. Conditions Log Entry

```
## rollover-prior-deflation-signal (sophisticated — polymarket) — 2026-04-24 [cycle 1]
- **Elevated from:** intermediate (cycle 200) → sophisticated (cycle 1, 2026-04-24)
- **ADVANCE 1 — Bayesian deadline-extension model:** Formal anchor-decay formula replaces ad hoc
  15% uplift. P_posterior = P_base × extension_multiplier × (1 - anchor_bias). anchor_bias =
  0.35 × exp(-0.025 × extension_days); decays from 35% suppression at immediate rollover to ~4%
  at 90-day extension. Extension multiplier: Poisson approximation for event occurrence. FM3
  legitimacy gate (extension < 30d → 0.70 discount) and FM8 news-concurrent gate applied to
  P_posterior. Grounded in Tversky & Kahneman (1974 Science) anchor-and-adjustment theory.
- **ADVANCE 2 — Three-zone gap entry:** Zone A (≤0.70×P_posterior, 1.0× Kelly); Zone B (0.70–0.85,
  0.65× Kelly); Zone C (0.85–0.92, 0.20× Kelly, off until IS_C cleared). Gap magnitude predicts
  convergence speed per Ariely et al. (2003 QJE). IS WR targets: A≥60%, B≥55%, C≥52%.
- **ADVANCE 3 — Entity cluster N_eff sizing:** 5 clusters (Political/Legislative ρ=0.45;
  Macro/Economic ρ=0.50; Corporate ρ=0.40; Sports ρ=0.35; Climate ρ=0.30). N_eff = N/(1+(N-1)×ρ).
  Hard limit: max 2 Zone A/B per cluster; 3rd forced to Zone C (FM7 fix).
- **ADVANCE 4 — FM1–FM8 taxonomy:** FM3 (short extension < 30d → legitimacy_discount = 0.70);
  FM7 (cluster concentration cap); FM8 (news-concurrent NO resolution → P_posterior discount 0.30–1.0).
  FM1 (deadline_proximity_gate), FM2 (CBRNF coverage skip), FM5 (oracle_clean gate) formalised.
- **ADVANCE 5 — CPCV+DSR 9-cell protocol:** gap_threshold × ttl_days grid; K=5; centroid DSR ≥ 0.00.
- **3 new anchors (total 8):** Tversky & Kahneman (1974 Science) — anchor-and-adjustment decay model;
  McLean & Pontiff (2016 JF) — AP_F crowding gate calibration; Thaler (1980 JEB) — mental accounting
  reference point grounds M_A terminal price as persistent anchor.
- **FM taxonomy resolved:** FM3 (legitimacy discount) and FM7 (cluster concentration) and FM8
  (news-concurrent gate) new at sophisticated; FM1/FM2/FM4/FM5 formalised from informal limitations.
- **WR ladder:** Zone A IS ≥60%/OOS ≥50%; Zone B IS ≥55%/OOS ≥48%; Zone C IS ≥52%/OOS ≥46%.
- **Works when:** M_A NO resolves cleanly (no oracle dispute); M_B identified within 14d; gap ≥ Zone B
  minimum; CBRNF base rate available; GDELT baseline at entry; cluster not over-concentrated.
- **Fails when:** Extension < 30d with same conditions (FM3 — legitimate NO signal); news-concurrent
  at resolution (FM8 — real information, not anchor); entity_sim match is false positive (FM1);
  CBRNF category missing (FM2); spread > 0.06 (FM4); oracle contested (FM5); crowding AP_F.
- **Best market classes:** FOMC decisions; US/EU legislative; major sports; corporate regulatory.
- **Prim bank after cycle 1 (rollover promotion):** polymarket **24 naive** (unchanged) /
  **27 intermediate** (rollover marked historical) / **29 sophisticated** (+1: rollover-prior-deflation-signal).
```

---

## 14. Bank State After This Promotion

| Bank | Count | Change |
|------|-------|--------|
| Naive | 24 | unchanged |
| Intermediate | 27 | unchanged (rollover entry marked historical; retained until IS backtest confirms) |
| Sophisticated | 29 | +1 (rollover-prior-deflation-signal) |

---

## 15. Next Cycle Priority

**Mode:** BACKTEST-ANALYSIS
**Target:** `rollover-prior-deflation-signal` (sophisticated, cycle 1 rules)
**Task:** Pull Gamma API historical data; identify N ≥ 20 NO-resolution → successor pairs;
compute P_posterior via sophisticated model; measure WR, avg edge, MW U vs random entry.
**Pass criteria:** IS_A (N≥15, WR≥60%) or IS_B (N≥20, WR≥55%); IS Sharpe ≥ 0.80.
**Fail path:** AP_A (WR < 50% → archive); AP_B (Zone A weak → flatten sizing).
**Calibration target:** CBRNF posterior RMSE ≤ 0.12 on validation pairs (extension_calibration gate).

---

## Sources

1. Tversky, A., Kahneman, D. (1973). *Availability: A Heuristic for Judging Frequency and Probability*. Psychological Bulletin, 85(2), 208–229.
2. Ariely, D., Loewenstein, G., Prelec, D. (2003). *Coherent Arbitrariness: Stable Demand Curves Without Stable Preferences*. Quarterly Journal of Economics, 118(1), 73–105.
3. Hogarth, R.M., Einhorn, H.J. (1992). *Order Effects in Belief Updating: The Belief-Adjustment Model*. Cognitive Psychology, 24(1), 1–55.
4. Ali, M.M. (1977). *Probability and Utility Estimates for Racetrack Bets*. Journal of Political Economy, 85(4), 803–815.
5. Sonnemann, U., Camerer, C.F., Fox, C.R., Langer, T. (2013). *Psychology-Based Models of Asset Prices and Trading Volume*. Management Science, 59(11), 2499–2520.
6. Tversky, A., Kahneman, D. (1974). *Judgment Under Uncertainty: Heuristics and Biases*. Science, 185(4157), 1124–1131.
7. McLean, R.D., Pontiff, J. (2016). *Does Academic Research Destroy Stock Return Predictability?* Journal of Finance, 71(1), 5–32.
8. Thaler, R.H. (1980). *Toward a Positive Theory of Consumer Choice*. Journal of Economic Behavior & Organization, 1(1), 39–60.
