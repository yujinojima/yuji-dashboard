---
name: Factor MAX Return as Factor Timing Signal
id: factor-max-timing
vertical: equities
sophistication: intermediate
impact: 3
confidence: 3
ease: 2
tags: [factor-timing, factor-max, lottery-effect, rotation, expected-return]
source: Alpha Architect — Factor MAX and Predictable Factor Returns, Wang & Zeng Dec 2025 (posted Apr 10 2026)
---

## Hypothesis

The maximum single-period return of a factor (Factor MAX) over a trailing window negatively predicts that factor's near-term forward returns. High Factor MAX signals lottery-like investor excitement — retail overpays for the factor, compressing subsequent returns. Low Factor MAX factors are underappreciated and outperform going forward. Enables tactical monthly factor rotation.

## Setup → Trigger → Reaction

**Setup:** For each factor (value, momentum, quality, size, low-vol), compute MAX daily return over trailing 21-trading-day window using factor ETF proxies or long/short factor return series. Rank factors by MAX at month-end.

**Trigger:** Factor crosses into top-quintile MAX ranking — overheat signal. Factor crosses into bottom-quintile MAX ranking — undervaluation signal.

**Reaction:** High-MAX factors experience return mean-reversion as retail enthusiasm fades and systematic allocators rebalance away. Low-MAX factors attract institutional inflows as performance-chasing capital rotates toward recent winners, lifting underweighted exposures.

## Signals

- Factor MAX: maximum daily return over trailing 21-day window (primary)
- Factor 12-1 momentum: confirming or conflicting signal for regime context
- Cross-sectional factor return dispersion: regime filter (high dispersion amplifies MAX effect)

## Falsification

- False if long bottom-quintile MAX / short top-quintile MAX factor portfolio does not generate positive alpha net of costs over 3+ year out-of-sample period.
- False if MAX effect is subsumed by factor momentum (12-1) after multi-variate regression.
- False if monthly turnover costs exceed gross alpha in live-cost simulation.
- Test: monthly quintile portfolios of U.S. equity factors sorted by MAX; measure 1-month forward returns, 1995–2025.

## Data Sources

- Kenneth French Data Library (daily factor returns)
- AQR factor library (alternative)
- ETF proxies for live execution: IWD (value), MTUM (momentum), USMV (low-vol), QUAL (quality), IWM (size)

## Regime Dependence

Not characterised by source paper across macro regimes. Hypothesis: weakens in strong trending markets where factor momentum dominates reversion dynamics. Likely strongest in mean-reverting / range-bound equity environments. Regime detector should test bull/bear/high-vol splits.

## Agents Involved

- **Retail and thematic ETF investors**: chase high-MAX factors (lottery buyers), creating temporary overvaluation
- **Systematic factor allocators**: rebalance periodically away from overheated factors, providing correction
- **ETF flows**: amplify both overheating (inflows to hot factors) and correction (outflows as returns disappoint)
