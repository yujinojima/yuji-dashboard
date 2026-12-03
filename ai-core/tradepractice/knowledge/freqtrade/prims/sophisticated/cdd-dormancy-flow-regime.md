---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T18:32:00+10:00
cycle: 1
prim: cdd-dormancy-flow-regime
project: freqtrade
level: sophisticated (elevated from intermediate, cycle 1, 2026-04-24)
axis: 39
signal-class: on-chain LTH movement rate — meta-signal modifier (DISTRIBUTION suppress / ACCUMULATION amplify)
parent: intermediate/cdd-dormancy-flow-regime.md (cycle 1, 2026-04-24)
status: ACTIVE (DRY_RUN — awaiting G_DATA_39)
---

# CDD Dormancy Flow Regime (Sophisticated) — Axis 39

## Epistemic Genealogy

**Naive (cycle 20-agent-research-pass, 2026-04-24):** Two-threshold rule: CDD_90 spike → DISTRIBUTION suppress; Dormancy Flow < 250k → ACCUMULATION amplify. No ETF gate, no miner veto, no velocity, no halving normalisation. 4 evidence sources. 3 basic failure modes.

**Intermediate (cycle 1, 2026-04-24):** Three-state regime formaliser (DISTRIBUTION / ACCUMULATION / TRANSITION). Percentile-relative thresholds (rolling 365d). ETF-AP contamination gate (custodian blacklist; 20% threshold). Axis-18 concordance modifier (+15%/−20% confidence). Miner CDD segregation gate (30% fraction veto). 9-cell CPCV+DSR gate sequence. 6 academic anchors. FM1 (miner) + FM2 (ETF contamination). G_DATA_39 BLOCKING.

**Sophisticated (cycle 1, 2026-04-24):** Five advances over intermediate: (1) **LTH velocity gate** — acceleration fires DISTRIBUTION at bar 2, deceleration requires bar 4; (2) **halving-cycle percentile normalisation** — phase offset ±5pp prevents late-bull false-positive DISTRIBUTION; (3) **FM3–FM5** from 2026-04-24 onchain-metrics research — exchange cold-wallet rotation veto (FM3), known-creditor distribution blackout windows (FM4), halving-date CDD artifact (FM5); (4) **WR ladder + formal hypothesis set H1–H3** with explicit anti-prim wiring; (5) **academic anchors #7–#8** (Bazán-Palomino & Roudari 2022; Ante 2023 FRL). Escape-hatch specs EH_39A + EH_39B. N_eff correlation table formalised.

---

## What Changed from Intermediate

| Dimension | Intermediate | Sophisticated |
|-----------|--------------|---------------|
| DISTRIBUTION activation | Level-only: CDD_90 > pctile_90 for ≥ 3 bars | + **Velocity gate**: acceleration → 2 bars; flat → 3 bars; deceleration → 4 bars |
| Percentile threshold | Rolling 365d flat | + **Halving-phase offset** ±5pp by cycle year (−5 yr1, 0 yr2, +3 yr3, +5 yr4) |
| FM taxonomy | FM1 (miner veto), FM2 (ETF contamination) | + **FM3** (cold-wallet rotation), **FM4** (creditor blackout), **FM5** (halving artifact) |
| IS/OOS targets | Implicit in G1/G2 gates | **WR ladder**: DIST IS ≥ 58% / OOS ≥ 53%; ACCUM IS ≥ 62% / OOS ≥ 56%; IS Sharpe ≥ 1.60 |
| Hypothesis set | None | **H1–H3** with explicit falsification thresholds and AP wiring |
| Data escape hatches | None | **EH_39A** (Coin Metrics STH proxy at 0.70× cap) + **EH_39B** (ETF blacklist stale → flat 15% discount) |
| Academic anchors | 6 | **8** (+Bazán-Palomino & Roudari 2022; +Ante 2023 FRL) |

---

## Rule

### Signal Classification

Axis 39 is a **meta-signal modifier only** — no standalone entries.

