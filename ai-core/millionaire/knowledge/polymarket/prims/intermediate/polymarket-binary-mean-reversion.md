---
name: Polymarket Binary Contract Mean-Reversion
id: polymarket-binary-mean-reversion
vertical: polymarket
sophistication: intermediate
impact: 3
confidence: 3
ease: 3
tags: [mean-reversion, binary-contracts, polymarket, prediction-markets]
source: QuantPedia — Exploiting Mean-Reversion in Decentralized Prediction Markets (Apr 17 2026)
---

## Hypothesis

Binary outcome contracts on Polymarket exhibit short-term mean-reversion: retail and emotionally-driven order flow temporarily pushes prices away from calibrated fair value, and informed bettors subsequently correct the mispricing. Effect is strongest on low-entropy contracts where the underlying probability is stable over weeks.

## Setup → Trigger → Reaction

**Setup:** Identify binary contracts with stable underlying event probability — multi-month geopolitical questions, slow-moving cultural markets. Compute rolling 24h VWAP as fair-value anchor. Monitor all open contracts via Polymarket CLOB API.

**Trigger:** Contract price deviates >N% from 24h VWAP within a 1–4 hour window, driven by news spike, social-media sentiment burst, or whale single-order impact.

**Reaction:** Calibrated bettors and arbitrageurs fade the overreaction. Price reverts toward fair value within 6–48 hours as liquidity normalises. Paper documents this across three contract archetypes: quasi-risk-free, medium-risk speculative, and high-risk speculative.

## Signals

- 24h VWAP deviation (primary entry signal)
- Order-flow imbalance: bid vs ask side pressure ratio
- Contract category: quasi-risk-free vs speculative (modulates position sizing)
- Volume spike vs 7-day baseline (confirms trigger, not signal independently)

## Falsification

- False if price deviation does not revert within 48h on a statistically significant sample across contract categories.
- False if edge concentrates only in near-expiry contracts (convergence-to-resolution arb, not mean-reversion).
- False if Sharpe <0.5 net of Polymarket fees (2% on winnings) over 6-month live test.
- Test: equal-weight portfolio of faded deviations stratified by contract category; compare Sharpe by stratum.

## Data Sources

- Polymarket CLOB REST API (price history, order book depth)
- Gamma Markets historical fills
- Contract metadata: category, resolve date, current volume

## Regime Dependence

Not fully characterised. Hypothesis: effect weakens when aggregate Polymarket liquidity is thin (wide spreads eat mean-reversion profit). Likely strengthens after high-profile news events that trigger retail overreaction. Paper's contract sample is narrow — generalisability to full contract universe unverified. Flag for regime-detector.

## Agents Involved

- **Retail sentiment traders**: trigger deviation via impulsive buying/selling on breaking news
- **Informed/calibrated bettors**: counter-party restoring fair value; the edge source
- **Market makers**: may widen spreads during high-vol windows, increasing mean-reversion cost and reducing net edge
