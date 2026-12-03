# ml-lorentzian-knn-classifier

Tier: naive
Project: freqtrade
Source beat: TradingView public scripts scan, 2026-04-24

## Hypothesis

A non-parametric k-nearest-neighbour classifier using Lorentzian distance over normalized technical features can identify crypto 4h continuation regimes better than an equivalent raw momentum rule.

## Mechanism

Features:

- RSI 14
- CCI 20
- ADX 14
- WaveTrend oscillator
- 4-candle return

Distance:

```text
sum(log(1 + abs(feature_i - feature_j)))
```

Label:

```text
sign(close[t + 4] / close[t] - 1)
```

Live/backtest constraint: a candle may only train on labels whose 4-candle future horizon has already elapsed. This avoids using labels from the current or future horizon.

## First Implementation

Runtime file:

```text
freqtrade/user_data/strategies/YujiResearchStrategies.py
```

Strategy class:

```text
YujiLorentzianKNNStrategy
```

Backtest config:

```text
freqtrade/user_data/config-binance-usdt.json
```

## Initial Validation Target

- Pairs: BTC/USDT, ETH/USDT, SOL/USDT
- Timeframe: 4h
- Range: 2022-01-01 to 2026-04-08/21 depending on available pair data
- Gate: walk-forward first; no dry-run promotion until at least 6 OOS windows and 30+ paper closed trades

## Initial Results

Naive implementation added and smoke-tested on Binance 4h BTC/USDT, ETH/USDT, SOL/USDT.

Single-window smoke, 2025-01-01 to 2026-04-01:

- First pass: 132 trades, -3.05% total profit, Sharpe -1.24.
- Tightened entry/exit pass: 25 trades, -1.83% total profit, Sharpe -0.43.

Walk-forward, 180-day OOS windows, 2022-01-01 to 2026-04-01:

- Valid windows: 7
- Mean Sharpe: -0.311
- Mean CAGR: -0.009
- Mean trades/window: 13.3
- Verdict: FAIL

## Status

Falsified as currently implemented. Do not promote to dry-run candidate.

Next useful work is not threshold tweaking. The next test should isolate whether the failure is from:

- weak feature set
- poor exit model
- class-label horizon mismatch
- Binance 4h regime dependency
- missing volatility/regime gate