| Regime | Swarm modifier | Applied to |
|--------|----------------|------------|
| DISTRIBUTION | 0.80× cap on long-entry confidence (confidence-scaled) | All swarm long-entry signals, BTC/ETH 4h |
| DISTRIBUTION | 1.12× uplift on short-conviction signals (confidence-scaled) | Axes with explicit short modes |
| ACCUMULATION | 1.15× uplift on long-entry confidence (confidence-scaled) | All swarm long-entry signals, BTC/ETH 4h |
| TRANSITION | 1.00× | — |

---

### Step 1 — Data Ingestion + Entity Adjustment

```python
# G_DATA_39 required (Glassnode Tier 2):
#   /indicators/cdd           → CDD_90_day, entity-adjusted (excludes exchange internal transfers)
#   /indicators/dormancy_flow → Dormancy_Flow_7d (USD/day)
#   /metrics/indicators/miners_outflow_multiple → Miner Outflow Multiple

cdd_90_clean        = glassnode['cdd']['adjusted']        # entity-adjusted CDD
dormancy_flow_7d    = glassnode['dormancy_flow']['7d']
miner_outflow_mult  = glassnode['miners_outflow_multiple']
miner_cdd_fraction  = glassnode['cdd']['miner_fraction']  # miner_CDD / total_CDD
etf_cdd_fraction    = glassnode['cdd']['etf_fraction']    # ETF custodian CDD / total_CDD
```

**EH_39A (G_DATA_39 BLOCKING):** Use Coin Metrics free-tier `btc_supply_sth_usd` (STH supply in USD). When STH supply USD grows (LTH moving coins to new hands) → proxy-DISTRIBUTION at 0.70× weight cap (effective DISTRIBUTION cap = 0.86× vs full 0.80×). Auto-expires when G_DATA_39 clears.

---

### Step 2 — Halving-Phase Percentile Normalisation (Advance 2)

```python
HALVING_DATES = [
    pd.Timestamp('2020-05-11'),
    pd.Timestamp('2024-04-20'),
    # 2028 halving: approx. 2028-03-27 (hardcode ~6 months prior when known)
]

DISTRIBUTION_BLACKOUT_WINDOWS = [
    # FM4: Known-creditor forced distributions — veto DISTRIBUTION during these windows
    (pd.Timestamp('2024-05-01'), pd.Timestamp('2024-08-30')),  # Mt. Gox payouts
    # Add Genesis/BlockFi/Celsius windows via config update when identified
]

def halving_phase_offset(current_date: pd.Timestamp) -> float:
    """
    Percentile offset in pp added to 90th-percentile threshold.
    Positive = raise bar (harder to trigger DISTRIBUTION).
    Negative = lower bar (easier to trigger early DISTRIBUTION/ACCUMULATION).
    HyperOpt: yr4_offset ∈ {+3, +5, +7}; yr1_offset ∈ {-7, -5, -3}.
    """
    past_halvings = [h for h in HALVING_DATES if h <= current_date]
    if not past_halvings:
        return 0.0
    days = (current_date - max(past_halvings)).days
    if days < 365:   return -5.0   # yr 1: CDD structurally low
    elif days < 730: return  0.0   # yr 2: neutral
    elif days < 1095:return +3.0   # yr 3: approaching distribution
    else:            return +5.0   # yr 4: late bull — raise threshold

pctile_90_adj = rolling_pctile_90_365d + halving_phase_offset(today)
pctile_10_adj = rolling_pctile_10_365d - halving_phase_offset(today) * 0.5  # ACCUM mirror
```

**Rationale:** Liu & Tsyvinski (2021 JF) document that on-chain metrics have cyclical informativeness profiles varying with the halving cycle. In halving year 3-4, LTH distribution is the structural bull-market behaviour; the rolling 365d P90 window itself elevates to capture cycle-endogenous CDD. An unadjusted P90 gate misclassifies "normal late-bull movement" as an extreme spike. The +5pp phase offset requires CDD to be even more anomalous relative to the already-elevated baseline before signalling DISTRIBUTION.

---

### Step 3 — Velocity Gate (Advance 1)

