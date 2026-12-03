---
name: liquidity-sweep-reversal-ote
vertical: crypto
sophistication: intermediate
tags: [liquidity, sweep, OTE, market-structure, multi-timeframe, ICT, stop-hunt]
sources:
  - url: https://github.com/yeboster/liquidity-sweep-freqtrade
    type: implementation
    date_accessed: 2026-04-25
    conflict_of_interest: none
created: 2026-04-25
cycle_id: 20260425T011703Z
---

## Hypothesis

Retail stop-loss clusters accumulate above swing highs and below swing lows. Institutional order flow systematically sweeps these pools before reversing to fill at optimal trade entry (OTE) zones — typically the 61.8–79% Fibonacci retracement of the prior impulse. Detecting the sweep candle closing back inside the prior range triggers a high-probability reversal entry aligned with the institutional direction.

## Setup → Trigger → Reaction

**Setup:** Multi-timeframe analysis (1H anchor, 5m/15m execution) identifies a clear swing high/low with visible liquidity above/below. OTE zone pre-calculated at 61.8–79% Fibonacci retracement of the last significant impulse leg.

**Trigger:** On the lower timeframe, price wicks beyond the swing high/low (sweeping stops), then closes back inside the prior range within the same candle or the next.

**Reaction:** Retail stops are absorbed. Price pulls into the OTE zone where institutional limit orders are filled, then continues directionally opposite the sweep. Entry at OTE confirmation.

## Signals

1. **Pivot sweep detection** — wick beyond 1H swing high/low that closes back inside on 5m/15m
2. **OTE zone proximity** — price retraces into 61.8–79% Fibonacci band post-sweep
3. **Higher-timeframe bias** — 4H trend direction gates trade direction (only fade sweeps that align with HTF structure)

## Falsification

- If confirmed sweeps fail to reach OTE zone > 40% of the time, setup structure is invalid
- If post-OTE entries do not achieve > 55% win rate after spread on a held-out test set, no edge demonstrated
- Test on top-10 USDT perp pairs, 2022–2025, minimum 300 sweep events across assets

## Data Sources

- OHLCV 5m + 1H candles (Binance, Hyperliquid, Bybit)
- No alternative data required — pure price action derivation

## Regime Dependence

- **Range / accumulation regime**: highest frequency and reliability; institutional positioning most active around range extremes
- **Parabolic trending regime**: sweeps occur but OTE zones are skipped by momentum; suppress signal
- **News-driven spike**: false sweeps dominate; gate signal ±30 min around scheduled macro events
