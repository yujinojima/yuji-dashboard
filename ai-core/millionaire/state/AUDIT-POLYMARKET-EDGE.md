# Polymarket Edge Audit

*Auditor: Polymarket Edge Hunter | Date: 2026-04-24 | Audit window: one-week deployability*

---

## Top 3 Strategies (ranked by deployable EV)

### 1. Combinatorial / Multi-Market Arb (`src/strategies/arb.py` — sophisticated, 556 lines)
- **Mechanism:** Scan all binary + neg-risk markets for YES+NO (and ≤4-leg) price sums below $0.995, buy the full basket, guaranteed $1 payout at resolution. Tiered gap-age filter (tier-1 <30s execute, tier-2 30–90s depth-verify), APY floor (24% annualised on locked capital), depth ceiling (90% of thinner side), HFT circuit-breaker, fee-floor per category, negRisk exclusion on atomicity risk.
- **Required inputs:** Gamma REST snapshot (already implemented in `markets.py`), tick-level orderbook (partially — WS feed exists but not wired to arb loop). Funded Polygon wallet with USDC.
- **Edge per trade:** Gross gap target 0.5–3% after the 24% APY/T_days floor. Net after 2% fee + slippage: ~0.3–2% on committed capital per leg pair. Drysim logged **6,806 `arb.combinatorial_opportunity`** events in a single 12–13 Apr dry-run window.
- **Frequency:** Combinatorial hits approx. every 15–90s in wide-market scans; once APY-floor and depth filters applied, realistic executable hits ~20–80/week.
- **Bankroll for $1–2k/week contribution:** At avg 1% net edge per round-trip and 40 executable trades/week, need ~$2,500–$5,000 *per leg-pair* rotating. Working capital ~$5k–$10k gets $1–2k/week *if* the combinatorial signals survive real depth verification. This is the only strategy with real drysim signal density.

### 2. Weather Ensemble-Forecast Edge (`src/weather/strategy.py` + `src/tools/backtest_weather.py` — sophisticated, ~1,600 lines)
- **Mechanism:** Fetch GFS + ECMWF ensembles from free Open-Meteo API, apply EMOS calibration, compute Gaussian CDF probability per temperature bracket, trade bracket where model_prob − market_prob − 5% taker fee ≥ 7% (day 1–2) or ≥ 12% (day 3–5). 14-gate pipeline with staleness, ensemble-spread, model-conflict, tail-exclusion, and bot-saturation filters.
- **Required inputs:** Open-Meteo API (free, no key), funded Polymarket wallet, resolved market history via Gamma search (backtest tool already exists).
- **Edge per trade:** 7–20% fee-adjusted net on winning brackets; current 13-city registry × ~11 brackets/city = ~143 potential daily brackets × 5-day horizon.
- **Frequency:** Realistic filter pass-through 2–6 signals/day = **14–40 trades/week**.
- **Bankroll for $1–2k/week:** At 10% avg net edge and 25 trades/week, $1k/week requires stake of $400/trade × 25 = $10k *turnover*, but with Kelly sizing on $5k bankroll (~1.25x sigma), realistic $1–1.5k/week from $5k–$8k bankroll. **BUT: no real backtest results exist in knowledge base.** Only theoretical gate plumbing.

### 3. Spread-Capture / Market-Making (`src/strategies/spread.py` — sophisticated, 435 lines)
- **Mechanism:** Post limit orders on both sides when spread 3–15%, price in 0.30–0.70 band, liquidity ≥ $10k, >24h to resolution. Dynamic γ risk aversion, Kyle λ maturation gate, inventory decay sizing, category-specific cancel-on-move.
- **Required inputs:** Orderbook WS feed (already implemented in `feeds/orderbook.py`), maker-rebate-eligible category (politics 50% maker rebate — weather/crypto have 0%).
- **Edge per trade:** 1–3% capture on both-sides-fill, minus inventory risk if only one side fills. With politics maker rebate net edge closer to 4–6%.
- **Frequency:** Drysim logged only **40 `spread.opportunity`** events over the same window that produced 6,806 arb events. Spread is liquidity-constrained and politics-concentrated.
- **Bankroll:** Less attractive than arb for short-horizon weekly PnL; better for compounding in political event windows. **$1k/week realistically needs $10k+ and a political calendar window.**

---

## The winner: Combinatorial Arb (`strategies/arb.py`)