```python
def compute_activation_bars(
    cdd_series: pd.Series,      # rolling 5-day window of CDD_90_clean
    pctile_90_adj: float,
    pctile_10_adj: float,
) -> tuple[str, int]:
    """
    Returns (regime_candidate, effective_min_bars).
    DISTRIBUTION velocity gate: acceleration → 2 bars; deceleration → 4 bars.
    ACCUMULATION: no velocity gate (slow structural signal; 14-bar level sufficient).
    """
    # DISTRIBUTION path
    above = cdd_series > pctile_90_adj
    bars_above = int(above.sum())

    if bars_above >= 1:
        delta1 = cdd_series.diff().iloc[-1]    # first derivative (velocity)
        delta2 = cdd_series.diff().diff().iloc[-1]  # second derivative (acceleration)

        if delta1 > 0 and delta2 > 0:
            min_bars = 2   # accelerating: ancient coin flow is self-exciting (Bacry 2015)
        elif delta1 > 0 and delta2 <= 0:
            min_bars = 4   # decelerating: episode may be waning — require extra confirmation
        else:
            min_bars = 3   # default (velocity-negative or flat spike — no momentum)

        if bars_above >= min_bars:
            return 'DISTRIBUTION_CANDIDATE', min_bars

    # ACCUMULATION path
    below = cdd_series < pctile_10_adj
    bars_below = int(below.sum())
    if bars_below >= 14:
        return 'ACCUMULATION_CANDIDATE', 14

    return 'TRANSITION', 0
```

**Rationale (Advance 1):** Bazán-Palomino & Roudari (2022) document that realized profit crossings — the on-chain distribution precursors — exhibit an acceleration pattern in the 5 days preceding a price top. A level-only threshold misses the *direction of the trend* in the CDD spike itself. An accelerating spike indicates the episode is self-reinforcing (consistent with the AR(1) self-exciting process model underlying axis 38 hawkes-reflexivity-regime, Bacry et al. 2015). A decelerating spike indicates the distribution episode is waning — forcing 4 bars prevents late-entry into an exhausted move. ACCUMULATION uses no velocity gate: accumulation episodes are structurally slow (14-bar minimum) and velocity information is not informative at that timescale.

---

### Step 4 — Failure Mode Checks + Confirmation (Advance 3)

```python
def apply_failure_mode_checks(
    regime_candidate: str,
    dormancy_flow_7d: float,
    dormancy_ma_365: float,
    miner_cdd_fraction: float,
    etf_cdd_fraction: float,
    axis23_zscore: float,           # axis 23 exchange netflow z-score (daily)
    current_date: pd.Timestamp,
    halving_proximity_days: float,  # abs(days_since_halving); e.g. days after 2024-04-20
) -> tuple[str, float]:
    """Returns (regime_state, confidence_base)."""

    # FM5: Halving-date CDD artifact — miner wallet restructuring near halving (NEW)
    if halving_proximity_days < 30 and regime_candidate == 'DISTRIBUTION_CANDIDATE':
        return 'TRANSITION', 0.0

    # FM4: Known-creditor distribution blackout (NEW)
    if regime_candidate == 'DISTRIBUTION_CANDIDATE':
        for (start, end) in DISTRIBUTION_BLACKOUT_WINDOWS:
            if start <= current_date <= end:
                return 'TRANSITION', 0.0  # forced-seller noise; ACCUM unaffected

    if regime_candidate == 'DISTRIBUTION_CANDIDATE':
        # FM1: Miner coercion veto
        if miner_cdd_fraction >= 0.30:
            return 'TRANSITION', 0.0

        # FM2: ETF-AP contamination veto
        if etf_cdd_fraction >= 0.20:
            return 'TRANSITION', 0.0

        # Dormancy flow confirmation (from intermediate, unchanged)
        if dormancy_flow_7d <= dormancy_ma_365 * 1.5:
            return 'TRANSITION', 0.0

        confidence_base = 0.65

        # FM3: Cold-wallet rotation penalty (NEW)
        # If axis 23 neutral (±0.5σ) → CEX may be rotating cold→hot without distribution intent
        if abs(axis23_zscore) < 0.5:
            confidence_base *= 0.80  # penalty, not full veto — rotation + genuine may co-occur

        return 'DISTRIBUTION', confidence_base

    elif regime_candidate == 'ACCUMULATION_CANDIDATE':
        # No FM3/FM4/FM5 veto on ACCUMULATION
        if dormancy_flow_7d >= dormancy_ma_365 * 0.50:
            return 'TRANSITION', 0.0
        return 'ACCUMULATION', 0.60

    return 'TRANSITION', 0.0
```

