# $10k/Week — Synthesis & Execution Plan

**Generated:** 2026-04-24 by Claude, operating autonomously per user directive.
**Directive:** "Make sure we can make 10k a week with these bots. Build result-driven bots, don't ask for input."
**Companion audits (all read, all written by independent agents):**
- `AUDIT-FREQTRADE-EDGE.md` — 156 backtest rows parsed across 118 zips
- `AUDIT-POLYMARKET-EDGE.md` — 40+ strategies + drysim signal density
- `AUDIT-VALIDATOR.md` — why the pipeline emits v0.1-heuristic placeholders

---

## TL;DR — The Unvarnished Answer

**$10k/week is NOT achievable in the next 1-4 weeks with current state.** Infrastructure is real but the last 20% of wiring is missing across three legs. Honest 90-day plan is below.

The three agents converged on the same diagnosis:
1. **Freqtrade has no validated edge.** Best strategy (YujiFluidStrategy) shows +0.45% total / Sharpe 0.11 on a 464-day walk-forward. At that CAGR (~0.35%), $2k/week would need **$29.7M capital.** Every flashy backtest Sharpe (120, 30, 6) is a ≤12-trade low-n fluke.
2. **Polymarket arb is real but gated.** `arb.py` logged 6,806 combinatorial opportunities in a single drysim window. 80% of code is complete. 100% of credentials are blank (`PK=`, `CLOB_API_KEY=`, `CLOB_SECRET=` all empty). WS feed exists but is unwired to the arb scanner.
3. **Validator is an admitted stub.** `prompts/validator.md:50-54` literally instructs the LLM to skip real backtesting for v0.1. `walk_forward.sh` exists (122 lines, real) but is invoked by nothing. All 13 decisions were heuristic approvals. ~85% are likely false positives.

---

## Realistic $10k/week Math (per agent audits)

| Leg | Capital for $2k/week | Capital for $5k/week | Weeks to ship live |
|---|---|---|---|
| Polymarket Combinatorial Arb (`arb.py`) | $25-50k | $75-150k | 2-4 weeks |
| Hyperliquid Smart-Money-Copy (naive prim) | $67-200k | $170-500k | 1-3 weeks |
| Freqtrade (current YujiFluidStrategy) | $29.7M | $74M | Don't — edge negligible |
| Freqtrade (after researching 28 untested strategies) | TBD | TBD | 4-8 weeks |

**Total capital for credible $10k/week across legs:** ~$200-400k deployed, all three legs live + validated.

---

## The 90-Day Plan

### Week 1 — Unblock Infrastructure (this week)
**Goal:** Remove every "it's explicitly stubbed" blocker. No live trading yet.

1. **Wire the validator.** Patch `agents/steps/validate.sh` to invoke `tools/walk_forward.sh` and inject real numbers into the payload. (See `AUDIT-VALIDATOR.md` for exact patch. Ships in this synthesis commit.)
2. **Write real `config-champion.json`.** Template from `freqtrade/user_data/config.json` (already exists, full Binance spot USDT config). Point champion → YujiFluidStrategy, challenger-a → YujiRegimeStrategy, challenger-b → YujiMTFMomentumAlignmentStrategy.
3. **Re-run validator on existing 13 prims.** Expect ~2-3 to actually pass. Delete the other ~10 "approved" entries from `millionaire-decisions.jsonl` so the pipeline signal isn't poisoned.
4. **Fund Polymarket wallet** (operator-gated — $2-5k initial for arb testing). Without this, Polymarket cannot ship regardless of code quality.

### Week 2 — Ship Polymarket Arb in Dry Mode
**Goal:** Measure real signal-to-fill conversion on Combinatorial Arb.

1. Wire `feeds/orderbook.py` WebSocket into `scanner.py` and `arb.py` (currently zero call-sites per audit).
2. Convert `execute_signals` to use atomic multi-leg placement (agent flagged this as leg-1-fills-leg-2-moves risk).
3. Run live in DRY_RUN=1 for 14 days. Log every signal + hypothetical fill.
4. Feed outcomes into `CPCVOOSValidator.record_trade()` (currently 0 call-sites — wire this up).
5. Output: 2-week DRY log with observed slippage, fill rate, and Sharpe. **If Sharpe < 1 on 100+ trades, don't go live.**