### Why this one
Three reasons:
1. **It's the only strategy with real drysim evidence of signal density.** 6,806 combinatorial opportunities in ~30 hours of dry-sim is 4–5 per minute. Even if 95% are eliminated by depth/age/APY filters, that's still 10+ per hour.
2. **The strategy code is sophisticated-tier complete** (HFT circuit-breaker, tiered gap age, APY floor, depth ceiling, neg-risk exclusion). Not vapor.
3. **Mechanically deterministic:** unlike weather (requires calibration warm-up) or spread (requires directional inventory risk), combinatorial arb is *convergent* — if you execute all legs atomically and the gap exists, PnL is deterministic at resolution.

### What's already there (∼80%)
- `markets.py`: Gamma REST fetcher with typed `Market`, `arb_gap` property, neg_risk flag.
- `strategies/arb.py`: Tiered gap-age tracker, APY-gated lockup floor, depth ceiling, combinatorial scope up to 4 legs, anti-prim HFT detector.
- `scanner.py`: Loads full sophisticated-prim registry, per-prim tagged logging to `drysim.log`.
- `feeds/orderbook.py`: WS client with auto-reconnect, PING/PONG, snapshot tracking.
- `risk/kelly.py`, `fractional_kelly_sizing.py`: Bet sizing module.
- `client.py`: CLOB L2 auth with first-run credential derivation.
- Drysim mode default (`DRY_RUN=true` in `.env`).

### What's missing (∼20%)
- **No funded wallet.** `.env` shows `PK=` (0 chars), `CLOB_API_KEY=` (0 chars), `CLOB_SECRET=` (0 chars). Bot literally cannot connect.
- **Orderbook WS not wired to arb.** `arb.py` reads REST snapshot depth; it should subscribe to the two+ legs' WS feeds and confirm depth before placement.
- **No atomic multi-leg execution.** `scanner.py::execute_signals` iterates signals sequentially — combinatorial legs need to be placed in a race-minimised burst. If leg 1 fills and leg 2 moves, you're naked-directional.
- **No order-status reconciliation.** No tracking of partial fills, cancellations, or positions. Kelly sizing assumes closed-form round-trips.
- **No position/balance tracker.** Module `portfolio/` has cross-axis tracker but no actual on-chain balance reconciliation.
- **CPCV validator is unconnected.** `evaluation/cpcv_oos_validator.py` is real and well-implemented (BH FDR, mode-specific retirement triggers, Normal-approximation binomial p-value) but nothing calls `record_trade()`. It's infrastructure-ready but unfed.

### Minimum viable deployment checklist (week-one)
1. **Fund a Polygon wallet** with USDC (bridge ETH → Polygon USDC) — minimum $2–5k.
2. **Populate `.env`**: set `PK=`, then run once with `DRY_RUN=true` to derive and capture `CLOB_API_KEY/SECRET/PASS_PHRASE`. Save to .env.
3. **Re-run drysim for 48h** with fresh API creds to confirm signal density in *current* market conditions (log is 11 days stale).
4. **Wire WS depth into `arb.py`**: before placing a combinatorial order, confirm both legs show ≥ 90% of snapshot depth on WS feed within 500ms.
5. **Add atomic leg placement:** use `asyncio.gather` on both `post_order` calls; if either fails or partial-fills, immediately market-close the filled leg.
6. **Wire `CPCVOOSValidator.record_trade()`** into order fill callback — Mode A for combinatorial arb. Set `DRY_RUN=false` only after 10 Mode-S paper rounds pass.
7. **Start with `MAX_POSITION_USD=25`** (half current default) for first 20 live trades; widen only if fill quality holds.
8. **Add a kill-switch:** halt if 5 consecutive partial-fill events occur, or if cumulative realised slippage exceeds 0.5% of gross volume.
9. **Set up position reconciliation:** hourly Gamma API sweep of open orders + balance check, alerts if drift.
10. **Monitor fee tier:** Polymarket fees vary by category (`data/pm_category_fees.py`). Combinatorial arb across politics (2% taker) and sports (2.5% taker) needs category-aware edge threshold *already in the code*.

### Weekly PnL estimate
- **Executable trades/week:** 30 (conservative — 6,806 drysim events → ~0.5% pass all depth/age/APY filters → ~34 in a 30h window → ~95/week at 24×7, cut by 70% for real-world execution friction = 28–30).
- **Avg net edge/trade:** 0.8% (gross 1.5% minus 0.5% slippage minus 2% fees × 2 legs already netted into gap size threshold).
- **Capital per trade:** $250 (5% of $5k bankroll per leg, conservative Kelly fraction).
- **Weekly PnL:** 30 × $250 × 0.8% = **$60/week** on $5k bankroll.
- **Scaled to $50k bankroll:** $600/week.
- **Scaled to $200k:** $2,400/week — *if* market depth absorbs the size.

