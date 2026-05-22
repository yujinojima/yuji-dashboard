# PivotBreakout indicator + local orderflow-proxy team strategy check

- Scope: local research-only strategy check; no paper/live launch.
- Data: existing local Binance 4h OHLCV plus local OHLCV-derived proxy features.
- Boundary: local proxy is **not true orderflow**; it does not observe CVD, taker side, OI, funding, liquidations, or book depth.
- Indicators checked: moving averages, RSI, MACD, Bollinger Bands, volume, stochastic oscillator, ATR, Fibonacci retracement, Ichimoku Cloud, ADX, and local orderflow proxy.

## Summary

| Pair | Candle UTC | Age d | Stale? | Class | Score | Caution | RSI | MACD hist | Vol ratio | ATR % | ADX | Fib zone | Proxy + / - |
|---|---|---:|---|---|---:|---:|---:|---:|---:|---:|---:|---|---:|
| BTC/USDT | 2026-04-08T16:00:00Z | 43.7 | True | C_mixed | 6 | 3 | 66.38 | 213.6544 | 0.75 | 1.49% | 35.87 | upper_breakout_zone | 0 / 3 |
| ETH/USDT | 2026-04-08T16:00:00Z | 43.7 | True | B_watch | 8 | 1 | 63.24 | 9.6286 | 0.82 | 1.95% | 29.00 | upper_breakout_zone | 0 / 3 |
| SOL/USDT | 2026-04-21T04:00:00Z | 31.2 | True | C_mixed | 5 | 4 | 49.82 | -0.0434 | 0.87 | 1.57% | 14.88 | golden_upper_zone | 0 / 3 |

## Freshness warning

- ⚠️ One or more local OHLCV candles are stale. Treat this as historical/context research, not current-market evidence.

## Pair notes

### BTC/USDT

- Classification: `C_mixed`
- Bullish/confluence reasons: RSI constructive 45-70; MACD positive; Bollinger upper-half/breakout zone; Fibonacci upper_breakout_zone; Ichimoku above cloud + tenkan/kijun bullish; ADX trend strength >=20
- Cautions: MA trend stack weak; Volume light; Local orderflow proxy danger/filter; Local OHLCV stale: 43.7d old
- Candle age: `43.7 days` (stale threshold `2.0` days; stale=`True`)
- Proxy boundary: `local_ohlcv_proxy_not_true_orderflow`

### ETH/USDT

- Classification: `B_watch`
- Bullish/confluence reasons: MA trend stack bullish; RSI constructive 45-70; MACD positive; Bollinger upper-half/breakout zone; ATR volatility usable; Fibonacci upper_breakout_zone; Ichimoku above cloud + tenkan/kijun bullish; ADX trend strength >=20
- Cautions: Local orderflow proxy danger/filter; Local OHLCV stale: 43.7d old
- Candle age: `43.7 days` (stale threshold `2.0` days; stale=`True`)
- Proxy boundary: `local_ohlcv_proxy_not_true_orderflow`

### SOL/USDT

- Classification: `C_mixed`
- Bullish/confluence reasons: MA trend stack bullish; RSI constructive 45-70; Stochastic rising without extreme; ATR volatility usable; Fibonacci golden_upper_zone
- Cautions: MACD not confirming; Ichimoku cloud not cleared; ADX trend weak; Local orderflow proxy danger/filter; Local OHLCV stale: 31.2d old
- Candle age: `31.2 days` (stale threshold `2.0` days; stale=`True`)
- Proxy boundary: `local_ohlcv_proxy_not_true_orderflow`

## Bot Lab review

- Kairo: this is a scouting/confluence layer, not proof or execution approval.
- Rook: use it to form hypotheses, then validate with Freqtrade/walk-forward evidence.
- Vega: no live/paper launch, no keys, no active config changes, no network backfills.
- Iris: if used for paper observation, append findings through the paper observation workflow.
