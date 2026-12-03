---
name: Liquidity Sweep OTE Reversal
id: liquidity-sweep-ote-reversal
vertical: crypto
sophistication: intermediate
tags: [smart-money, ICT, OTE, liquidity-grab, multi-timeframe, reversal]
novelty: 3
evidence: 2
testability: 4
ice_score: 24
sources:
  - https://github.com/yeboster/liquidity-sweep-freqtrade
date_added: 2026-04-26
---

## Hypothesis

Price sweeps through HTF fractal swing highs/lows (engineered stop-hunts) then reverts to the OTE zone (61.8–78.6% Fibonacci retrace of the sweep candle) with ≥55% hit rate in range-bound and early-trend crypto regimes.

## Setup → Trigger → Reaction

**Setup:** On 4h chart mark the most recent swing high and swing low via 5-bar fractal pivots. Calculate ATR(14, 1h) for volatility context. Mark liquidity pool above swing high and below swing low.

**Trigger:** 1h candle closes beyond swing level by 0.1–0.5× ATR(1h) — confirming a wick + body sweep — then the next 1h candle closes back inside the prior range.

**Reaction:** Enter in reversal direction at the OTE zone (61.8–78.6% Fibonacci retrace of the sweep candle measured from wick tip). Stop loss: sweep wick extreme + 0.25× ATR. Target: opposite swing level.

## Agents Involved

- **Stop hunters (smart money):** Large players engineer moves beyond visible swing levels to fill orders against retail stops
- **Retail breakout agents:** Enter on the sweep candle, providing exit liquidity to smart money
- **Smart money re-entry:** Fade the sweep at OTE, targeting the opposite liquidity pool

## Signals

| Signal | Timeframe | Role |
|--------|-----------|------|
| Fractal swing high/low (5-bar) | 4h | Setup level |
| Sweep + close-back candle | 1h | Trigger |
| OTE zone (61.8–78.6% retrace) | 15m | Entry zone |
| Volume spike on sweep candle vs 20-bar avg | 1h | Confirmation |
| ADX 15–30 | 1h | Regime filter |

## Falsification

- REJECT if <50% of confirmed sweeps retrace to 61.8% Fibonacci level within 4 × 1h candles
- REJECT if realised risk:reward < 1.5 after spread and slippage
- REJECT if win-rate < 50% across 6-month backtest with n ≥ 100 signals

## Data Sources

- Local OHLCV (4h, 1h, 15m)
- Freqtrade custom pivot indicator or pandas-ta swing_highs/lows
- Exchange volume feed (tick or 1m OHLCV for spike confirmation)

## Regime Dependence

**Range-bound and early trend (ADX 15–30).** In strong trend (ADX > 35) sweeps extend rather than reverse. In flat markets (ADX < 15) swings are undefined. Disable on micro-cap assets with <$10M daily volume (sweeps are noise, not engineered).
