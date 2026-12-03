---
name: Risk-Sensitive Specialist Routing for ETF Volatility Forecasting
id: risk-sensitive-volatility-specialist-routing
vertical: equities
sophistication: sophisticated
tags: [volatility, regime, routing, ensemble, etf, options, position-sizing]
sources: [ETF daily prices, VIX, realized variance]
created: 2026-04-22
cycle: 20260422T132120Z
novelty: 3
evidence: 3
testability: 4
---

## Hypothesis
A mixture-of-specialists framework — using online risk-sensitive performance evaluation and state-dependent gating — outperforms any single volatility forecasting model across calm and stressed ETF market regimes. State-dependent gating selects the highest-risk-adjusted specialist for current regime, validated on 6-ETF daily panel in rolling walk-forward design.

## Setup → Trigger → Reaction
- **Setup:** Train K volatility forecasting specialists (e.g., GARCH, HAR-RV, LSTM, EGARCH, implied vol). For each specialist, track an online risk-sensitive performance score (Sharpe-weighted QLIKE loss) per regime label (calm = VIX z-score < 0, stressed = VIX z-score ≥ 0). Update scores daily with exponential decay.
- **Trigger:** Daily market open. Classify regime (calm/stressed). Gate selects specialist with highest current-regime risk-adjusted score.
- **Reaction:** Use routed specialist volatility forecast for position sizing in options/vol strategies. Scale gross ETF exposure inversely proportional to predicted annualized volatility. Hedge options delta using routed vol for pricing.

## Agents Involved
- **Volatility specialists** — domain-specific forecasters each calibrated to a regime
- **Gating mechanism** — online learner continuously updating specialist weights from realized performance
- **Options market makers** — implied vol surface that the routed forecast competes against (cheapness signal when routed forecast < implied)

## Signals
1. Routed specialist volatility point forecast (primary)
2. Regime classification label (calm/stressed) driving gate selection
3. Cross-specialist forecast dispersion (high dispersion = forecast uncertainty, reduce position size)
4. Routed forecast vs VIX spread (negative = vol underpriced in options market)

## Falsification
- Null: routed ensemble QLIKE/MAE not statistically lower than best single specialist in OOS rolling walk-forward. Testable via Diebold-Mariano test on 6-ETF panel.
- Replication: apply to SPY, QQQ, IWM, GLD, TLT, EEM with public daily data; walk-forward window ≥ 2 years.

## Data Sources
- ETF daily close prices (Yahoo Finance: SPY, QQQ, IWM, GLD, TLT, EEM)
- VIX daily close (CBOE via Yahoo ^VIX)
- Realized variance: 5-min intraday bars (TAQ, Refinitiv, or IEX Cloud)

## Regime Dependence
Core value is regime-aware routing. Degrades to single-model in stable low-volatility trending markets. Outperformance concentrates during regime transitions (calm→stressed, stressed→recovery). Regime gate (VIX z-score threshold) must be re-calibrated periodically as volatility distribution shifts.
