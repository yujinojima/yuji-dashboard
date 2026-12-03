# Experiments: vwap-deviation-mean-reversion

---

## Cycle 7 — REFINE — 2026-04-26 — Implementer report

### Changes
- `YujiVWAPMeanReversionStrategy.py:18` — `1.25×σ_D [R:R = 1.67:1]` → `1.50×σ_D [R:R = 3.0:1]`
- `YujiVWAPMeanReversionStrategy.py:96–97` — `default=1.25` → `default=1.50`, comment updated citing vwap-deviation-mean-reversion cycle 7

### Backtest Results
- Strategy: YujiVWAPMeanReversionStrategy
- Timerange: 20210101–20241231
- Timeframe: 1h
- Pairs: BTC/USDT, ETH/USDT
- Trades: 291
- Profit (%): negative (avg_pnl = −0.287%)
- Win rate (%): 12.0%
- MFE avg (%): +0.437%
- MAE avg (%): −0.451%
- MFE capture ratio (%): 49.6% (on winners)
- Premature exit rate (%): 14.8%
- Missed continuation rate (%): 48.6%
- Max drawdown (%): 8.51%
- Sharpe: −2.03
- Profit factor: 0.24
- trailing_stop_loss exits: 255 (87.6%)
- vwap_reversion_complete exits: 33 (11.3%)

### Decision

**WR = 12.0% < 25% breakeven at n = 291 ≥ 100 → FAIL. Escape Hatch A invoked. Anti-prim demotion.**

Mechanism is real but too rare: 33 vwap_reversion_complete exits are 100% winners (avg +0.72%), confirming the gravity thesis fires correctly when activated. However, 87.6% of entries are killed by directional continuation before VWAP is reached. Deeper entry (1.50σ vs 1.25σ) did not select more exhausted momentum — WR fell from 16.5% to 12.0%.

### Next Steps
- No further cycles. Prim reclassified anti-prim. See `Decisions/vwap-deviation-anti-prim.md`.
- Analyst: review `rsi-oversold-mean-reversion` for same directional-continuation failure pattern.
