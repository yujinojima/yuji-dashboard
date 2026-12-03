---
name: Factor MAX — Predictable Factor Return Rotation
id: factor-max-predictable-factor-returns
vertical: equities
sophistication: sophisticated
tags: [factor-timing, factor-rotation, MAX-effect, lottery-demand, regime-aware]
source: "Alpha Architect — Wang & Zeng, 'Factor MAX and Predictable Factor Returns' (Dec 2025)"
date_distilled: "2026-04-26"
impact: 4
confidence: 2
ease: 3
ice: 24
---

## Hypothesis

The MAX effect — stocks with the highest single-day return in the trailing month are overpriced by lottery-seeking investors — generalises to the factor portfolio level. Factors with extreme Factor MAX (the maximum single-day return of the factor portfolio over the trailing 21 trading days) exhibit predictable future return patterns over 1–3 month horizons. Tactical rotation underweighting high-Factor-MAX factors captures this predictability above static factor exposure.

## Setup → Trigger → Reaction

**Setup:** Universe of investable factor portfolios (FF5 + momentum, quality, low-vol). Each week: compute Factor MAX per factor = max(daily factor return) over trailing 21 trading days. Cross-sectionally rank all factors by Factor MAX.

**Trigger:** Monthly rebalance: underweight factors in top quintile of Factor MAX (overpriced by lottery demand); overweight factors in bottom quintile (neglected/underpriced). Maintain factor-neutral baseline exposure against benchmark.

**Reaction:** High-Factor-MAX factors revert over subsequent 1–3 months as lottery demand subsides and mean-reversion forces engage. Low-Factor-MAX factors continue or recover. Rotation alpha is generated above the static factor benchmark.

## Agents Involved

- **Retail lottery seekers / factor ETF speculators**: drive overpricing of factor portfolios with recent extreme single-day gains — same demand mechanism as stock-level MAX effect applied at factor level
- **Risk parity and quant factor herders**: amplify Factor MAX by chasing recent factor performance signals systematically; create the demand spike
- **Smart-beta rebalancers**: systematic selling of high-MAX factors as factor valuations stretch; creates the eventual reversal force
- **Institutional discretionary PMs**: tactical factor timing based on macro views; partially correlated with Factor MAX signal — creates noise but confirms signal when views align

## Signals

1. **Factor MAX**: max(daily factor return) over trailing 21 trading days, computed per factor portfolio — primary signal
2. **Factor MAX quintile rank**: cross-sectional rank across all factors (bottom quintile = overweight; top quintile = underweight)
3. **Factor momentum baseline**: 12-2 month factor return — required control; Factor MAX must show marginal predictive power after conditioning on this; reject prim if no marginal power
4. **Factor dispersion**: cross-sectional volatility of factor returns — signal strongest when factors are dispersed; deactivate or reduce weight when all factors move together

## Falsification

- If Factor MAX has no marginal predictive power for factor returns after controlling for 12-2 month factor momentum, the effect is not separable from known predictors — reject
- If alpha is concentrated in non-investable factor portfolios (academic constructs with size limits), the effect is not actionable via ETFs or listed futures
- If the effect has decayed since the Dec 2025 paper sample period (in-sample overfitting confirmed if it vanishes in 2026 live data), reject
- Sharpe improvement vs static factor allocation must exceed 0.3 to justify implementation complexity; validate on out-of-sample 2024–2026 data before live deployment

## Data Sources

- Daily factor return series: Fama-French Data Library (public), AQR Factor Library (public)
- Investable proxies: factor ETFs daily prices — MTUM, VLUE, QUAL, USMV, IWD, IWF, IJR
- Full paper: Wang & Zeng, "Factor MAX and Predictable Factor Returns" (Dec 2025) — SSRN for full methodology and sample-period detail

## Regime Dependence

- **Factor momentum regime (one factor dominates 6+ months)**: Factor MAX signal overwhelmed by factor momentum persistence; reduce Factor MAX weight, increase factor momentum weight in rotation model
- **Factor rotation regime (high cross-factor dispersion, VIX 15–25)**: Factor MAX signal strongest; full weight in rotation model; expected alpha highest in this regime
- **Crisis regime (VIX > 35)**: factor correlations spike; MAX signal degrades; override rotation — default to defensive factors (low-vol, quality) regardless of Factor MAX ranking
- Sophistication gate: requires daily factor return computation, cross-sectional ranking, regime classification, and adaptive weighting — fully automated implementation required; not suitable for manual execution
