---
name: earnings-anchored-stock-momentum
description: Stock-specific momentum residual isolated from factor-level drift, anchored to post-earnings-announcement price reactions
type: prim
vertical: equities
sophistication: intermediate
impact: 3
confidence: 3
ease: 3
sources:
  - "Alpha Architect (2026-04-13): The Many Facets of Stock Momentum: Distinguishing Factor and Stock Components"
  - "Alpha Architect (2026-04-20): Durable stock-specific momentum component tied to earnings-date price reactions"
---

## Hypothesis

Standard cross-sectional momentum conflates two components: (1) factor-level drift (value, industry, size tilts) and (2) stock-specific information revealed and partially absorbed around earnings dates. The stock-specific component — isolated by removing factor exposures — is durable, less crowded, and lower-risk than aggregate momentum. Conditioning on post-earnings-announcement price reaction (PEAD) yields a cleaner long/short portfolio with lower factor loadings and comparable or superior returns. Two corroborating Alpha Architect posts reference the same underlying study.

## Setup → Trigger → Reaction

**Setup:** Equity universe with at least 2 earnings announcements in the trailing 12 months per stock, minimum ADV >$5M.

**Trigger:** At each monthly rebalance, compute: (a) factor-adjusted return residual = 12-1 month return minus predicted return from a Fama-French 5F + momentum model; (b) earnings-reaction score = sum of 3-day abnormal returns around the last 2–4 earnings events. Composite rank = weighted average of (a) and (b).

**Reaction:** Long top composite-rank decile, short bottom decile. Monthly rebalance. Scale down positions for stocks with earnings within 5 calendar days of rebalance to avoid event-window entry risk.

## Agents Involved

- **Sell-side analysts**: Consensus revision lags create stock-specific underreaction that feeds PEAD; this is the primary mechanism generating the signal.
- **Factor arbitrageurs**: Crowded into aggregate momentum, not isolating the stock-specific residual — reduces competition for the cleaner signal pool.
- **Passive rebalancers**: Create predictable flows that contaminate factor-level momentum but leave the stock-specific residual comparatively cleaner.

## Signals

| Signal | Direction | Timeframe | Threshold |
|---|---|---|---|
| 12-1m factor-adjusted return residual (FF5) | Long/short rank | Monthly | Top/bottom decile |
| Post-earnings 3-day abnormal return (last 2–4 events) | Composite weight | Per earnings event | >±2% to contribute |
| Factor exposure neutralization | Regression stripping | Monthly | Required for residual calc |
| Upcoming earnings proximity buffer | Position scalar | Per stock | Reduce if <5d to next earnings |

## Falsification

- Factor-residual portfolio IR not statistically different from raw momentum IR over 10+ years → decomposition adds no value.
- PEAD component insignificant after controlling for earnings surprise magnitude (SUE) → signal is just analyst revision, not structural stock-specific component.
- Returns reverse within 3 months post-earnings → "momentum" is post-event mean reversion mislabeled.
- Alpha disappears after controlling for analyst coverage quintile → effect entirely explained by information environment.

## Data Sources

- Equity price and return data (Polygon.io, EODHD, or CRSP)
- Factor betas (Ken French data library or constructed)
- Earnings announcement dates + EPS surprise (Compustat, FactSet, or public earnings calendar APIs)

## Regime Dependence

- **High factor-crowding periods**: Stock-specific residual earns more alpha as factor-level momentum is more contested.
- **Earnings season clustering (Q1/Q3)**: Higher signal density when more stocks have fresh earnings-reaction data within the trailing window.
- **Momentum crash regimes (VIX >35, sharp market reversal)**: Aggregate momentum crashes; stock-specific residual shows lower drawdown but is not immune — apply VIX circuit breaker at 35.