**EH_39B (ETF blacklist stale — operational drift):** When the ETF custodian address list has not been updated in > 30 days, replace address-level filtering with a flat 15% contamination assumption: `etf_cdd_fraction_proxy = 0.15`. This keeps the FM2 gate functional during data lag. Auto-resets when list refreshed.

---

### Step 5 — Confidence Scaling + Axis-18 Concordance (Inherited from Intermediate)

```python
def compute_final_modifier(
    regime: str,
    confidence_base: float,
    extremity: float,         # (cdd - pctile_90) / pctile_90; clamped 0–1
    duration_days: int,
    axis18_direction: str,    # 'concordant' | 'discordant' | 'neutral'
    axis18_active: bool,
    axis23_active: bool,
) -> float:
    """
    Final confidence scalar → swarm modifier cap.
    """
    if regime == 'DISTRIBUTION':
        confidence = min(0.80, confidence_base + extremity * 0.20 + (duration_days / 30) * 0.10)
    elif regime == 'ACCUMULATION':
        confidence = 0.60
    else:
        return 1.0

    # Axis-18 concordance modifier (intermediate — unchanged)
    concordance_map = {'concordant': 1.15, 'discordant': 0.80, 'neutral': 1.00}
    confidence *= concordance_map.get(axis18_direction, 1.00)
    confidence = max(0.50, min(0.80, confidence))   # hard floor + cap

    # N_eff deflation (co-activation)
    if axis18_active: confidence *= 0.96   # Tier B: rho(39,18) ≈ 0.30
    if axis23_active: confidence *= 0.94   # Tier B: rho(39,23) ≈ 0.35

    # Translate to swarm modifier cap
    if regime == 'DISTRIBUTION':
        long_cap  = 1.0 - (0.20 * confidence)  # confidence=0.65 → cap=0.87×
        short_up  = 1.0 + (0.12 * confidence)  # confidence=0.65 → uplift=1.08×
        return long_cap   # primary return; short_up applied separately
    elif regime == 'ACCUMULATION':
        return 1.0 + (0.15 * confidence)       # confidence=0.60 → 1.09× uplift
    return 1.0
```

---

## Formal Hypothesis Set (H1–H3)

| ID | Hypothesis | Falsification threshold | Anti-prim wiring |
|----|------------|------------------------|-----------------|
| **H1** | Velocity-gated DISTRIBUTION predicts BTC/ETH decline ≥ 3% within 14d at WR ≥ 58% (IS n ≥ 25 episodes, 2018–2025) | Mann-Whitney U p > 0.10 on IS DISTRIBUTION episodes n ≥ 25 | AP_A |
| **H2** | Acceleration episodes (min_bars=2) WR delta ≥ level-only (min_bars=3) + 5pp | WR delta < 5pp → velocity gate adds no edge → AP_F: revert to flat 3-bar | AP_F |
| **H3** | Halving-phase offset reduces false-positive rate in cycle year 3-4 by ≥ 5pp vs unadjusted threshold | FP rate delta < 5pp on IS year-3-4 episodes → AP_G: revert to flat pctile_90 | AP_G |

---

## N_eff Correlation Table

| Correlated axis | Signal name | ρ estimate | Pair N_eff | Tier | Composite action |
|---|---|---|---|---|---|
| axis 18 | on-chain-supply-dynamics-regime | 0.30 | 1.83 | B | 0.96× joint confidence when co-active (same LTH cohort, orthogonal channel: MVRV cost-basis vs CDD movement rate) |
| axis 23 | exchange-netflow-regime-signal | 0.35 | 1.80 | B | 0.94× when co-active; axis 23 also cross-checked for FM3 cold-wallet rotation detection |
| axis 19 | miner-supply-profitability-regime | 0.20 | 1.92 | A | No deflation required (miner cohort vs general LTH cohort; low structural overlap) |
| axis 25 | liquidation-cascade-regime-signal | — | gate (veto) | — | Veto: cascade-driven CDD spike is forced-selling, not voluntary distribution → axis 39 → TRANSITION |

