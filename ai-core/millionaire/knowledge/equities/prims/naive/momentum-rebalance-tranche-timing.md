---
name: Momentum Strategy Rebalance Tranching to Reduce Timing Luck
id: momentum-rebalance-tranche-timing
vertical: equities
sophistication: naive
impact: 2
confidence: 4
ease: 4
tags: [rebalance-timing, rtl, momentum, execution, tranching, portfolio-construction]
source: QuantPedia — The Tranching Dilemma, Zarattini & Pagani (Apr 20 2026)
---

## Hypothesis

In concentrated momentum rotation strategies, the specific calendar date chosen for rebalancing drives meaningful return dispersion independent of signal quality. This Rebalance Timing Luck (RTL) is a structural execution noise source. Splitting capital into N weekly tranches staggered across the month reduces RTL dispersion by ~40–60% without changing the underlying signal.

## Setup → Trigger → Reaction

**Setup:** Concentrated equity momentum strategy (top-decile 12-1, 10–20 names) with single monthly rebalance date.

**Trigger:** Rebalance date coincides with high-volatility window — FOMC, earnings cluster, month-end dealer positioning — amplifying or destroying that month's signal capture purely due to calendar coincidence.

**Reaction:** Arbitrary timing creates large annual return dispersion across otherwise identical strategies. Splitting into 4 weekly tranches (25% each) reduces this dispersion because no single rebalance event dominates.

## Signals

- This is an execution/construction improvement, not an alpha signal. No entry signal.
- Secondary diagnostic: return standard deviation across backtest seeds with different rebalance dates quantifies current RTL exposure.

## Falsification

- False if 4-tranche strategy does not reduce annual return standard deviation across rebalance seeds vs single-date strategy over 10+ year backtest.
- False if transaction cost drag from 4x rebalance frequency exceeds variance-reduction benefit net of costs at realistic commission levels.

## Data Sources

- Daily price data only (CRSP, Yahoo Finance, or any liquid equity universe)
- No additional data sources required

## Regime Dependence

Minimal — RTL is a structural artifact of fixed-date rebalancing that exists across regimes. Effect amplifies in high-vol regimes where single-day price swings are larger, making the tranche benefit more pronounced.

## Agents Involved

- **Momentum strategy operators**: the agent whose fixed-date execution creates RTL
- **Month-end rebalancers and window dressers**: institutional flows spiking volatility around calendar dates, amplifying RTL
- **Short-term arbitrageurs**: partially offset month-end distortions but not fully at daily frequency
