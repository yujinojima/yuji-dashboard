---
name: liquidation-adl-cascade-fade
vertical: crypto
sophistication: intermediate
tags: [perpetuals, liquidation, ADL, cascade, mean-reversion, hyperliquid]
sources:
  - url: https://github.com/titouannwtt/freqtrade-fork
    type: implementation
    date_accessed: 2026-04-25
    conflict_of_interest: none
created: 2026-04-25
cycle_id: 20260425T011703Z
---

## Hypothesis

When a cluster of perpetual futures positions reaches forced liquidation, the cascade produces a temporary price dislocation that partially reverts within 1–4 candles. ADL (Auto-Deleveraging) events on Hyperliquid amplify this by forcibly closing profitable counter-positions, creating an additional predictable demand shock on the losing side.

## Setup → Trigger → Reaction

**Setup:** Open interest is elevated; significant position clusters sit within 2–5% of current price on the liquidation ladder. A trend-regularity filter confirms the underlying directional bias.

**Trigger:** Price reaches a known liquidation cluster level. Exchange liquidation feed or OI-derived estimate confirms cascade onset. ADL flag activates on exchange-reported event.

**Reaction:** Market makers absorb forced sells (or buys), then fade back toward fair value. DCA entry spread across cascade levels captures the dislocation at progressively better fills.

## Signals

1. **Liquidation proximity** — estimated distance to nearest liquidation cluster derived from exchange OI distribution
2. **TrendRegularityFilter** — confirms directional bias; fade only in trend direction
3. **ADL flag** — exchange-reported ADL events as secondary cascade confirmation

## Falsification

- If price does not revert within 4 candles post-liquidation > 50% of the time, hypothesis is falsified
- If ADL events show no correlation with price dislocation (t-test p > 0.05), signal carries no edge
- Test on BTC-USDT-PERP and ETH-USDT-PERP, 2022–2024, minimum 200 liquidation events

## Data Sources

- Hyperliquid public API: liquidation events, open interest by price level
- Freqtrade OHLCV 5m candles
- Exchange WebSocket: real-time liquidation feed

## Regime Dependence

- **Trending regime**: fade ONLY in trend direction; DCA into longs during uptrend cascades
- **High-volatility / deleveraging regime**: cascades chain and do not revert; suppress signal entirely
- **Low-OI / quiet regime**: insufficient liquidation mass; signal frequency near zero; stand aside
