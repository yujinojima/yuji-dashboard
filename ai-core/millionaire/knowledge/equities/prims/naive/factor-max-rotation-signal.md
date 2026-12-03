---
name: factor-max-rotation-signal
description: Maximum single-day return of a factor in the trailing month predicts near-term factor underperformance via lottery-demand reversal
type: prim
vertical: equities
sophistication: naive
impact: 3
confidence: 2
ease: 3
sources:
  - "Liyao Wang & Ming Zeng (Dec 2025) via Alpha Architect (2026-04-10): Factor MAX and Predictable Factor Returns"
---

## Hypothesis

The maximum single-day return of a factor within the past month (Factor MAX) predicts near-term factor underperformance via a reversal mechanism. Analogous to the individual-stock MAX effect (lottery demand drives overvaluation and subsequent reversal), Factor MAX captures momentum chasers who pile into factors after extreme single-day spikes. Factors in the top MAX quartile subsequently underperform; factors in the bottom MAX quartile outperform. This enables tactical factor overweight/underweight as a rotation overlay.

## Setup → Trigger → Reaction

**Setup:** Multi-factor equity allocation tracking at least 4 standard factors (value, momentum, quality, low-volatility) with daily long-minus-short return series available.

**Trigger:** At month-end, compute Factor MAX for each factor = maximum daily long-minus-short portfolio return over the trailing 21 trading days. Rank factors by MAX score.

**Reaction:** Underweight factors in the top MAX quartile; overweight factors in the bottom MAX quartile. Apply as a factor-timing overlay on the base factor allocation. Rebalance monthly.

## Agents Involved

- **Factor momentum chasers**: Retail and trend-following institutions that buy into factors after extreme positive days, driving the subsequent reversal.
- **Factor crowding monitors**: Large institutions aware of crowded factor positions; their unwinding amplifies the reversal once extreme-MAX days pass.

## Signals

| Signal | Direction | Timeframe | Threshold |
|---|---|---|---|
| Factor MAX (max daily L/S return, trailing 21d) | Underweight high-MAX factors | Monthly | Top quartile → reduce weight |
| Factor return baseline (12-1m) | Context / complement | Monthly | Standard factor momentum |

## Falsification

- Factor MAX has no predictive power after controlling for factor momentum (12-1m) → adds no information beyond trend.
- Effect reverses: high MAX factors outperform → signal direction wrong.
- Significance does not hold across ≥3 independent factor families → cherry-picked.
- Effect disappears post-2025 publication → rapidly arbitraged away.

## Data Sources

- Daily long-minus-short factor return series (AQR factor library, Ken French data library, or constructed)
- Minimum: 10 years of daily factor returns for reliable MAX distribution calibration

## Regime Dependence

- Effect likely stronger in high-volatility regimes where factor spikes are more extreme and reversal is faster.
- May weaken or reverse in strong trend regimes where factor momentum dominates reversal — apply trend-strength gate.
- **Confidence caveat**: Evidence bar is at minimum threshold (single paper, limited excerpt detail available). Treat as speculative hypothesis until independently replicated or implemented with full paper-level data access.
