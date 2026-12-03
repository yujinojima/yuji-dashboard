---
name: RMT Complexity Gap Exogenous Shock Phase Detector
id: rmt-complexity-gap-shock-phase
vertical: equities
sophistication: sophisticated
impact: 4
confidence: 4
ease: 3
source: "Mukhia, Ansari, Nurujjaman (2026) arXiv:2604.19107"
date_added: "2026-04-26"
---

## Hypothesis
During exogenous market shocks, equity return correlation structure follows a consistent three-phase pattern observable via the RMT complexity gap (largest normalized eigenvalue λ_max/N minus average pairwise correlation ρ̄). Validated across COVID-19, 2025 US tariff event, and prior G5 shocks. Phase 2 onset (complexity gap spike) provides a mechanical short signal; Phase 2→3 transition (complexity gap collapse) provides a mean-reversion entry. Trading these transitions generates systematic shock-response alpha.

## Setup → Trigger → Reaction
- **Setup**: Rolling 60-day correlation matrix of G5 or broad index constituents maintained. Complexity gap monitored continuously against its trailing 60-day distribution.
- **Trigger (short)**: Complexity gap z-score crosses +2σ above trailing mean — Phase 1→2 transition. Systemic factor begins dominating; correlated de-risking follows.
- **Trigger (long/reversion)**: Complexity gap z-score drops back below +1σ after a Phase 2 episode — Phase 2→3 transition. Systematic factor receding; idiosyncratic dispersion returning.
- **Reaction**: Phase 2 onset causes institutional de-risking cascade (correlated drawdown). Phase 3 onset reverses as correlations normalize and idiosyncratic recovery trades become dominant.

## Agents Involved
- **Risk parity funds**: forced to de-risk as realized correlation spikes; drives Phase 2 correlated selling
- **Volatility-targeting strategies**: reduce gross exposure into complexity gap spike, amplifying Phase 2
- **Contrarian long/short**: re-enter at Phase 2→3 transition as de-risking flow exhausts
- **Macro/CTA**: may extend Phase 2 if trend-following models confirm shock direction

## Signals
1. Complexity gap = (λ_max / N) − ρ̄ where λ_max = largest eigenvalue of rolling correlation matrix
2. Complexity gap z-score vs. trailing 60-day window
3. Phase state: STABLE (z < 1.0), TRANSITION (1.0–2.0), STRESS (z > 2.0)
4. Eigenvalue decay rate: rate of complexity gap increase signals shock propagation velocity
5. Phase 2→3 confirmation: gap must sustain < +1σ for 3 consecutive days before long entry

## Falsification
- If complexity gap fails to spike > +2σ during objectively identified exogenous shocks (tariff announcements, credit events, COVID onset), the measure lacks sensitivity
- If Phase 2→3 reversion entry produces negative Sharpe on walk-forward (2010–present), the recovery trade is unexploitable after costs
- If complexity gap produces > 3 false positives (spikes without subsequent correlated drawdown) per year, precision is insufficient for directional signals
- Null: complexity gap is a lagged function of realized vol and adds no information beyond VIX

## Data Sources
- Daily returns for G5 index constituents (S&P 500, FTSE 100, DAX, Nikkei 225, CAC 40)
- Minimum 50 stocks for RMT eigenvalue statistics to be valid
- Rolling 60-day correlation matrix (numpy/scipy eigenvalue decomposition)
- Exogenous shock event calendar for backtesting (FOMC surprises, geopolitical, tariff, credit events)

## Regime Dependence
- Signal is exclusively valid in EXOGENOUS_SHOCK regime entry condition — invalid in trending/quiet/endogenous volatility regimes
- Complexity gap baseline must be recalibrated after structural breaks (post-COVID baseline shifted)
- If market is already in active Phase 2, no entry signal — no double-shock detection
- Cross-asset extension (crypto) requires separate calibration; crypto correlation structure may not follow G5 three-phase pattern
