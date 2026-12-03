# Triage Report — challenger-b (YujiFluidStrategy) Silence

- Date: 2026-04-24 ~04:30 UTC
- Bot: `freqtrade-challenger-b` (Docker container, freqtrade 2026.3, Kraken spot dry-run)
- Strategy: `YujiFluidStrategy` (1h EMA-crossover momentum + extinction-burst supplemental)
- Symptom: 0 trades, 0 enter signals, 0 errors over ~25h paper-trading
- Heartbeat: healthy, RPC alive

## Hypotheses tested

| # | Hypothesis | Result |
|---|------------|--------|
| 1 | Empty pairlist after filters | NO. Whitelist resolved every refresh to all 8 USD pairs. |
| 2 | populate_entry_trend never fires | PARTIAL. Backtest (2026-03-15 → 2026-04-09, 25 days, 8 pairs) produced **5 trades** = ~0.2 trades/day. 25h with no signal is statistically expected (Poisson p ≈ 0.81). |
| 3 | Threshold mismatch | NO. EMA-crossover EVENT (not state) requires the exact crossing candle, then RSI 55-74 AND ADX>12 AND volume>1.965×SMA20 AND close>SMA192 simultaneously. Tight by design (V3 hyperopt-proven). |
| 4 | Trade-mode mismatch | NO. spot mode confirmed; stake currency USD; pairs match. |
| 5 | Risk filter killing signals | NO. Strategy's `@property protections` (StoplossGuard 2-loss/24c, MaxDrawdown 8%/48c) only fires after losses; with 0 trades it cannot have triggered. |
| 6 | Stale pairlocks | NO. `pairlocks` table empty in `tradesv3.challenger-b.sqlite`. |
| 7 | dryrun confusion | NO. `Dry run is enabled` confirmed at startup. |

## Root cause

**No bug. Strategy is sparse-by-design.**

YujiFluidStrategy's L3 entry is the EMA-crossover **event** (the candle on which fast crosses above slow), not the crossover **state**. That's a single-candle window per pair per crossover, and the strategy then layers four additional filters (trend, RSI band, ADX threshold, volume spike). On Kraken spot 1h across 8 pairs in a -2.35% drift market (March-Apr 2026), the backtest produced 5 trades in 20.25 trading days = **~0.247 trades/day** = expected wait time of ~4 days for a single trade to fire.

A 25h observation window contains zero crossover events that simultaneously satisfy all five conditions. This is consistent with the strategy's own commentary:

> "L6: EXTINCTION BURST (full pattern only) — Rare but high conviction"
> "Exit signal was the #1 killer across all strategies. ROI and trailing stop were 100% profitable. Keep exit signal minimal."

L6 (extinction burst) requires `consecutive_red >= 5 AND volume_ratio > 3.0 AND RSI < 22 AND MFI < 18 AND reversal_candle == 1` — extreme tail event. Expected to fire once per several weeks per pair.

## Fix applied

**None to strategy/entry logic** — strategy is performing as designed and backtest validates it (5 trades, 60% WR, +0.19% over 20 days in a -2.35% market).

**Preventative config fix**: removed deprecated top-level `protections` block from `config-challenger-b.json`. This block was already silently dropped by freqtrade 2026.3 (the strategy's own `@property protections` is what's actually active). Left in place, the next container restart would CrashLoop — same failure mode that happened when challenger-a was restarted. Replaced with a `_comment_protections_removed_2026_04_24` documenting the original block.

## Restart confirmation

- challenger-b was restarted at ~04:39 UTC (parallel agent action; not initiated by this triage).
- Final state at 04:40 UTC: container `Up`; whitelist OK (8 pairs); strategy-level protections loaded (StoplossGuard 24c, MaxDrawdown 8%/48c); Dry run confirmed; bot heartbeat firing every ~60s.

## Post-restart log snippet

```
2026-04-24 04:39:38,841 - freqtrade.resolvers.iresolver - INFO - Using resolved protection StoplossGuard ...
2026-04-24 04:39:38,842 - freqtrade.resolvers.iresolver - INFO - Using resolved protection MaxDrawdown ...
2026-04-24 04:39:38,847 - freqtrade.rpc.rpc_manager - INFO - ... 'Using Protections: StoplossGuard - 2 stoplosses with profit < 0.00% within 24 candles. MaxDrawdown - Max drawdown protection, stop trading if drawdown is > 0.08 within 48 candles.'
2026-04-24 04:39:58,327 - freqtrade.worker - INFO - Bot heartbeat. PID=10, version='2026.3', state='RUNNING'
```

## Outstanding follow-ups

- **Highest — define "no-signal" alarm cadence**: At the strategy's natural ~0.25 trades/day rate, a 4-day silence is normal but indistinguishable from a real bug. Add a watchdog that alerts when `populate_entry_trend` has not produced **any** True row across the entire pairlist for >7 days (≈ 2 sigma away from expected).
- **High — refresh data and rerun backtest**: Backtest data ends 2026-04-09 (15 days stale). Refresh to 2026-04-23 and confirm trade frequency hasn't regressed in current regime.
- **Medium — strategy is hyperopt-tuned**: Default params are from a V3 hyperopt run. Re-run hyperopt against current Kraken USD pair data (it was likely tuned against Binance USDT pairs). EMA 19/33 with volume_mult 1.965 may be over-tuned for one venue.
- **Low — A37 / A38 axes are dormant**: With 0 trades, A37 (schedule-thinning exit) and A38 (breakeven migration stoploss) have not exercised. Valid logic, but unverified live. Track during first 5 trades.
- **Low — do NOT manually restart this container** without re-verifying the strategy-level `@property protections` covers all the rules originally listed in the (now-removed) config block.