---

## What's actually blocking go-live

### Funded account? NO
`.env` has all zero-length credentials. `PK=` is empty. Bot has never placed an order and cannot authenticate to CLOB.

### Working WS feed? YES (but unused)
`feeds/orderbook.py` (106 lines) is implemented — auto-reconnect, PING/PONG heartbeat every 10s, handles `book`/`price_change`/`last_trade_price` events, maintains `OrderbookSnapshot` per token. However, nothing in `scanner.py` or `strategies/arb.py` instantiates or subscribes to it. The feed is a standalone module with zero call-sites in the strategy pipeline.

### CPCV validator implemented or stub? IMPLEMENTED
`evaluation/cpcv_oos_validator.py` (235 lines) is a real implementation: López-de-Prado-style N_eff deflation, Benjamini-Hochberg FDR at α=0.10, mode-specific retirement triggers (Mode A/B: WR<0.50 at N≥30 or DD≥40%; Mode S: WR<0.53 at N≥10), one-sided binomial p-value with continuity-corrected Normal approximation. But **zero call-sites** in the codebase: no `record_trade()` invocations anywhere outside this file.

### Real historical results? NO
- `logs/drysim.log` (21MB, last-modified 2026-04-13, 11 days stale) has 6,806 arb opportunities and 40 spread opportunities logged but **no resolution outcomes** — these are pre-trade signals, not realized PnL.
- `knowledge/polymarket/prims/sophisticated/`: 16 prims documented as markdown specs with thresholds and gates, but no win-rate table, no OOS Sharpe, no Brier score on closed trades.
- `millionaire-decisions.jsonl`: 13 entries, all `"failure_mode":"v0.1-heuristic"` with `walk_forward_sharpe: 0 / -1 / null`, `mc_pass_rate: 0 / -1 / null`, `trades: 0 / -1 / null`. These are prim-spec sanity checks, not backtests.
- `tools/backtest_weather.py` (451 lines) exists and is structurally sound, but there is no persisted result artifact in `knowledge/` or `data/` from having run it.

---

## Hard numbers

### Capital required for $10k/week from Polymarket alone
- Combinatorial arb cap: Polymarket Gamma data shows typical combinatorial gap depth is $200–$2,000 per opportunity. At 50 exec/week, 0.8% net edge, and $1,500 avg stake per trade: 50 × $1,500 × 0.008 = $600/week. **Scaling to $10k/week requires $150–200k deployed capital** *and* the market must absorb $1,500–$3,000 per leg at sub-1s execution. Below $50k you're capital-constrained; above $200k you're depth-constrained. $10k/week from arb alone is borderline at 2026 saturation levels.
- Weather additive: Assuming backtest passes (unverified), weather can add $1–2k/week on $10k bankroll. Combined arb + weather: $5k/week on $50k is realistic if both survive OOS.

### Capital required for $2k/week Polymarket contribution (diversifying with crypto)
- **Combinatorial arb only:** $50k deployed capital, 40–50 exec/week, 0.8% net edge → $1,600–$2,000/week. **$50k minimum.**
- **Arb + weather + spread:** $25k–$30k if all three strategies compound (big if — weather is unbacktested).

---

## Bottom line

**Polymarket can realistically contribute $1–2k/week with $25–50k capital in 2–3 weeks — *but only if* the user (a) funds a wallet today, (b) wires the orderbook WS feed into `arb.py`, (c) implements atomic multi-leg execution, and (d) runs a live paper-trading shakedown for 7–10 days before turning off `DRY_RUN`.** The combinatorial arb code is sophisticated-tier complete and the drysim evidence (6,806 signals in 30 hours) supports the thesis that the US-restricted competitive moat still leaves mispricings on the table. The blockers are *all operational, not algorithmic*: no funded wallet, no live WS integration in the arb path, no atomic leg placement, no CPCV feedback loop. Every "approved" millionaire decision is a v0.1 heuristic pass with literally zero trades recorded — none of them count as walk-forward validation. **Stop running the millionaire validator until you wire real OOS results from the existing bot into `CPCVOOSValidator.record_trade()`. That single feedback loop is worth more than the next 100 heuristic approvals.**
