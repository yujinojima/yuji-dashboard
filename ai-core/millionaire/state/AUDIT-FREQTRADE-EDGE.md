# Freqtrade Edge Audit

Date: 2026-04-24
Auditor: Freqtrade Edge Hunter
Scope: `freqtrade/user_data/` + backtest zips in `backtest_results/`
Method: Parsed all 118 backtest zips (156 strategy-result rows) from `user_data/backtest_results/`.

## Strategies Found

42 strategy `.py` files exist in `user_data/strategies/`. Only 14 of those actually have backtest data; the other 28 have never been run. Plus 28 `PlateauCellNNLBxxGyy` synthetic grid cells (plateau-check fixtures, not real strategies). Table shows only strategies with a backtest:

| Strategy | File | Description | Best Sharpe | MaxDD | WinRate | Total Return | Timeframe | Pairs | Runs |
|---|---|---|---|---|---|---|---|---|---|
| YujiStrategy | YujiStrategy.py | RSI/Bollinger baseline (~95 lines) | **6.46** | 0.26% | 83.3% | +2.46% / 30d | 5m | BTC/ETH USDT | 21 |
| YujiStrategyV3 | YujiStrategyV3.py | V3 tuned baseline | 3.74 | 0.00% | 100% | +2.13% / 79d | 1h | BTC/ETH USDT | 1 |
| YujiFluidStrategy | YujiFluidStrategy.py | Flow / liquidity-fluid entries | 1.40 (90d) / 0.11 (464d) | 2.04% | 50.6% | +0.45% / 464d | 1h | BTC/ETH/SOL/XRP/AVAX/LINK USDT | 47 |
| YujiRegimeStrategy | YujiRegimeStrategy.py | Trend/range regime switch | 1.69 (90d) / -0.41 (1448d) | 5.91% (long) | 45.5% | -5.90% / 1448d | 1h | BTC/ETH USDT | 20 |
| YujiSmartMoneyStrategy | YujiSmartMoneyStrategy.py | Smart-money footprint | 29.74 (7d, thin) | 0.04% | 100% (6 trades) | +0.94% / 7d | 15m | 8 pairs USD | 9 |
| YujiMTFMomentumAlignmentStrategy | ...MTFMomentumAlignmentStrategy.py | MTF momentum stack | - | - | no trades on 90d | 0 | 1h | BTC/ETH USDT | 3 |
| YujiDivergenceStrategy | YujiDivergenceStrategy.py | RSI divergence | 0.00 | 0.78% | 66.7% | +0.04% / 1053d | 4h | BTC/ETH USDT | 6 |
| YujiVWAPMeanReversionStrategy | ...VWAPMeanReversionStrategy.py | VWAP reversion | -0.16 | 6.60% | 28.6% | -4.73% / 730d | 1h | BTC/ETH USDT | 6 |
| YujiTrendRiderStrategy | YujiTrendRiderStrategy.py | Trend follower | -1.x | ~4% | low | mostly neg | 1h | BTC/ETH | 4 |
| YujiFVGStrategy | YujiFVGStrategy.py | Fair-value-gap | -0.x | - | - | mostly neg | 5m | BTC/ETH | 2 |
| YujiCrossExchangeFundingDivergenceStrategy | ... | Cross-exchange funding | - | - | - | no usable trades | 1h | - | 1 |
| YujiExtinctionBurstStrategy | YujiExtinctionBurstStrategy.py | Exhaustion burst | 5.86 | 0.00% | 100% (2 trades) | +0.31% / 30d | 5m | BTC/ETH | 1 |
| YujiScalperStrategy / V2 / InverseScalper / MultiSignal | ... | Scalpers | mostly neg | - | - | neg on 5m | 5m | BTC/ETH | 2-3 each |
| PlateauCell01-28 | synthetic | LB/G grid plateau cells | all -0.18 | 7.42% | 30% | -7.42% / 700d | 4h | BTC/ETH | 28 |

