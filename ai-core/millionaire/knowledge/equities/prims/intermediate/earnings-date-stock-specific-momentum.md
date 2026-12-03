---
name: Earnings-Date Stock-Specific Momentum
id: earnings-date-stock-specific-momentum
vertical: equities
sophistication: intermediate
tags: [momentum, earnings, PEAD, idiosyncratic, post-earnings-drift, stock-specific]
source: "Alpha Architect — 'The Many Facets of Stock Momentum: Distinguishing Factor and Stock Components' (Apr 2026)"
date_distilled: "2026-04-26"
impact: 3
confidence: 3
ease: 3
ice: 27
---

## Hypothesis

A durable stock-specific momentum component exists, orthogonal to factor/sector momentum, anchored in how stocks price-react to firm-level news at earnings dates. Residualizing the earnings-date return against contemporaneous factor returns isolates this idiosyncratic component, which generates persistent drift over 1–3 months with lower crowding risk than factor-driven momentum because it is driven by idiosyncratic information diffusion rather than factor herding.

## Setup → Trigger → Reaction

**Setup:** Stock approaches quarterly earnings announcement. Compute residualized earnings-date return: raw E+0 to E+2 return minus contemporaneous FF5+UMD factor returns, isolating the stock-specific information component from the factor noise.

**Trigger:** Earnings date passes; idiosyncratic return exceeds (or falls below) threshold. Long signal on large positive residual; short signal on large negative residual.

**Reaction:** Idiosyncratic information embedded in the earnings reaction diffuses through the market over 1–3 months independently of factor trends during the holding period, exhibiting lower correlation to the standard UMD factor than classical PEAD.

## Agents Involved

- **Institutional analysts**: initial price reaction reflects analyst revisions and institutional re-positioning — fast but incomplete; leaves residual drift
- **Retail momentum followers**: pile in after the initial move with a lag, extending the drift over weeks
- **Factor/quant funds**: may rotate away from earnings-reaction stocks that conflict with current factor exposure, creating systematic underreaction that persists
- **Short sellers**: suppress or delay positive drift on beats; accelerate drift on misses via put buying pressure

## Signals

1. **Idiosyncratic earnings return**: raw E+0 to E+2 return residualized against contemporaneous FF5+UMD factor returns — primary signal
2. **EPS surprise magnitude (SUE)**: standardised unexpected earnings — optional confirmation; required for falsification check against pure PEAD
3. **Signal window**: 1–3 month holding period captures stock-specific drift; avoid 12-month window which conflates factor and idiosyncratic components
4. **Idiosyncratic variance share**: rolling R² — signal strongest when stock-specific variance exceeds 60% of total universe variance; gate on this

## Falsification

- If residualized idiosyncratic earnings return has no predictive power for next-1-month returns after controlling for SUE, hypothesis fails
- If alpha disappears after controlling for standard PEAD (SUE-ranked portfolios), effect is already captured by consensus surprise measures alone — no incremental edge
- If stock-specific alpha is concentrated in micro-cap (where liquidity prevents systematic implementation), the effect is not actionable at scale

## Data Sources

- Earnings calendar: Compustat, FactSet, or open alternatives (Earnings Whispers, SEC EDGAR)
- Daily price and volume: CRSP, Sharadar, or Yahoo Finance
- Factor return series: Fama-French Data Library (public) — FF5 + momentum daily
- Analyst consensus EPS estimates: Bloomberg, Refinitiv, or IBES for SUE falsification check

## Regime Dependence

- **Earnings season clusters (Q1/Q2/Q3/Q4 reporting)**: signal density peaks; stagger entries across reporting dates to avoid concentration risk
- **High macro uncertainty (VIX > 25 during earnings)**: macro factor dominates; idiosyncratic component diluted; reduce position sizing and widen entry threshold
- **Low cross-sectional dispersion (sector returns highly correlated)**: stock-specific drift harder to isolate; confirm via rolling idiosyncratic variance share before deploying
- Sophistication gate: requires daily factor residualization per stock per earnings date — not suitable for naive single-signal implementation
