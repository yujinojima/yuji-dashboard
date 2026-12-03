# structural-pivot-breakout

Tier: naive
Project: freqtrade
Source beat: TradingView public scripts scan, 2026-04-24

## Hypothesis

Confirmed swing-high breakouts on 4h crypto pairs can capture continuation after market structure shifts, provided entries are filtered by higher-timeframe trend and volume participation.

## Mechanism

Detect confirmed pivots with a 4-left / 4-right window. A pivot is only usable after the right-side confirmation window has elapsed, avoiding lookahead.

Entry:

- close breaks above the last confirmed pivot high
- previous close was not already above that pivot high
- close is above rising EMA200
- RSI 14 is not overheated
- volume is above recent average

Exit:

- close loses EMA50
- close breaks below the last confirmed pivot low
- RSI becomes overheated

## First Implementation

Runtime file:

```text
freqtrade/user_data/strategies/YujiResearchStrategies.py
```

Strategy class:

```text
YujiPivotBreakoutStrategy
```

Backtest config:

```text
freqtrade/user_data/config-binance-usdt.json
```

## Initial Results

Naive implementation added and tested on Binance 4h BTC/USDT, ETH/USDT, SOL/USDT.

Smoke, 2025-01-01 to 2026-04-01:

- First pass: 41 trades, +0.94%, Sharpe 0.24, max drawdown 0.69%, win rate 63.4%.
- Exit-refined pass: 39 trades, +1.15%, Sharpe 0.27, max drawdown 0.56%, win rate 69.2%.

Walk-forward, 180-day OOS windows, 2022-01-01 to 2026-04-01:

- First pass: 8 windows, mean Sharpe 0.607, mean CAGR 0.010, mean trades/window 21.1, FAIL.
- Exit-refined pass: 8 windows, mean Sharpe 0.514, mean CAGR 0.011, mean trades/window 21.0, FAIL.

## Status

Refine candidate, not promotion candidate.

The primitive is more promising than `ml-lorentzian-knn-classifier` because all refined walk-forward windows remained close to flat or profitable and win rate was stable. It still fails the gate because absolute return, Sharpe, and trade frequency are too low.

Next useful refinements:

- Increase trade frequency without weakening the pivot confirmation rule.
- Add pair-specific or volatility-regime sizing.
- Test a partial-profit plus runner exit, since ROI exits are strongly positive while stop losses dominate remaining downside.
