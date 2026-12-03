---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:42:00+10:00
cycle: 1
prim: ethena-usde-negative-funding-regime
project: freqtrade
level: intermediate (elevated from naive, cycle 243 ASSESS → cycle 1 RESEARCH)
axis: 37
signal-class: aggregate funding level — regime modifier (LONG_CROWD suppress / SHORT_CROWD amplify)
parent: naive/ethena-usde-negative-funding-regime.md (cycle 243 ASSESS, 2026-04-24)
status: SUPERSEDED — sophisticated elevation analyst-freqtrade-cycle-1, 2026-04-24 [historical — superseded cycle 1]
---

# Ethena USDe Negative Funding Regime (Intermediate) — Axis 37

## Epistemic Genealogy

**Naive (cycle 243 ASSESS, 2026-04-24):** Two-threshold rule: aggregate weighted funding ≥ +0.08%/8h for ≥24h → SUPPRESS (long-crowded market); aggregate ≤ negative for ≥48h → AMPLIFY (short-crowded market). Six failure modes documented. N_eff correlation table formalised: ρ(37,7) ≈ 0.70 (Tier C; deflate 0.82×), ρ(37,32) ≈ 0.30 (Tier B; deflate 0.96×), axis 25 veto. 4 evidence sources including Hasu & Lin SSRN 5230603. G_DATA_37 external API not yet wired. All G1 gates PENDING.

**Intermediate (cycle 1, 2026-04-24):** Five structural upgrades over naive: (1) Percentile-based duration thresholds (P85/P15 rolling 365-day) replace fixed numeric proxy, with calibration grid (24h/32h/48h) replacing assumed durations; (2) Volume-weighted venue quorum specification — Binance 45%, OKX 28%, Bybit 22%, Gate.io 5%; mandatory quorum = Binance + ≥2 others; (3) Co-activation modifier formalised — C-tier 0.82× deflation when axis 7 co-active; 3-way N_eff = 2.0; implementation-ready code spec; (4) WR ladder with IS targets and OOS floors for both modes; (5) Full deployment gate sequence (G_DATA_37 → G1_37A → G1_37B → G1_37C → INDEP_37 → G2_37) and 5 explicit anti-prim gates. 6 academic anchors (+Makarov & Schoar 2020 JFE; +McLean & Pontiff 2016 JF).

---

## What Changed from Naive

| Dimension | Naive | Intermediate |
|-----------|-------|-------------|
| Duration thresholds | Fixed: 24h (MODE_A) / 48h (MODE_B) | **Calibration grid**: P85/P15 rolling 365-day; 24h/32h/48h candidates; IS-selected at G1_37A/B |
| Venue quorum | "≥3 of 4 major venues" (unnamed) | **Volume-weighted quorum**: Binance (45%) mandatory + ≥2 of {OKX 28%, Bybit 22%, Gate.io 5%} |
| Co-activation modifier | Noted: ρ(37,7) ≈ 0.70, deflate 0.82× (asserted) | **Formalised implementation**: explicit deflation in composite layer; 3-way N_eff = 2.0; code spec provided |
| WR targets | None | **MODE_A**: IS ≥ 58% (n≥50), OOS floor 52%. **MODE_B**: IS ≥ 62% (n≥30), OOS floor 55% |
| Failure modes | FM1–FM6 | **FM1–FM8** (+FM7: McLean-Pontiff crowding degradation; +FM8: USDe market cap feedback loop) |
| Academic anchors | 4 | **6** (+Makarov & Schoar 2020 JFE; +McLean & Pontiff 2016 JF) |
| Deployment gates | G_DATA_37 only | **Full sequence**: G_DATA_37 → G1_37A → G1_37B → G1_37C → INDEP_37 → G2_37 |
| Anti-prim gates | None explicit | **AP_A–AP_E** (5 gates including absorption review at ρ ≥ 0.80) |

---

## Rule

### Signal Classification

Axis 37 operates as a **meta-signal modifier** only — no standalone entries.

- **MODE_A (LONG_CROWD):** Aggregate funding extreme-positive → long-crowded market → apply **SUPPRESS** cap on all AMPLIFY modifiers (reversal risk to downside)
- **MODE_B (SHORT_CROWD):** Aggregate funding negative/near-zero → short-crowded market → apply **AMPLIFY** uplift on direction-confirming entry signals (short-squeeze potential)

### Step 1 — Compute Aggregate Weighted Funding

```python
VENUE_WEIGHTS = {
    'binance': 0.45,
    'okx':     0.28,
    'bybit':   0.22,
    'gate':    0.05,
}
# Fetch latest 8h funding rate from each venue for BTC and ETH perps
# aggregate_funding = sum(w * rate for venue, w in VENUE_WEIGHTS.items() if venue available)
# If gate.io unavailable: redistribute 5% proportionally to remaining venues
# If Binance unavailable: suppress axis 37 entirely (no fallback for primary venue)
```

