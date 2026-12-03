# Triage Report — challenger-a (YujiSmartMoneyStrategy) Silence

- Date: 2026-04-24 ~04:30 UTC
- Bot: `freqtrade-challenger-a` (Docker container, freqtrade 2026.3, Kraken spot dry-run)
- Strategy: `YujiSmartMoneyStrategy` (15m liquidity-sweep + VP + anchored VWAP + CVD)
- Symptom: 0 trades, 0 enter signals, 0 errors over ~25h paper-trading
- Heartbeat: healthy, RPC alive

## Hypotheses tested

| # | Hypothesis | Result |
|---|------------|--------|
| 1 | Empty pairlist after filters | NO. Whitelist resolved to all 8 USD pairs every refresh: `BTC/USD, ETH/USD, SOL/USD, XRP/USD, DOGE/USD, ADA/USD, AVAX/USD, LINK/USD`. |
| 2 | populate_entry_trend never fires | YES. 25-day backtest (2026-03-15 → 2026-04-09, all 8 pairs) returned **0 trades**. The 6-filter AND chain (sweep_prev AND adx<30 AND wick_deep AND near_POC/VAL AND cvd_divergence AND volume>1.2x SMA20) is over-constrained for this market regime. |
| 3 | Threshold mismatch | Contributory. Defaults are tight (proximity 0.5%, wick 0.3%, vol 1.2x). Not relaxed per brief. |
| 4 | Trade-mode mismatch | Partially. See **Bug #2**. |
| 5 | Risk filter killing signals | NO. `protectionmanager - INFO - No protection Handlers defined` confirmed top-level `protections` were silently dropped pre-2026.3. No active protections to suppress entries during the silent window. |
| 6 | Stale pairlocks | NO. `pairlocks` table empty in `tradesv3.challenger-a.sqlite`. |
| 7 | dryrun confusion | NO. `Dry run is enabled` confirmed. |

## Root cause

**Two compounding bugs, plus a third triggered by restart.**

### Bug #1 — Futures-pair guard incompatible with spot pairlist (CRITICAL)
`YujiSmartMoneyStrategy.confirm_trade_entry` whitelisted only `BTC/USDT:USDT` and `ETH/USDT:USDT` (futures perp symbols) while the operator's `config-usd-live.json` configures spot pairs `BTC/USD, ETH/USD, ...`. **Every signal would have been rejected at confirm_trade_entry** even if `populate_entry_trend` ever produced one. Has been silently swallowing signals for the entire deployment.

### Bug #2 — Entry condition over-constrained for current market (DOCUMENTED, not fixed)
Even with the futures guard removed, the 6-filter AND chain produces 0 entries over 25 days of backtest data across all 8 USD pairs. Per brief: "if the cause is strategy logic that is genuinely picky… report that, don't relax the strategy." Strategy is hyperopt-tuned for a specific regime that the current market is not in.

### Bug #3 — Top-level `protections` config block fatal in freqtrade 2026.3 (introduced by restart)
`config-challenger-a.json` had a top-level `"protections": [...]` block that the loaded freqtrade 2026.3 image now treats as a hard-stop deprecation error (was previously silently dropped, see startup log: `No protection Handlers defined`). The restart triggered by my fix made the container CrashLoop. Removed the top-level block from the config and (the user/another agent in parallel) added an equivalent `@property protections` to the strategy class — the supported path.

## Fix applied

1. **Strategy guard**: `YujiSmartMoneyStrategy._ALLOWED_PAIRS` (`{"BTC/USDT:USDT","ETH/USDT:USDT"}`) → `_ALLOWED_BASES` (`{"BTC","ETH"}`); `confirm_trade_entry` now compares the base asset, so it works in both spot ("BTC/USD") and futures ("BTC/USDT:USDT").
2. **Config**: Removed deprecated top-level `protections` array from `config-challenger-a.json`, replaced with `_comment_protections_removed_2026_04_24` documenting the original block.
3. **Strategy-level protections**: A parallel edit added `@property protections` to the strategy with capital-preservation rules (MaxDrawdown 1%/96-candle, StoplossGuard 2-loss/16c, CooldownPeriod 96c). Now active and visible at startup: `Using Protections: MaxDrawdown … StoplossGuard … CooldownPeriod …`.

## Restart confirmation

- `docker restart freqtrade-challenger-a` issued ~04:38 UTC after fixes.
- Initial restart attempt CrashLoop'd on the deprecated `protections` config (Bug #3) — fixed and restarted again.
- Final state at 04:40 UTC: container `Up`; whitelist OK (8 pairs); protections loaded; Dry run confirmed; bot heartbeat firing every 60s.

## Post-restart log snippet

```
2026-04-24 04:39:28,600 - freqtrade.plugins.pairlistmanager - INFO - Whitelist with 8 pairs: ['BTC/USD', 'ETH/USD', 'SOL/USD', 'XRP/USD', 'DOGE/USD', 'ADA/USD', 'AVAX/USD', 'LINK/USD']
2026-04-24 04:39:28,603 - freqtrade.resolvers.iresolver - INFO - Using resolved protection MaxDrawdown ...
2026-04-24 04:39:28,604 - freqtrade.resolvers.iresolver - INFO - Using resolved protection StoplossGuard ...
2026-04-24 04:39:28,605 - freqtrade.resolvers.iresolver - INFO - Using resolved protection CooldownPeriod ...
2026-04-24 04:39:28,609 - freqtrade.rpc.rpc_manager - INFO - ... 'Using Protections: MaxDrawdown - Max drawdown protection, stop trading if drawdown is > 0.01 within 96 candles. StoplossGuard - 2 stoplosses with profit < 0.00% within 16 candles. CooldownPeriod - Cooldown period for 96 candles.'
```

## Outstanding follow-ups

- **High — strategy entry overconstrained**: 0 trades in 25 days backtest is unhealthy regardless of guard fix. Recommend running hyperopt against current Kraken spot data with the 8-pair set, or relaxing one filter (most likely candidate: `cvd_divergence` — depends on synthetic CVD that may be noisy on Kraken's reported volume) and re-backtesting. Do not relax in production until a backtest shows a viable entry rate.
- **Medium — no-signal alarm**: Add a "no-signal-evaluated-in-N-hours" watchdog — current setup hides this failure mode behind "bot heartbeat OK".
- **Medium — strategy data window**: Backtest data ends 2026-04-09 (15 days stale). Run `freqtrade download-data --pairs BTC/USD ETH/USD ... --timerange 20260301-` to refresh before re-evaluating.
- **Low — backfill `populate_entry_trend` instrumentation**: Add `dataframe.attrs["last_eval"]` or a logger debug to show how many rows of each filter pass; this would have caught the overconstraint diagnosis in minutes.
- **Low — capital-preservation rules now live**: The restart enabled real protections (MaxDrawdown 1%/day). Confirm this matches the user's risk mandate before the strategy starts producing trades.