Total Yuji*.py strategies: **42**. With real backtest coverage: **14**. Never backtested (including big swings like `YujiBTCDominanceRegimeStrategy`, `YujiCrossAssetMacroStrategy`, `YujiDXYDollarStrengthStrategy`, `YujiETFFlowStrategy`, `YujiOnChainSupplyStrategy`, `YujiOptionsSkewStrategy`, `YujiOrderBookDepthStrategy`, `YujiStablecoinSupplyMomentumStrategy`, `YujiTokenVestingUnlockStrategy`, `YujiSocialSentimentStrategy`, `YujiGEXStrategy`, `YujiMoneyMakerStrategy`, `YujiMinerSupplyStrategy`, `YujiLiquidationCascadeStrategy`, `YujiLSRContrarianStrategy`, `YujiExchangeNetflowRegimeStrategy`, `YujiMatchingLawStrategy`, `YujiStablecoinDepegStressStrategy`, `YujiPerpSpotBasisDivergenceStrategy`, `YujiOIPriceDivergenceStrategy`, `YujiIntradaySessionRegimeStrategy`, `YujiCVDExecutedFlowStrategy`, `YujiCrossPairCorrelationStrategy`, `YujiSqueezeBreakoutStrategy`, `YujiSwarmStrategy`).

## Best Strategy

**Winner (with honest caveats): `YujiFluidStrategy` on 1h BTC/ETH USDT.**

Rationale:
- It is the only strategy with a **long-period backtest that is positive** (464 days, 81 trades, +0.45%, Sharpe 0.11, MaxDD 2.04%, WR 50.6%) on the 6-pair USDT basket.
- 90-day windows average **+0.87% profit, Sharpe 2.04** across 29 profitable windows (BTC/ETH only). Peak 90d: +1.90% / Sharpe 1.40 / WR 83.3%.
- MaxDD stays under 3% across every profitable window — capital is well-protected.
- Most traded (47 runs), so the most observation we have.

Everything headlined with a "better" Sharpe is a statistical artifact:
- **YujiStrategy (Sharpe 6.46)** — 12 trades over 30 days; the Sharpe 120.6 variant is 3 trades / 90d / zero losses. Not a strategy, a sample-size artefact. Will not generalise.
- **YujiStrategyV3 (Sharpe 3.74)** — 5 trades / 79d, 100% WR. Same problem.
- **YujiSmartMoneyStrategy (Sharpe 29.74)** — 6 trades / 7 days on 8 pairs. Pure noise.
- **YujiExtinctionBurstStrategy (Sharpe 5.86)** — 2 trades / 30d.
- **YujiRegimeStrategy** — looks great on a couple of 90d windows (Sharpe 1.69) but the **1448-day walk-forward is -5.90% with Sharpe -0.41**. Window-shops.
- **PlateauCell01-28** — every single cell returns -7.42% / -0.18 Sharpe. Plateau test failed.

Hard numbers for `YujiFluidStrategy` (464-day, 6-pair USDT basket, $1k start -> $1004.50):
- Annualized return (CAGR): **0.35%** — essentially flat.
- Sharpe: 0.11. Sortino: 0.12. Calmar: 0.91.
- Expected monthly profit on **$10k**: ~$3. On **$50k**: ~$15. On **$100k**: ~$29.
- To earn $2,000/week ($8,667/mo) at this rate would require **~$29M** in capital. Not viable.

What it would take to go live (specific config fields missing in `config-champion.json`):
```
"max_open_trades", "stake_currency", "stake_amount", "tradable_balance_ratio",
"dry_run" (must be true until validated), "dry_run_wallet",
"trading_mode": "spot", "unfilledtimeout",
"entry_pricing", "exit_pricing", "order_types", "order_time_in_force",
"exchange": {"name", "key", "secret", "pair_whitelist", "pair_blacklist"},
"pairlists": [{"method": "StaticPairList"}],
"strategy": "YujiFluidStrategy",
"telegram": {"enabled", "token", "chat_id"},
"initial_state": "running"
```
Env/API keys needed: `BINANCE_API_KEY`, `BINANCE_API_SECRET` (read + trade, NOT withdraw), `FT_JWT_SECRET`, optional `TELEGRAM_TOKEN` + `TELEGRAM_CHAT_ID`. IP allow-list the key to the host.

## Why Configs Are Empty

Investigation of `git log --diff-filter=A -- freqtrade/user_data/config-champion.json`:

```
commit 3ae2ddd  Wed Apr 22 05:52:51 2026  (the only commit that touches it)
  feat: reaction gate + champion-challenger tournament + external research scrapers
```

The file was born empty. It was created by the tournament scaffolding commit as a stub (only `bot_name` + `api_server`) and has never been extended. Same story for `config-challenger-a.json` and `config-challenger-b.json` — all three are **placeholder shells** produced by the tournament bring-up, not legacy live configs that got reset. The commit added orchestration but never wired in a real template.

