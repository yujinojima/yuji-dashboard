# Prop-Firm Fixed-RR Throttle (Risk Process Prim)

**Source:** @bard.fx (rejected as copy-source — see `traders/bard-fx.md`)
**Asset class:** Process — applies to all instruments
**Sophistication tier:** naive (process-prim, not edge-prim — flagged separately for clarity)

## Concept (50 words)
A capital-preservation discipline pulled from Bard's prop-firm content: cap risk at 0.5–1.0% per trade, target a fixed minimum 1:1.5 RR per setup, take only one or two setups per session, and hard-stop the trading day after two losing trades or one losing day at 3% drawdown. Designed for prop-firm challenge survival, but generalises to any sized account.

## Edge thesis
This is **NOT an edge prim** — it does not produce alpha. It is a *survival* prim that prevents the most common failure mode of intraday discretionary scalping: revenge-trading after a loss into prop-firm daily drawdown trips. The mathematical case is straightforward — bounded daily loss + bounded per-trade loss makes ruin probability vanishingly small for any positive-EV underlying strategy. Documented across prop-firm pass-rate research (For Traders, Babypips Prop Firm Survival Guide). Bard's content endorses this discipline implicitly through his prop-firm sponsorship constraints (NextLevelFunded). Including it here because the *constraint* is the prim — and the constraint substantially improves expected drawdown profile of every other prim it wraps.

## Setup conditions
- **Account context:** Prop-firm challenge accounts with daily drawdown rules (3-5% typical), or any retail account where survival > optimisation.
- **Pairs with edge prims:** Wraps any of the other Bard prims (no-wick momentum, NY killzone FVG retest, pre-NY range break, OB-FVG confluence). Without an underlying edge, this prim is just slow bleeding from spread/commission.

## Entry signal
Not an entry signal — an *entry constraint*. Whenever an underlying edge prim fires, this prim governs whether the trade is taken:
1. Day's realised P&L > -2% → trade allowed.
2. Trade count today < 2 → trade allowed.
3. Calculated position size at 0.5% (first 5 trades) or 1.0% (after) account risk for the proposed stop distance.
4. Setup's pre-trade RR ≥ 1.5 (else skip — don't take low-RR setups under this discipline).
5. No trade within 30 min of an open losing trade still being managed.

If all five pass → take the trade. Else skip.

## Stop placement
Inherited from the underlying edge prim. This prim sets *position size*, not stop placement.

## Target / exit
Inherited from the underlying edge prim. This prim adds:
- Hard daily P&L stop: close all positions and stop trading at -3% account equity.
- Hard winner-day cap (optional): if up +5% on the day, close all and stop trading.

## Falsification gates (THE QC BAR)
- **Pre-entry invalidation:** Any of the five throttle checks fail → no trade. There is no overriding judgment.
- **Post-entry exit:** Hard daily-loss stop trips → close all, end day, no exception.
- **Drop-the-prim trigger:** This is a process prim — drop only if combined with backtested-positive underlying edge prims, the discipline costs > 30% of theoretical edge (i.e., over-throttling). If so, raise per-trade risk cap toward 1.5% before discarding the framework.

## Backtest sketch
- This prim is tested by **wrapping** it around any other prim's backtest and comparing:
  - Max drawdown (with and without the throttle).
  - Final equity (the throttle costs some upside — quantify the cost).
  - Daily-loss-cap hit frequency.
- Expected: throttle reduces max DD by 30-60% at a cost of 10-25% terminal-equity reduction. The Sharpe and Calmar should improve.

## Evidence from source
- "LIVE Analysis and Positions - BardFX x NextLevelFunded" — https://www.youtube.com/watch?v=okeIDbJ_D9o. The NextLevelFunded sponsored content showcases prop-firm-style risk discipline.
- Cross-reference: Babypips "Prop Firm Challenge Survival Checklist" and For Traders "5 Proven Strategies to Pass a Prop Firm Challenge" — Bard's framing aligns with the standard prop-firm discipline literature.
- Name "Prop-Firm Fixed-RR Throttle" assigned by us.

## Capacity
N/A — process prim. Scales infinitely; the constraint is account-size-relative.

## Cross-venue applicability
- **All venues** — works on Hyperliquid, FX brokers, futures, equities. Not market-structure-dependent.
- **Especially useful on Hyperliquid** because perp leverage + 24/7 markets compounds the risk-of-ruin problem; a hard daily loss-cap is genuinely valuable.
- **Already partially encoded** in Director/Money-Maker rules: 0.5% first 5 trades, 1.0% after, $10k 90-day bankroll kill — see `_executive-decisions.md`. This prim formalises the per-day version of those rules.

## Verdict
**SHIP as a process rule, not a prim.** This is not edge — it is risk discipline. Recommend incorporating into `millionaire/rules/per-trade-execution-discipline.md` rather than as a tradable prim. Its value is wrapping every other prim with bounded-loss guarantees. Effectively redundant with Money Maker's locked rules but worth codifying as an explicit "session throttle" the Tron orchestrator enforces before any trade ticket is generated.
