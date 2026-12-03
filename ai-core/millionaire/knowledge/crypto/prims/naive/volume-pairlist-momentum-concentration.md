---
name: Volume-Pairlist Momentum Concentration
vertical: crypto
sophistication: naive
version: 1.0.0
source: github/iterativv/NostalgiaForInfinity
date: 2026-04-24
tags: [momentum, volume, pairlist, portfolio-selection]
impact: 3
confidence: 3
ease: 4
---

## Hypothesis

High-volume crypto pairs concentrate market-maker and momentum-trader activity, producing tighter spreads and more reliable multi-signal entry conditions. Dynamically rotating into the top 40–80 USDT pairs by 24h exchange volume maximises exposure to pairs where agent reactions are predictable and liquid.

## Setup → Trigger → Reaction

- **Setup**: Exchange volume pairlist refreshes on a rolling 24h window; top 40–80 USDT-quoted pairs ranked by volume. Leveraged tokens (*BULL, *BEAR, *UP, *DOWN) blacklisted. Stake is unlimited (position-sizing driven by open-trade count, not fixed lot).
- **Trigger**: A pair's volume rank rises into the eligible top-N — new entrants signal rising agent concentration on that instrument.
- **Reaction**: Market makers tighten spreads; momentum agents enter; signal-to-noise ratio on 5m indicators improves. Technical entry signals (RSI, EMA cross, Bollinger squeeze) become more reliable because order flow is denser.

## Agents Involved

- Market makers: concentrate where volume is highest → tighter spreads, reliable fills
- Momentum traders: chase high-volume moves → amplify entry signal quality
- Retail: follow volume heatmaps → provide exit liquidity on mean-reversion leg

## Signals

1. 24h exchange volume rank per pair (primary — pair must rank in top 40–80 USDT markets)
2. Volume pairlist position change: new entry into top-N signals rising agent concentration

## Falsification

- Prim fails if top-volume pairs do not produce statistically superior Sharpe vs random pair selection over a 90-day freqtrade backtest on 5m USDT pairs
- Prim fails if 5m entry signal precision is not at least 3 pp higher in top-20 vs bottom-20 volume pairs

## Data Sources

- Exchange REST API: 24h volume per pair (Binance, Bybit, OKX USDT spot/perp markets)
- Freqtrade VolumePairList plugin (native — no extra infrastructure required)
- L2 orderbook snapshot for spread validation

## Regime Dependence

None — naive single-signal prim. Degrades during low-volume holiday or weekend periods when volume ranking loses discriminatory power. No regime gate required.