The **real template** already exists in the same directory and should be the base: `config.json` (full spot USDT Binance config on BTC/ETH, all pricing/order/timeout fields present — see `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/config.json`). `bt_binance_config.json` and `bt_config.json` are the backtest-only equivalents. `config-usd-live.json` is a partial override for Kraken/USD (already documented in memory).

Proposed `config-champion.json` to go live on **Binance spot**: copy `config.json` wholesale, then overlay the champion-only fields (bot_name, api_server block, strategy). Keep `dry_run: true` for 14+ days before flipping the switch.

## Go-Live Checklist

1. Merge `config.json` into `config-champion.json` (keep api_server + bot_name stubs; add all missing live fields; set `"strategy": "YujiFluidStrategy"`).
2. Create Binance spot API key with trade+read permissions only; IP allow-list; store in `.env` as `BINANCE_API_KEY` / `BINANCE_API_SECRET`.
3. Generate `FT_JWT_SECRET` via `openssl rand -hex 32`; store in `.env`.
4. Run 90-day walk-forward backtest on the latest 2026-Q1/Q2 data to reject regime-shift risk before dry-run.
5. Launch dry-run for 14 days on BTC/ETH USDT, 1h, max_open_trades=2, $1000 wallet; confirm trade count matches backtest density (~81 trades / 464d = ~0.17/day = 1 every ~6 days per pair).
6. Enable Telegram bot (`telegram.enabled=true`) with a dedicated channel for fills + exits + errors.
7. Hook `tradesv3.champion.sqlite` into the dashboard's live-trade panel; current DBs have 0 trades.
8. Flip `dry_run: false` only after dry-run equity curve tracks backtest within ±0.5% over 14d.
9. Start live with **$500** stake (not $10k). Scale up only after 30 live days with Sharpe within ±30% of backtest.
10. Run challenger-A/B in parallel dry-run with top two OTHER strategies that still need real backtests (e.g. `YujiOptionsSkewStrategy`, `YujiOnChainSupplyStrategy`) — those have unknown edges that could blow past YujiFluidStrategy.

## Hard Numbers for $10k/week

Target = $10,000/week ≈ $520,000/year.

**At median backtest (YujiFluidStrategy 464d, CAGR 0.35%):**
- $2k/week crypto slice ($104k/year at 52wk): needs **$104k / 0.0035 ≈ $29.7M** deployed.
- Absurd. Strategy is too weak to scale toward the target.

**At best-case 90d window (YujiFluidStrategy best subset: +1.90%/90d ≈ 7.9% CAGR):**
- $5k/week ($260k/year): needs **$260k / 0.079 ≈ $3.3M**.
- If you cherry-pick the best 90d window and assume it repeats, still $3.3M capital.

**At the fantasy Sharpe-6.46 YujiStrategy 5m window (CAGR 34%):**
- $5k/week: needs **$260k / 0.34 ≈ $765k**.
- But that was 12 trades / 30d — n too small to trust.

**Honest read:** No current strategy in this repo can produce $10k/week from any realistic account size. The best annualized edge is ~8% best-case, ~0.4% over the full walk-forward. This is a research project, not a revenue engine. Yet.

## Bottom Line

The freqtrade stack is structurally healthy (42 strategies, good pair coverage, walk-forward infrastructure, tournament scaffold) but the **edge is absent**. Only one strategy (YujiFluidStrategy) survives a 464-day walk-forward, and barely — +0.45% total, Sharpe 0.11. Every other "winner" in the backtest pile is a low-n statistical artifact that will not survive real fills. Configs for champion/challenger are stubs because the tournament scaffolding shipped ahead of the actual configs; they should inherit from `config.json` verbatim. Live SQLite DBs have zero trades because the bots have never run with a functional config. To pursue $10k/week, do not deploy YujiFluidStrategy at scale — instead, backtest the 28 un-tested strategies (especially the cross-asset, macro, and flow-based ones where the prims are richer) to find a real edge before routing capital. Dry-run YujiFluidStrategy in parallel for infrastructure validation only, with a $500 ceiling. The millionaire pipeline is correct to select but not yet deploy — there is nothing deploy-worthy here yet.

### Files Referenced
- `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/strategies/YujiFluidStrategy.py`
- `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/strategies/YujiRegimeStrategy.py`
- `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/config.json` (the real template)
- `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/config-champion.json` (stub)
- `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/config-challenger-a.json` (stub)
- `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/config-challenger-b.json` (stub)
- `/home/yuji/Desktop/Yuji Project/freqtrade/user_data/backtest_results/` (118 zips)
- `/tmp/bt_audit/all_backtests.json` (parsed aggregate, 156 rows)
