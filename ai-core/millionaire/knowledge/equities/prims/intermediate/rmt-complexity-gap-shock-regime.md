---
name: RMT Complexity Gap Shock Regime Detector
id: rmt-complexity-gap-shock-regime
vertical: equities
sophistication: intermediate
impact: 3
confidence: 3
ease: 3
source: "Mukhia et al. (2026) arxiv:2604.19107 — Random Matrix Theory complexity gap, G5 markets"
date_added: 2026-04-23
status: active
---

## Hypothesis

Exogenous shocks (tariff events, pandemics, geopolitical crises) imprint a consistent three-phase structural signature on equity correlation matrices. Complexity gap = λ_max_normalized − ρ̄ (average pairwise correlation) quantifies this. Phase sequence: (1) normal — gap stable at baseline; (2) shock onset — gap widens sharply; (3) recovery — gap narrows. Validated across 2025 US tariff event, COVID-19, and multiple prior G5 crises. Provides a regime conditioning signal for position sizing and correlation-hedge activation.

## Setup → Trigger → Reaction

- **Setup:** Rolling 60-day correlation matrix of 200+ large-cap equities; normalize largest eigenvalue (λ_max / N); compute average pairwise correlation ρ̄; complexity gap = λ_max_norm − ρ̄.
- **Trigger:** Complexity gap z-score (252-day rolling normalization) crosses +1.5σ — shock onset phase confirmed.
- **Reaction:** Risk-parity and vol-targeting agents mechanically de-risk in correlated fashion, amplifying structural change and extending the shock phase; short-correlation strategies lose, long-correlation hedges (VIX calls, cross-asset safe havens) gain.

## Agents Involved

- **Risk parity funds:** mechanically reduce exposure when realized correlation spikes
- **Vol-targeting strategies:** reduce leverage as portfolio variance rises
- **Systematic trend followers:** trend signals degrade in high-correlation regime
- **Flight-to-quality flows:** uniform rotation out of equities elevates pairwise correlation, sustaining the shock phase

## Signals

1. **Complexity gap:** λ_max_normalized − average_pairwise_correlation (daily)
2. **Gap z-score:** rolling 252-day normalization
3. **Phase classifier:** z > 1.5 → shock onset; z < −0.5 → recovery; else → normal
4. **Position multiplier:** shock onset 0.3×, recovery 0.7×, normal 1.0×

## Falsification

- Three-phase pattern absent in ≥ 3 of the next 5 documented exogenous shocks
- Simple realized correlation spike (ρ̄ > 0.6) provides equivalent or superior regime detection
- Phase classification predicts drawdown continuation at ≤ 50% (chance level)

## Data Sources

- Daily return matrix: CRSP / Bloomberg 200+ stocks
- Eigenvalue decomposition: numpy.linalg.eigh or scipy.linalg
- Shock event log: FRED recession indicators, VIX spike events > 35

## Regime Dependence

- Signal is itself a regime detector — it self-conditions
- Endogenous crises (liquidity cascades, margin calls) produce a different gap evolution pattern and may trigger false positives vs exogenous template
- Validated across G5 but global synchronization in major shocks reduces per-market differentiation — treat as unified signal not per-country
