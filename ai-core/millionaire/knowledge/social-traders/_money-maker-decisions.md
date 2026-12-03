# Money Maker — Social-Trader Copy Pipeline: Capital & Unit Economics

**Owner:** Money Maker agent
**Date:** 2026-04-23
**Tag:** REVENUE-DIRECT, time-to-revenue 30-90d
**Bankroll currency:** AUD unless noted

---

## The 7 Decisions

### 1. Capital ceiling for the FIRST live trade — **AUD 2,000**
$500 is too small: AU FX/CFD min lot sizing on IG/Pepperstone (0.01 lot ~ $1k notional) means a 0.5% stop on $500 is ~$2.50, smaller than the spread+commission round-trip on most pairs. $10k+ is premature before the signal-ingestion pipeline has been smoke-tested on real fills, slippage and latency. $2k buys real-money behaviour (slippage, fills, emotional logging) at survivable cost.

### 2. Per-trade risk budget — **0.5% for first 5 trades, then 1.0%**
First 5 are *infrastructure tests*, not edge tests — point is to verify signal-to-fill latency, broker rejection rates, FX conversion drag, and whether the trader's posted entry is even reachable. After that, step to 1.0%. Standard 1-2% assumes you've already qualified the signal source; we have not. Reject 2% — Yuji is one bad week from a 20% drawdown and then a behavioural decision, not a statistical one.

### 3. 90-day total experiment bankroll — **AUD 10,000 (hard kill)**
This is *the most you can lose before the experiment dies*, not your account size. AUD 10k = ~5x the live-trade ceiling, leaves room to scale capital from $2k to ~$8k mid-experiment if early data is positive, and keeps the maximum learning cost at roughly 2 weeks of Yuji's billable Deloitte time. Any larger and the sunk-cost bias starts running the decision instead of the data.

### 4. Per-trader allocation — **(b) Sharpe-weighted, capped at 50% to any one trader**
Pure even-split ignores signal quality; pure concentration ignores that "verified" Sharpe on IG/eToro is overstated by survivorship and selection. Weight by *verified* (forward-tested, slippage-adjusted) Sharpe but cap any single trader at 50% of allocated copy-capital so one blow-up cannot end the experiment. If only 1 trader passes vetting, cap them at 50% and hold the rest in cash — do not relax the cap to fit the trader pool.

### 5. Monthly operating cost & break-even

| Line item | Monthly AUD | Notes |
|---|---:|---|
| eToro / ZuluTrade access | 0 | free-tier sufficient for vetting |
| IG Markets / Pepperstone account | 0 | spread-based, no monthly |
| IBKR market data (US equities + opt) | ~15 | [estimate — validate] |
| Polymarket NY VPN | ~15 | Mullvad/Proton |
| Scraping + IG/X data tools | ~50 | [estimate — validate] |
| VA hours (5h/wk @ AUD 25) | ~500 | signal logging, screenshot QA |
| LLM API (signal classification) | ~80 | [estimate — validate] |
| Spreads + commission drag | ~200 | est. 40 trades/mo × ~AUD 5 round-trip on $2k @ 1% |
| **Total monthly opex** | **~AUD 860** | |

**Break-even on AUD 8,000 average deployed capital @ 1% risk:**
- Need monthly net P&L ≥ AUD 860 → +10.75% gross monthly return on deployed capital
- At 1% risk × ~40 trades/mo, break-even win-rate at 1.5R avg payoff ≈ **57%**
- At 1R payoff (typical for copied retail signals): break-even win-rate ≈ **65%** — this is where the math gets brutal

### 6. 90-day profitability hurdle to continue — **AUD +1,500 net (after costs) over the full 90d**
That's +5%/mo on AUD 10k bankroll, modest but unambiguously positive after opex. Below this number the signal isn't paying for the VA, let alone for Yuji's time. If the pipeline is at break-even (covering opex but no profit) we kill it — break-even is a slow-bleed, not a business.

### 7. The honest "is this expected to work" call

Academic record is not kind. Pelster & Hofmann (2018) on eToro's social-trading network: ~80% of copiers underperform a passive benchmark. Glaser et al. on Wikifolio: copy-traders on average lose money net of fees within 12 months. eToro's own "Popular Investor" cohort survival is heavily survivorship-biased — the ones you see are the ~5% who didn't blow up. IG/Instagram "trader" cohort is *worse* — almost zero forward-track-record verification, and many monetise via signal subscriptions or broker rebates rather than P&L.

**Realistic 90-day outcome at AUD 10k bankroll, 1% risk, 3 vetted traders:**

| Percentile | Net P&L (AUD) | What happened |
|---|---:|---|
| P10 (bear) | **–6,500** | 1-2 traders blow up; max drawdown hits kill switch around day 45 |
| P50 (base) | **–1,200** | Costs eat marginal edge; pipeline works mechanically but signals are noise |
| P90 (bull) | **+3,500** | One trader has a genuine edge survives vetting; net ~+12% on bankroll, pays for the VA |

**Bias-adjusted expected value: negative.** The pipeline's value is almost entirely in (a) building the signal-ingestion + execution infra, which is reusable for the other millionaire verticals, and (b) generating a *real* dataset to identify the rare 5% trader with edge. Treat this as paid R&D, not as an investment.

---

## Kill Criteria (any one triggers shutdown)

1. Cumulative drawdown on bankroll hits **–AUD 5,000** (50% of experiment fund) at any point
2. Any single trader causes **>AUD 2,000** drawdown (50% of their cap)
3. Day 60 net P&L is worse than **–AUD 2,500** (extrapolates to missing the +1,500 hurdle)
4. Signal-to-fill latency exceeds **3 minutes** average — copy edge is gone
5. VA / data costs exceed **AUD 1,200/mo** without commensurate signal volume
6. Best vetted trader's verified live Sharpe falls below **0.5**

---

## What I would NOT do here

I would not let Yuji start at $10k+ "to make the math work" — the math doesn't work yet, and the temptation to size up because spreads feel proportionally smaller is exactly the bias that turns a learning experiment into a real loss. I would not pay for any IG-influencer paid signal group, ever — that monetisation model is the tell that the edge isn't in the trades. I would not copy any trader without ≥90 days of forward-tracked, broker-statement-verified P&L (screenshots are not evidence). I would not concentrate >50% on the "obvious winner" — survivorship bias makes the highest visible Sharpe the most likely fraud. And I would not extend the 90-day window if results are mid — the kill criteria exist to protect Yuji from himself, not to be renegotiated at day 85.

---

## 120-word Summary

- **#1 First live trade ceiling:** AUD 2,000 — large enough that spreads/commissions bite realistically, small enough that infra bugs don't cost real money.
- **#2 Per-trade risk:** 0.5% for first 5 trades (infra test), then 1.0%. Reject 2% — too fragile pre-edge-validation.
- **#3 90-day bankroll:** AUD 10,000 hard kill. Caps learning cost at ~2 weeks of Yuji's day-job time.
- **#4 Per-trader allocation:** Sharpe-weighted with 50% single-trader cap. No blow-up should end the experiment.
- **#5 Monthly opex ~AUD 860;** break-even at 57-65% win rate on copied signals — brutal hurdle.
- **#6 Continue threshold:** ≥AUD +1,500 net over 90d, otherwise kill.
- **#7 Honest call:** P10 –6.5k / P50 –1.2k / P90 +3.5k. Expected EV negative — value is in infra + dataset, not P&L. Treat as paid R&D.