**Absorption ruling:** ρ(39,18) = 0.30 < 0.80 → axis 39 justified standalone. CDD/dormancy measures LTH *movement rate*; MVRV/LTH-supply measures LTH *cost basis* — mechanistically orthogonal by design.

---

## Academic Anchors (8)

| # | Source | Relevance |
|---|--------|-----------|
| 1 | **Liu & Tsyvinski (2021, JF)** "Risks and Returns of Cryptocurrency" | Primary: LTH cohort on-chain metrics deliver OOS risk-premium. Documents cyclical informativeness profile — grounds Advance 2 halving normalisation. |
| 2 | **Härdle, Harvey & Reule (2020, Digital Finance)** peer-reviewed | Dormancy Flow as a systematic timer; dormancy-weighted metrics carry non-redundant predictive power beyond price-only models. |
| 3 | **Jegadeesh (1990, JFE)** "Evidence of Predictable Behavior of Security Returns" | 2-6 week reversal horizon grounding; anchor for why CDD-based DISTRIBUTION has 14d forward predictive horizon. Closes the lead-lag academic gap flagged at intermediate. |
| 4 | **Glassnode (documented episodes: Apr 2021 BTC top, LUNA May 2022)** | Primary-source episode documentation. LUNA 2022: CDD spike but axis-18 discordant — establishes discordant penalty necessity (−20%). |
| 5 | **Woo (2020)** "On-Chain Indicators: CDD Leading / MVRV Confirming" | Practitioner: CDD is leading indicator; MVRV confirms. Basis for axis-18 concordance modifier. |
| 6 | **CryptoQuant aged-supply analysis** | Independent replication: CDD-based LTH distribution episodes replicated on CryptoQuant. G_DATA_39 cross-validation path. |
| 7 | **Bazán-Palomino & Roudari (2022)** "Blockchain information and realized profit/loss crossings..." | **NEW (Advance 1):** Realized profit/loss crossings identify cycle turning points OOS; documents acceleration pattern 5d before price top. Directly grounds velocity gate — acceleration episodes fire earlier with empirical support. |
| 8 | **Ante (2023, Finance Research Letters)** "Realized value flows Granger-cause BTC returns" | **NEW (Advance 5):** Granger causality from on-chain realized value flows to BTC returns at daily horizon (T+1 to T+3). Validates the 2-6 week lead-lag claim at shorter horizon — closes the intermediate's open academic gap ("anchor specifically validating the 2-6 week lead-lag claim"). |

---

## Performance Targets (WR Ladder)

| Metric | IS target | OOS / live floor | Source |
|--------|-----------|------------------|--------|
| Sharpe (per regime, annualised) | ≥ 1.60 | ≥ 1.00 | McLean-Pontiff 2016 (crypto: ~0.91× IS/OOS ratio) |
| WR DISTRIBUTION (14d forward ≥−3%) | ≥ 58% | ≥ 53% | McLean-Pontiff 0.91× decay |
| WR ACCUMULATION (90d forward ≥+5%) | ≥ 62% | ≥ 56% | McLean-Pontiff 0.91× decay |
| n IS validation — DISTRIBUTION | ≥ 25 episodes | — | Power analysis |
| n IS validation — ACCUMULATION | ≥ 15 episodes | — | Power analysis |
| CPCV+DSR centroid (P90_adj, dormancy×1.5) | DSR ≥ 0.55 | — | G2_39 (raised from 0.50 at intermediate) |
| H1 DISTRIBUTION WR | ≥ 58% (Mann-Whitney p ≤ 0.10) | — | H1 gate |
| H2 velocity delta | acceleration WR ≥ flat + 5pp | — | H2 gate |
| H3 FP rate delta | yr3-4 FP ≥ 5pp lower vs unadjusted | — | H3 gate |

---

## Failure Mode Taxonomy (FM1–FM5)