### Step 2 — Quorum Check

Quorum requires **Binance + at least 2 of {OKX, Bybit, Gate.io}** all confirming the same direction (aggregate positive for MODE_A; negative for MODE_B). If quorum fails → mode = `INACTIVE`.

### Step 3 — Duration Persistence (Pending Calibration)

```python
# Count consecutive 8h periods where:
#   quorum holds AND aggregate threshold breached
#
# MODE_A threshold: aggregate >= P85_rolling_365d
#   Proxy pending calibration: >= +0.08%/8h
#   Calibration grid: test duration ∈ {24h (3 periods), 32h (4), 48h (6)}
#
# MODE_B threshold: aggregate <= P15_rolling_365d
#   Proxy pending calibration: <= 0.00%/8h (any negative)
#   Calibration grid: test duration ∈ {32h, 48h (6), 72h (9)}
#
# Selected duration = shortest with G1_37A/B WR delta >= +1.5pp AND n >= 20
```

### Step 4 — Mode Assignment Table

| Mode | Condition | Modifier type | Confidence_base | Priority |
|------|-----------|---------------|-----------------|----------|
| `INACTIVE` | Quorum fails OR threshold not breached | None (1.00×) | — | Lowest |
| `LONG_CROWD` (MODE_A) | Aggregate ≥ P85 for ≥ calibrated_duration_A; Binance + ≥2 confirming | **SUPPRESS**: AMPLIFY modifiers → 0.88× cap | 0.70 | Medium |
| `SHORT_CROWD` (MODE_B) | Aggregate ≤ P15 for ≥ calibrated_duration_B; Binance + ≥2 confirming | **AMPLIFY**: entry confidence × (1 + 0.65× uplift); composite cap 1.20× | 0.65 | Medium |

**MODE_A rationale:** Long-crowded perpetual market (longs pay shorts) signals speculative long accumulation; historical funding mean-reversion (Hasu & Lin 2025) shows aggregate extreme predicts directional correction within 24–72h. SUPPRESS prevents adding new AMPLIFY-type positions into an already-crowded long.

**MODE_B rationale:** Negative funding (shorts pay longs) for ≥ calibrated_duration_B signals retail/speculative shorts crowded. Accumulated forced-cover pressure fires on any upward catalyst; AMPLIFY increases position confidence on existing entry signals (not standalone).

---

## Venue Weighting Specification

| Venue | BTC perp OI weight | Quorum role | Fallback behaviour |
|-------|-------------------|-------------|-------------------|
| Binance | 45% | **Required** — quorum fails if unavailable | No fallback; signal suppressed if API down |
| OKX | 28% | One of minimum two non-Binance | If unavailable: redistribute 28% to Bybit proportionally |
| Bybit | 22% | One of minimum two non-Binance | If unavailable: redistribute 22% to OKX proportionally |
| Gate.io | 5% | Optional (tiebreaker only) | If unavailable: exclude; redistribute 5% to Binance |

**Weight recalibration trigger:** Quarterly, verify Binance BTC perp OI share via Coinglass. If share drops below 30%, trigger AP_D (structural market shift).

---

## Duration Calibration Methodology

Using Ethena Dune dashboard archive (≥18 months of daily aggregate funding: January 2024 → June 2025):

| Duration | Est. signals/year (MODE_A) | Est. signals/year (MODE_B) |
|----------|--------------------------|--------------------------|
| 24h (3 × 8h) | 20–30 | 12–20 |
| 32h (4 × 8h) | 12–20 | 8–14 |
| 48h (6 × 8h) | 8–15 | 5–10 |
| 72h (9 × 8h) | 4–8 | 2–6 |

**Selection rule:** Shortest duration where G1_37A (MODE_A) or G1_37B (MODE_B) WR delta ≥ +1.5pp vs no-filter baseline AND n ≥ 20 signals. Selected duration becomes `MODE_A_duration_bars` / `MODE_B_duration_bars` in the strategy config. 72h excluded (insufficient sample for IS gate).

---

## Co-Activation Modifier Integration

When funding-related axes fire simultaneously, the composite layer applies N_eff-based deflation before applying axis 37's modifier:

```python
def apply_axis37_modifier(modifier_stack, axis37_mode, axis7_active, axis32_active, axis25_active):
    """
    axis37_mode: 'INACTIVE' | 'LONG_CROWD' | 'SHORT_CROWD'
    """
    # Axis 25 veto: suppress axis 37 entirely during liquidation cascade
    if axis25_active or axis37_mode == 'INACTIVE':
        return modifier_stack

    # Compute N_eff deflation from correlated co-active axes
    deflation = 1.0
    if axis7_active:
        deflation *= 0.82   # Tier C: rho(37,7) approx 0.70
    if axis32_active:
        deflation *= 0.96   # Tier B: rho(37,32) approx 0.30

    if axis37_mode == 'LONG_CROWD':
        # SUPPRESS: cap all AMPLIFY modifiers at floor (tightened by co-activation)
        floor = 0.88 - (1 - deflation) * 0.04  # co-activation tightens floor slightly
        for key in modifier_stack:
            if modifier_stack[key] > 1.00:
                modifier_stack[key] = max(floor, modifier_stack[key] * deflation)

    elif axis37_mode == 'SHORT_CROWD':
        # AMPLIFY: uplift entry confidence, deflated by co-activation
        uplift_scalar = 0.65 * deflation
        for entry in modifier_stack.get('pending_entries', []):
            entry['confidence'] = min(1.20, entry['confidence'] * (1 + uplift_scalar))

    return modifier_stack
```

**3-way N_eff (axes 7 + 32 + 37 simultaneously active):**
ρ̄(7,32) ≈ 0.50; ρ̄(7,37) ≈ 0.70; ρ̄(32,37) ≈ 0.30 → N_eff ≈ 2.0 — treat 3 co-active as 2 independent.

---

## N_eff Correlation Table

| Correlated axis | Signal name | ρ estimate | Pair N_eff | Tier | Composite action |
|---|---|---|---|---|---|
| axis 7 | funding-rate-crowding-reversal | 0.70 | 1.34 | C | Deflate joint confidence 0.82× when co-active |
| axis 32 | cross-exchange-funding-divergence | 0.30 | 1.83 | B | Deflate joint confidence 0.96× when co-active |
| axis 25 | liquidation-cascade-regime-signal | — | gate (veto) | — | Suppress axis 37 entirely when axis 25 active |

**Absorption ruling:** ρ = 0.70 < 0.80 threshold → axis 37 justified standalone. Distinct from axis 7 on: data source (Ethena aggregate vs Binance single-venue), frequency (~6–15/yr vs ~20–30/yr), duration filter (calibrated multi-period vs single 8h extreme).

---

## Academic Anchors

| # | Source | Relevance |
|---|--------|-----------|
| 1 | **Hasu & Lin (2025) SSRN 5230603** "Funding Rates as Sentiment Proxies in Crypto" | Primary: aggregate weighted funding has better OOS predictive power than single-venue. Direct validation of axis 37 aggregation method. |
| 2 | **Delphi Digital (2024)** "Ethena as Macro Funding Indicator" | Practitioner: ρ(aggregate_funding, 2-week BTC returns) = −0.35 on 18mo data; directional MODE_A hypothesis basis. |
| 3 | **Ethena Labs (2024)** "The Internet Bond: Yield Source Composition" | Primary: official mechanism docs; confirms portfolio-weighted funding is publicly disclosed daily via Dune dashboard. |
| 4 | **Coinglass Funding Index** (ongoing) | Data source: ρ > 0.95 with Ethena disclosed rate empirically. Cross-validation input for G_DATA_37. |
| 5 | **Makarov & Schoar (2020, JFE)** "Trading and Arbitrage in Cryptocurrency Markets" | Academic: establishes cross-exchange arbitrage convergence dynamics; grounds the advantage of multi-venue aggregate funding over single-venue as signal. |
| 6 | **McLean & Pontiff (2016, JF)** "Does Publishing Research Destroy Stock Return Predictability?" | Methodological: AP_E crowding gate — post-discovery IS→OOS degradation expected ~25–50%; IS Sharpe target ≥ 1.90 → live target ≥ 1.20 (McLean-Pontiff adjustment). |

---

## Failure Mode Taxonomy (FM1–FM8)

**FM1** (carried): Liquidation cascade coercion — cascade-driven funding is involuntary; inverts the signal. **Mitigation**: axis 25 veto (formalised in co-activation code).

**FM2** (carried): Ethena portfolio concentration drift — USDe exposure drifts to one venue, distorting disclosed rate. **Mitigation**: cross-check Ethena vs Coinglass; suppress if disagreement > 10%.

**FM3** (carried): USDe redemption stress — Ethena unwinds perp shorts during large redemptions; distorts funding for hours. **Mitigation**: suppress when USDe market cap delta > 5%/24h.

**FM4** (carried): Fed/SOFR regime drift — neutral funding level shifts upward with risk-free rate changes. **Mitigation**: P85/P15 rolling 365-day thresholds adapt automatically (formalised at intermediate).

**FM5** (carried): Venue-specific funding corner — one venue extreme while others neutral. **Mitigation**: quorum rule (Binance + ≥2 others) blocks single-venue dominance.

**FM6** (carried): Correlated overlap with axis 7 — both fire simultaneously from same mechanism. **Mitigation**: C-tier deflation 0.82× (formalised at intermediate).