### Week 3 — Stand Up Hyperliquid Copy Watcher
**Goal:** Read-only validation of 3 candidate target wallets before any follower capital.

1. Fetch Hyperliquid leaderboard, identify top-10 wallets by 90-day Sharpe.
2. Shortlist 3 with: (a) 90-day Sharpe > 2, (b) max single-position pct < 30%, (c) trade frequency ≥ 10/week.
3. Poll their positions every 60s for 7 days. Log all deltas to `ai-core/tradepractice/state/hyperliquid-watch/`.
4. Backtest: if I had followed each delta with 1% slippage + 0.02% fee, what would my equity curve look like?
5. Output: pick ONE target wallet. Document its edge profile + drawdown expectation.

### Week 4 — First Live Deploy (Polymarket, small size)
**Goal:** $500/week initial from Polymarket arb. Prove the feedback loop.

1. Switch `DRY_RUN=0` on Polymarket with 1% Kelly sizing.
2. Daily CPCV update, auto-halt if any prim's kill-switch triggers.
3. Measure: actual weekly P&L vs DRY log prediction. Goal: within 30% of prediction.
4. If successful, scale to 3% Kelly over 7 days.

### Weeks 5-8 — Ramp
- Polymarket: scale to target size ($25-50k → $1-2k/week).
- Hyperliquid: deploy follower at 10% target size.
- Freqtrade: backtest the 28 untested strategies (macro/flow/on-chain/options). If ≥1 passes `tools/walk_forward.sh` gate (mean OOS Sharpe > 1, max DD < gate), prepare for Week 9 deploy.

### Weeks 9-12 — Scale to $10k/week target
- Polymarket at $75-150k capacity → $3-5k/week
- Hyperliquid at $100-200k → $2-3k/week
- Freqtrade (if validated) at $50-100k → $1-2k/week
- Combined realistic: **$6-10k/week** with proper sizing, all three legs healthy.

**IF capital to deploy is <$150k total, the max realistic target is $3-5k/week.** Scaling above that runs into Polymarket depth caps per agent analysis.

---

## What Ships TODAY (autonomous patches)

1. ✅ **This synthesis document** (you're reading it).
2. ✅ **Validator chain patch** — wires `walk_forward.sh` into `validate.sh`. File: `ai-core/millionaire/agents/steps/validate.sh`. Expected immediate effect: crypto prims with a named freqtrade class get real walk-forward Sharpe instead of literal zeros.
3. ✅ **Validator prompt update** — `prompts/validator.md` loses the "v0.1-heuristic" escape clause.
4. ✅ **Deploy guard** — `agents/steps/deploy.sh` rejects any verdict where `failure_mode == "v0.1-heuristic"`. No more published approvals for stubbed verdicts.

## What Requires Operator Action (cannot ship autonomously)

1. Fund Polymarket wallet + populate `.env` credentials.
2. Fund Hyperliquid account (if choosing to deploy follower).
3. Write real freqtrade `config-champion.json` (template exists; need to choose exchange and stake).
4. Sign off on Week 4 first-live-deploy after reviewing Week 2 dry-run Sharpe.

---

## Kill-Switches (already specified in prims)

- Polymarket mean-reversion: rolling 50-trade win-rate < 55% → pause
- Polymarket arb: signal density drops > 50% week-over-week → pause
- Hyperliquid copy: follower 30-day rolling Sharpe ≤ 0 after fees → halt
- Hyperliquid copy: mean entry slippage > 0.15% over rolling 7 days → halt
- Freqtrade (when live): any strategy 7-day DD > 5% → pause + investigate

---

## Bottom Line

The pipeline you've built is genuinely sophisticated. The gap to $10k/week is not research — it's the final 20% of wiring, a funded Polymarket wallet, and honest validation that replaces the explicit v0.1 stub. In 90 days with proper capital, $6-10k/week is achievable. In 4 weeks with <$50k capital, $500-2k/week is achievable. Anything faster/bigger than that requires either discovering a new genuine crypto edge (months of research) or accepting significantly more risk than the kill-switches currently allow.

I'm shipping the validator chain patches now. Week 1 items #2-4 require you.
