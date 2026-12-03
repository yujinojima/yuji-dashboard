---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T16:57:56+10:00
cycle: 1
status: SUPERSEDED — sophisticated elevation analyst-freqtrade-cycle-1, 2026-04-24
superseded_by: sophisticated/cdd-dormancy-flow-regime.md
---

Committed. Here is the cycle output:

---

## Prim: cdd-dormancy-flow-regime
**Level:** intermediate (elevated from naive, cycle 1, 2026-04-24)
**Project:** freqtrade
**Axis:** 39 (proposed — next free after axis 38 hawkes-reflexivity-regime)
**Parent:** naive/cdd-dormancy-flow-regime

---

### Rule

```
DISTRIBUTION_REGIME → SHORT BTC/ETH 4h:
  CDD_90_clean > percentile_90_365d  (≥ 3 consecutive daily bars)
  AND Dormancy_Flow_7d > MA_365 × 1.5
  AND NOT miner_fraction_veto (miner_CDD / total_CDD < 0.30)
  AND NOT etf_custodian_spike_veto (ETF_CDD / total_CDD < 0.20)
  confidence = clamp(0.50, 0.80, 0.65 + extremity × 0.20 + duration_days/30 × 0.10)

ACCUMULATION_REGIME → LONG BTC/ETH 4h:
  CDD_90_clean < percentile_10_365d  (≥ 14 consecutive daily bars)
  AND Dormancy_Flow_7d < MA_365 × 0.50
  confidence_base = 0.60

TRANSITION_REGIME → NO SIGNAL (CDD between 10th–90th percentile)

# Axis-18 concordance modifier (applied post-regime-determination):
concordant  → confidence × 1.15
discordant  → confidence × 0.80  (floor 0.50)
neutral     → no change
```

### 4 Structural Advances

| # | Advance | Key mechanism |
|---|---------|---------------|
| 1 | **Three-state regime** with percentile-relative thresholds (rolling 365d) | Adapts to halving-cycle CDD shifts; transition zone eliminates mid-regime noise |
| 2 | **ETF-AP contamination gate** — custodian blacklist (Coinbase Custody, Fidelity Digital); veto if contamination > 20% | Makes signal valid post-Jan 2024 ETF launch |
| 3 | **Axis-18 concordance modifier** (+15% / −20%) | Formalises Woo (2020): CDD leads MVRV confirms; ρ(39,18) ≈ 0.30 |
| 4 | **Miner CDD segregation gate** (30% fraction veto; Miner Outflow Multiple proxy) | Removes Q4-2022 miner capitulation, FTX, LUNA false positives |

### Evidence
- Liu & Tsyvinski (2021 JF) — LTH cohort cross-sectional predictor (top-tier anchor)
- Härdle, Harvey, Reule (2020, peer-reviewed) — Dormancy Flow systematic timer
- Jegadeesh (1990 JFE) — 2-6 week lead-lag reversal grounding
- Glassnode (LUNA 2022; Apr 2021 top) — primary-source episode documentation
- Woo (2020) — CDD leading / MVRV confirming
- CryptoQuant aged-supply — independent replication

### Deployment Gate Sequence
`G_DATA_39` (BLOCKING — Glassnode Tier 2: `cdd_90_day`, `dormancy_flow`, `miners_outflow_multiple`) → G1_39A (DISTRIBUTION WR delta ≥+2pp; n≥20) → G1_39B (ACCUMULATION; n≥15) → G1_39C (ETF gate reduces FP rate post-2024) → G1_39D (concordance modifier +1pp WR) → G1_39E (miner veto removes ≥3 known false positives) → INDEP_39 → G2_39 (9-cell CPCV+DSR: pctl_threshold ∈ {85,90,95} × dormancy_mult ∈ {1.3,1.5,1.8}; centroid DSR ≥ 0.50)

### Path to Sophisticated
1. LTH velocity model (δCDD/δt acceleration gate — fire earlier in distribution episode)
2. Halving-relative rolling percentile (normalise by cycle position year 1-4)
3. CPCV+DSR 9-cell formal plateau
4. Academic anchor specifically validating the 2-6 week lead-lag claim

### Conditions Log Entry
- **Works when:** BTC/ETH; mid-to-late expansion (DISTRIBUTION) or contraction (ACCUMULATION); no exchange-hack confounds; ETF contamination < 20%; miner outflow below coercion gate; axis 18 concordant or neutral
- **Fails when:** Altcoins (insufficient LTH depth); custody movements from hacks/bankruptcies; ETF AP contamination unfiltered post-2024; miner bear-market coercion; axis-18 discordant
- **Last validated:** never (intermediate elevation — cycle 1, 2026-04-24; G_DATA_39 BLOCKING; DRY_RUN)