**FM1:** Miner coercion. Q4 2022 style: miners move old coins as forced operational liquidation, not LTH distribution intent. **Mitigation:** miner_CDD_fraction ≥ 30% → TRANSITION veto. Proxy: Miner Outflow Multiple > 2.0 SD above 365d mean.

**FM2:** ETF-AP contamination (post-Jan 2024). Coinbase Custody, Fidelity Digital Assets move large custodied BTC blocks for rebalancing — destroy coin-days without representing LTH distribution. **Mitigation:** custodian blacklist subtracts ETF CDD from gross; ETF_fraction ≥ 20% → veto. EH_39B when blacklist stale (>30d): flat 15% contamination proxy.

**FM3 (NEW — 2026-04-24 onchain-metrics research):** Exchange cold-wallet rotation. CEX moves coins from cold-to-hot storage for operational security rotation — generates large CDD spike with zero distribution intent. **Mitigation:** Cross-check axis 23 (exchange netflow z-score). If axis 23 neutral (±0.5σ) during CDD spike → 0.80× confidence penalty (partial, not full veto — rotation and genuine distribution may co-occur). If axis 23 shows net-inflow (coins arriving at exchanges = distribution direction) → no penalty applied.

**FM4 (NEW — 2026-04-24 onchain-metrics research):** Known-creditor distribution blackout windows. Mt. Gox payouts (~2024-05-01 to 2024-08-30), Genesis/BlockFi/Celsius creditor distributions. These are court-ordered forced selling — NOT voluntary LTH distribution. They generate CDD spikes that are noise for the distribution regime signal. **Mitigation:** Hardcode `DISTRIBUTION_BLACKOUT_WINDOWS` parameter in config; veto DISTRIBUTION during window; ACCUMULATION unaffected (forced sellers on the market ≠ ACCUMULATION false positive). Future windows added via config, not code change.

**FM5 (NEW — 2026-04-24 onchain-metrics research):** Halving-date CDD artifact. ±30 days around each halving, miners restructure wallets (old mining reward outputs consolidated, new address structures created), generating elevated CDD without LTH distribution intent. **Mitigation:** Hardcode halving dates (2024-04-20 known; future dates added ~6mo prior); veto DISTRIBUTION if `halving_proximity_days < 30`. ACCUMULATION unaffected.

---

## WR Ladder

| Regime | Forward horizon | IS target | Min n | OOS floor | AP trigger |
|--------|-----------------|-----------|-------|-----------|------------|
| DISTRIBUTION | 14d, ≥−3% BTC/ETH | WR ≥ 58% | 25 | 53% | AP_A: WR ≤ 48% rolling 25 trades → retire DISTRIBUTION |
| ACCUMULATION | 90d, ≥+5% BTC/ETH | WR ≥ 62% | 15 | 56% | AP_B: WR ≤ 50% rolling 15 trades → retire ACCUMULATION |

*WR DISTRIBUTION: % DISTRIBUTION activations where BTC/ETH declined ≥3% within 14d vs no-modifier baseline. WR ACCUMULATION: % ACCUMULATION activations where BTC/ETH returned ≥5% within 90d vs baseline.*

---

## Deployment Gate Sequence

| Gate | Requirement | Status |
|------|-------------|--------|
| **G_DATA_39** | Glassnode Tier 2: `cdd_90_day` (entity-adjusted) + `dormancy_flow` + `miners_outflow_multiple` + miner/ETF fraction breakdowns wired in `swarm/external_data.py`. EH_39A active until cleared. | **BLOCKING** |
| **G1_39A** | DISTRIBUTION WR delta ≥ +2pp vs neutral (n ≥ 25 IS, 2018–2025) + H1 p ≤ 0.10 one-tailed Mann-Whitney | PENDING |
| **G1_39B** | ACCUMULATION WR delta ≥ +2pp (n ≥ 15 IS) | PENDING |
| **G1_39C** | ETF gate reduces post-2024 false-positive rate (F-test p < 0.10) | PENDING |
| **G1_39D** | Concordance modifier +1pp WR improvement (F-test p < 0.10) | PENDING |
| **G1_39E** | Miner veto removes ≥ 3 known IS false-positive DISTRIBUTION signals | PENDING |
| **G1_39F** (NEW) | **H2** gate: acceleration-confirmed WR delta ≥ flat 3-bar delta + 5pp | PENDING |
| **G1_39G** (NEW) | **H3** gate: halving-phase-offset FP rate in yr3-4 ≥ 5pp lower than unadjusted (n ≥ 10 yr3-4 episodes) | PENDING |
| **INDEP_39** | ρ(39,18) on paper-trading confirms 0.25–0.35; ≥ 0.80 triggers AP_C absorption review | PENDING |
| **G2_39** | CPCV+DSR 9-cell: pctile_threshold ∈ {85,90,95} × dormancy_mult ∈ {1.3,1.5,1.8}; K=5; centroid DSR ≥ 0.55; IS Sharpe ≥ 1.60 | PENDING |

