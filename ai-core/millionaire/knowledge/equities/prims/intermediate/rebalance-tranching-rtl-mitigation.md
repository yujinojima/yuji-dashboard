---
name: Rebalance Tranching — RTL Mitigation
id: rebalance-tranching-rtl-mitigation
vertical: equities
sophistication: intermediate
tags: [portfolio-construction, momentum, factor-rotation, rebalance-timing-luck]
source: "QuantPedia — Zarattini & Pagani, 'The Tranching Dilemma' (Apr 2026)"
date_distilled: "2026-04-26"
impact: 3
confidence: 3
ease: 4
ice: 36
---

## Hypothesis

Splitting a rotation or factor strategy into N equal tranches rebalanced on different calendar days eliminates rebalance timing luck (RTL) — the structural performance dispersion caused by when, not how, a strategy rebalances. The underlying factor/momentum edge is preserved while inter-strategy variance is averaged to near-zero.

## Setup → Trigger → Reaction

**Setup:** A systematic rotation or factor strategy with a single monthly rebalance date. Identical strategies run at different dates show materially different equity curves not from signal quality differences but from price-impact clustering and momentum effects concentrated at the chosen rebalance date.

**Trigger:** Monthly rebalance date arrives for a given tranche (1/N of total capital). Each tranche fires independently on its assigned calendar day.

**Reaction:** Aggregate portfolio performance converges to the strategy's expected value. RTL-driven variance is reduced proportionally to N — empirically 4 tranches yields ~50% variance reduction; 20 tranches ~90%.

## Agents Involved

- **Passive rebalancers**: concentrated month-end buying/selling creates temporary price pressure on the rebalance day
- **Momentum chasers**: pile in post-rebalance signal, amplifying timing dispersion
- **Factor herders**: systematic funds sharing rebalance schedules create predictable, correlated temporary price impact — the source of RTL in the first place

## Signals

1. **RTL dispersion**: standard deviation of strategy returns across N simulated rebalance days — should be high pre-tranching, low post-tranching; measure before deploying
2. **Tranche count N**: 4 (weekly) reduces variance ~50%; 20 (daily) ~90%; diminishing returns beyond 10; balance against transaction cost drag
3. **Intra-month signal autocorrelation**: if underlying signal has high day-to-day autocorrelation, tranching may create partially conflicting positions — verify before deploying

## Falsification

- If tranching increases rather than reduces return dispersion, RTL hypothesis is wrong for this instrument/strategy
- If average return degrades >0.5% annualised vs single-date baseline, tranching destroys edge rather than preserving it
- If signal autocorrelation is high enough to create systematically conflicting tranche positions, strategy is not tranche-compatible and this prim does not apply

## Data Sources

- Daily price data for the underlying equities/ETF universe
- Rebalance calendar per tranche
- QuantPedia: Zarattini & Pagani, "The Tranching Dilemma" (Apr 2026)
- Newfound Research / Corey Hoffstein: original RTL methodology literature (2019–2021) for methodology reference

## Regime Dependence

- **Trending (ADX > 25)**: momentum carries across rebalance windows; RTL impact lower; reduce tranche count to save on transaction costs
- **Range-bound / choppy (ADX < 20)**: RTL variance maximised; use maximum tranche count for full variance reduction
- **High-volatility (VIX > 25)**: intra-month price swings amplify RTL; tranching most valuable; pair with vol-scaled position sizing per tranche
- Not regime-gated (applies broadly across regimes) but magnitude of benefit is regime-dependent