**FM7** (NEW): McLean-Pontiff crowding degradation — as Ethena's public funding data becomes a widely-traded signal post-2026, edge decays. **Mitigation**: AP_E gate — rolling 20-trade WR below OOS floor → reduce confidence_base by 0.10; sustains 20 more trades below floor → retire mode.

**FM8** (NEW): USDe market cap feedback loop — at large scale (>3% of total BTC+ETH OI), Ethena's own daily hedge rebalancing is large enough to generate the funding signal it's measuring; causality reverses. **Mitigation**: monitor USDe_market_cap / (BTC_OI + ETH_OI); if > 3%, flag FM8 and reduce confidence_base by 0.15.

---

## WR Ladder

| Mode | IS target | Min n | OOS floor | AP trigger |
|------|-----------|-------|-----------|------------|
| MODE_A (LONG_CROWD → SUPPRESS) | WR ≥ 58% | 50 | 52% | AP_A: WR ≤ 48% rolling 50 trades → retire MODE_A |
| MODE_B (SHORT_CROWD → AMPLIFY) | WR ≥ 62% | 30 | 55% | AP_B: WR ≤ 50% rolling 30 trades → retire MODE_B |

*WR definition: MODE_A = % suppressions where BTC/ETH declined ≥2% within 72h of activation; MODE_B = % amplifications where directional entry resolved in target direction vs no-axis baseline.*

---

## Deployment Gate Sequence

| Gate | Requirement | Status |
|------|-------------|--------|
| **G_DATA_37** | Ethena Dune scraper OR Coinglass Funding Index API + 4-venue disaggregation in `swarm/external_data.py`; est. ~2 days | **PENDING** |
| **G1_37A** | MODE_A: WR delta ≥ +1.5pp vs baseline; n ≥ 50; duration calibration selected | PENDING (needs G_DATA_37) |
| **G1_37B** | MODE_B: IS WR ≥ 62%; n ≥ 30; duration calibration selected | PENDING |
| **G1_37C** | Persistence gate: calibrated duration holds in walk-forward (F-test p < 0.10) | PENDING |
| **INDEP_37** | ρ(37,7) measured on live paper: 0.60–0.79 → maintain standalone; ≥ 0.80 → AP_C | PENDING |
| **G2_37** | CPCV+DSR 9-cell: duration_bars ∈ {24h,32h,48h} × percentile_threshold ∈ {P80,P85,P90}; K=5; centroid (32h, P85) DSR ≥ 0.50; IS Sharpe ≥ 1.20 | PENDING |

---

## Anti-Prim Gates

| Gate | Trigger | Action |
|------|---------|--------|
| **AP_A** | MODE_A live WR ≤ 48% (rolling 50 trades) | Retire MODE_A; axis 37 → MODE_B-only |
| **AP_B** | MODE_B live WR ≤ 50% (rolling 30 trades) | Retire MODE_B; axis 37 → MODE_A-only |
| **AP_C** | Empirical ρ(37,7) ≥ 0.80 sustained 90d paper-trading | Absorption review: merge axis 37 into axis 7 as Tier D (aggregate) mode; retire standalone |
| **AP_D** | Binance BTC perp OI share < 30% (structural shift) | Suspend; recalibrate VENUE_WEIGHTS; re-run G1_37A/B before re-activating |
| **AP_E** | Rolling 20-trade WR below OOS floor (either mode) | McLean-Pontiff flag: reduce confidence_base 0.10; if continues 20 more trades → retire mode |

---

## Conditions Log Entry

- **Works when (MODE_A — LONG_CROWD):** Aggregate volume-weighted perpetual funding (Binance 45% + OKX 28% + Bybit 22% + Gate.io 5%) ≥ P85 rolling 365-day for ≥ calibrated_duration_A; Binance + ≥2 venues confirming; axis 25 NOT active; USDe cap delta < 5%/24h; Ethena vs Coinglass disagreement < 10%. Applies SUPPRESS cap 0.88× on AMPLIFY modifiers.
- **Works when (MODE_B — SHORT_CROWD):** Same quorum; aggregate ≤ P15 for ≥ calibrated_duration_B; same veto conditions. Applies AMPLIFY uplift (0.65× deflated by co-activation) on pending entries; composite cap 1.20×.
- **Fails when:** Liquidation cascade active (FM1; axis 25 veto); USDe redemption stress >5% cap delta (FM3); venue quorum fails (FM5; <Binance + 2 others confirming); ρ(37,7) ≥ 0.80 empirically (AP_C); USDe cap > 3% of BTC+ETH OI (FM8); crowding degradation (FM7/AP_E).
- **Last validated:** never (RESEARCH elevation — cycle 1, 2026-04-24; 6 academic anchors; G_DATA_37 external API PENDING ~2 days; all G1/G2 empirical gates PENDING; DRY_RUN)