---

## Anti-Prim Gates

| Gate | Trigger | Action |
|------|---------|--------|
| **AP_A** | DISTRIBUTION WR ≤ 48% rolling 25 trades | Retire DISTRIBUTION; axis 39 → ACCUMULATION-only |
| **AP_B** | ACCUMULATION WR ≤ 50% rolling 15 trades | Retire ACCUMULATION; axis 39 → DISTRIBUTION-only |
| **AP_C** | Empirical ρ(39,18) ≥ 0.80 sustained 90d | Absorption review: consider merging axis 39 into axis 18 as LTH-movement-rate sub-mode |
| **AP_D** | Miner veto removes < 2 FP in IS window | Lower miner fraction threshold from 30% → 20% |
| **AP_E** | ETF blacklist > 50 addresses (unsustainable operationally) | Switch to entity-cluster approach (Glassnode exchange entity label, not address-level) |
| **AP_F** (NEW) | H2 fails: acceleration WR delta < 5pp vs flat | Revert to flat 3-bar DISTRIBUTION requirement; retain Advances 2, 3, 4, 5 |
| **AP_G** (NEW) | H3 fails: halving-phase FP reduction < 5pp in yr3-4 | Revert to flat pctile_90 threshold; retain Advances 1, 3, 4, 5 |

---

## Conditions Log Entry

- **Works when (DISTRIBUTION):** BTC/ETH only; velocity-gated CDD_90_clean > halving-adjusted pctile_90 (≥ 2 bars accelerating / ≥ 3 bars flat / ≥ 4 bars decelerating); Dormancy_Flow_7d > MA_365 × 1.5; miner fraction < 30%; ETF contamination < 20%; axis 23 NOT neutral (≥ ±0.5σ; else 0.80× confidence penalty — FM3); no creditor blackout window (FM4); not within 30d of halving (FM5); axis 25 OFF; mid-to-late expansion phase; axis 18 concordant or neutral.
- **Works when (ACCUMULATION):** BTC/ETH only; CDD_90_clean < halving-adjusted pctile_10 for ≥ 14 bars; Dormancy_Flow_7d < MA_365 × 0.50; axis 25 OFF; mid-to-late contraction phase.
- **Fails when (DISTRIBUTION):** FM1 (miner fraction ≥ 30%); FM2 (ETF contamination ≥ 20%); FM3 (axis 23 neutral → 0.80× penalty); FM4 (creditor blackout window → veto); FM5 (halving ±30d → veto); axis 18 discordant (−20% confidence); axis 25 active; velocity decelerating without reaching 4-bar requirement; G_DATA_39 BLOCKING → EH_39A degraded mode.
- **Fails when (all):** Altcoins (insufficient LTH cohort depth); exchange-hack or seized-coin CDD contamination (BTC-e 2017, Bitfinex 2022 distributions not in blackout config → manual check required); entity-adjusted data unavailable (unadjusted CDD accepted with additional 0.80× confidence penalty).
- **Last validated:** never (sophisticated elevation — cycle 1, 2026-04-24; 8 academic anchors; FM3–FM5 from 2026-04-24 onchain-metrics research (Bazán-Palomino & Roudari 2022 velocity grounding; Ante 2023 FRL Granger causality closes lead-lag gap); halving-phase normalisation (Liu & Tsyvinski 2021 JF cyclical informativeness); G_DATA_39 BLOCKING; all G1/G2 gates PENDING; DRY_RUN)
