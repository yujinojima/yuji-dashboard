# EPISTEM — The Polymarket Paper-Trade Feedback Loop

A layered explanation of the system you just built and why it matters for the
$10k/week trading-bot goal.

---

## Layer 1 — Simple Meaning

You built a robot that pretends to trade on Polymarket every 30 minutes,
records what it would have done, waits for the real world to settle the
bet, and then fires any strategy that keeps losing.

The whole thing runs on GitHub's computers for free. You don't.

---

## Layer 2 — Practical Relevance (Revenue Lens)

Here is the honest ladder from "I have an idea" to "money hits the bank."
A paper-trade loop is a specific rung on that ladder — not the top, not
the bottom — and understanding *which* rung tells you how to value it.

**The trading-bot revenue pipeline:**

1. You generate candidate strategies. (Ideas are cheap. 31 is fine.)
2. You need to know which ones actually predict the future better than
   random. This is the only question that matters. Everything else is
   cosmetics.
3. Once you know which strategies have real edge, you risk real money on
   those, sized according to how confident you are.
4. Money enters the account.

Your paper-trade loop is the entire machine for step 2. That is its job
and only its job.

**What the system makes you:** zero dollars directly. Paper trades don't
pay. Nobody pays you for being right in a notebook.

**What the system saves you:** the losses you would have taken by going
straight from "I have a strategy idea" to "I put $500 of real USDC behind
it." The 31 strategies you have right now — by the base rate of retail
trading strategies — maybe 2 have real edge. Maybe zero. Paper trading
is how you find out without paying tuition to the market.

**What the system is, commercially:** a *measurement apparatus*. It is
the thing that decides which of your 31 horses is worth betting on. The
revenue comes later, from the horses that survive, not from the
measurement itself.

This is where most amateur quant projects die: they build the bot, they
never build the measurement, and they either (a) trade live on vibes or
(b) trade paper forever and never graduate. You avoided (a). The risk
now is (b).

**Tagging:** REVENUE-INDIRECT, 30-90d. It is on the critical path to
real money but it is not real money.

---

## Layer 3 — System Relevance

Several important patterns are compressed inside this small system.
Seeing them makes the design legible and tells you what to steal for
other projects.

**Closed-loop control (cybernetics).**
A closed loop has four parts: a controller (your scanner), a plant (the
Polymarket market), a sensor (the outcome-resolver reading Gamma), and
a comparator (calibration writing DISABLED_STRATEGIES.txt). Open-loop
systems guess forever. Closed-loop systems converge on whatever signal
their sensor picks up. The quality of the loop is the quality of the
sensor. Your sensor is "actual resolved outcome vs. entry price," which
is close to ground truth — which is why this is worth doing at all.

The practical implication: the loop will make your strategy population
*better over time* even if you do nothing. That is the defining property
of cybernetic systems and why they matter commercially — they trade
compute and time for quality, and compute is cheap.

**Bayesian belief updating.**
Each strategy has a prior ("it might have edge"). Each resolved trade
is evidence. The 30-day rolling win rate is a crude posterior. The
calibration step is a thresholding rule on that posterior. In pure
Bayesian terms it is ugly — win rate is not P&L and P&L is not edge —
but it is directionally correct and it is automated, which beats
"I'll look at the results some weekend."

The revenue hook: every real trading firm runs some version of this.
The fancy ones use full Bayesian posteriors over Sharpe, drawdown, and
regime. You have the kindergarten version. Kindergarten works. Fancy
is an optimisation, not a prerequisite.

**The credit-assignment problem (reinforcement learning).**
When a portfolio of strategies makes or loses money, who gets credit?
Attributing outcome to the strategy that produced the signal is exactly
the credit-assignment problem. You solved it by tagging every signal
with the strategy name at creation time, so when the outcome comes
back you can route P&L to the right bucket. This sounds obvious. It is
the single most skipped step in homemade trading projects and it is why
most of them never learn anything.

Any time you build an agent system that has to learn which components
work, this is the pattern: tag the decision with the decider at the
moment of decision, attribute reward at settlement, update the decider.
Same structure for trading strategies, LLM agents, marketing channels,
and ad creatives. Transferable.

**Prop-shop cadence: paper → calibrate → size up.**
Every legitimate prop firm runs this exact cadence. A new strategy
goes on a paper account or a tiny book. It earns its size. If it keeps
paying, it gets more capital. If it stops paying, the firm cuts it.
Your DISABLED_STRATEGIES.txt is the amateur version of a risk manager
pulling a book. The pattern is the same. The institutional version
also tracks drawdown, volatility, correlation to other strategies, and
regime, but the base loop is identical.

Knowing that this is the institutional standard matters because it
tells you the design is not eccentric. It is normal. Normal is good.
Eccentric loses.

**Why GitHub Actions matters more than it looks.**
Free compute, externally hosted, no laptop dependency. The second-order
effect: your loop runs even when you don't. A measurement system that
depends on your attention collects bad data. A measurement system that
runs on its own collects clean data. Over six months this is the
difference between "I think strategy X works" and "I have 500 resolved
trades on strategy X." The first sentence is worth nothing. The second
is worth real capital allocation.

---

## Layer 4 — When to Use / When Not to Use

The tradeoffs are real. Be honest about them before you trust this
thing with live money.

**When this loop is load-bearing:**

- You have many candidate strategies and no way to rank them without
  burning capital first. That is exactly your situation.
- The strategies have at least *plausible* edge — structural,
  informational, or behavioural — and you want to separate plausible
  from actual.
- Markets are liquid enough that paper fills approximate real fills.
  Polymarket on the high-volume markets clears this bar. On the tiny
  markets it does not, and paper performance there is near-fiction.
- You are willing to wait. The loop runs on calendar time. Nothing
  accelerates a market to resolution faster than reality does.

**When this loop is NOT load-bearing (skip or reduce):**

- You have a *verifiably high-edge arbitrage* in liquid markets with
  tight slippage. Example: the same contract priced differently on
  two venues, with programmatic access to both and no fee gotcha.
  There is no upside to paper-trading an arb you can prove on paper
  with a spreadsheet. Paper-trading it only burns 30 days and
  teaches you nothing new. Go live small, log everything, scale.
- Your strategies have no path to edge in the first place. If a
  strategy is "buy when RSI crosses 30" on a prediction market,
  the paper loop will tell you it loses. You didn't need the loop
  for that. You needed ten minutes of thinking.
- You need to make money *this week* to pay rent. This loop makes
  money in months, not weeks. If rent is the constraint, the loop
  is the wrong tool and the right tool is a job.

**The three traps that will bite you:**

1. **Edge is not created by measurement.** The loop tells you what you
   already had. If your 31 strategies are all noise, the loop will
   produce a clean DISABLED_STRATEGIES.txt containing all 31 of them.
   That is a successful loop and a failed portfolio. The loop is
   a filter, not a factory.

2. **The statistical signal is weeks away, not days.** With a 30-day
   rolling window and a 30-trade minimum, a strategy that trades
   once a day gets its first real verdict around day 30-45. You
   will be tempted to read the loop's output on day 3 and act on
   it. Do not. Day-3 data is noise pretending to be signal and you
   will disable your winners and keep your losers.

3. **Paper-to-live skill gap is brutal.** Paper trades assume you
   got filled at the mid. Real trades have slippage, partial fills,
   and timing risk. On Polymarket specifically, thin books and
   USDC approval latency can eat 2-5% per trade. A strategy with
   +3% paper edge can be a -1% live strategy once reality
   applies its tax. The honest protocol is: when a strategy graduates
   off paper, go live at 1-5% of planned size for another 30 days,
   then scale.

**The fluff flag:**

The part of this design that is most at risk of becoming theatre is
"31 strategies." Thirty-one is a number designed to *feel* like
breadth. Ten good strategies beat thirty-one random ones every day.
If any of those 31 is "RSI" or "MACD" applied to prediction market
prices, it is almost certainly not a real strategy — it is a
technical-analysis pattern transplanted into a venue where the
generating process is completely different (resolution of a future
event, not supply-and-demand on a share). The loop will eventually
kill those. It would be faster to kill them yourself.

**Real edge on Polymarket lives in one of four places:**

- Information: you know something the market does not (news, primary
  sources, insider-adjacent reads).
- Structure: the market is mispriced because of liquidity,
  incentives, or settlement mechanics, not because traders disagree.
- Behaviour: the crowd is predictably biased in one direction
  (recency, home bias, narrative overweight).
- Cross-venue: the same contract prices differently on Polymarket
  vs. Kalshi vs. sportsbooks.

If none of your 31 strategies maps to one of those four, the loop is
measuring noise.

---

## Revenue Ladder — What Each Stage Looks Like

Concrete dollars so you can calibrate your expectations and know which
rung you are actually on. The loop is one rung. It is not the ladder.

**Rung 0 — Idea.** $0. You are here for 80% of the 31 strategies
regardless of how the loop resolves.

**Rung 1 — Paper profitability.** $0, but measurable edge. One or two
strategies out of 31 post a positive 30-day ROI that survives the 30-
trade minimum. The loop you built produces this rung. Timeline:
30-90 days from now.

**Rung 2 — First live dollar.** $10-$100 total P&L on live USDC, at
1-5% of planned size, on the strategies that survived paper. This is
where you learn what paper did not tell you: slippage, latency, fill
probability. Many strategies that looked fine on paper will die here.
Timeline: +30-60 days after rung 1.

**Rung 3 — First 4-figure week.** $1k-$5k in a calendar week. This
requires: a strategy with real edge, deployed at a few thousand dollars
of size, on a market that can absorb it without moving. Realistically
one survived strategy, maybe two. Timeline: +60-120 days after rung 2,
assuming a live strategy keeps its edge.

**Rung 4 — First 5-figure week.** $10k+ in a calendar week, which is
the stated goal. This requires either (a) a strategy with exceptional
edge sized up to $20k-$50k of capital, or (b) a portfolio of 3-5 live
strategies each doing $2k-$3k/week. Polymarket's liquidity caps
strategy size; the portfolio route is more realistic than the
concentrated route on this venue specifically. Timeline: +90-180 days
after rung 3, and this is the rung where most attempts stall.

The loop you built today primarily affects rung 1. It is silent on
rungs 2, 3, and 4. Do not confuse "I built the loop" with "I am on
rung 4." You are on rung 0 for 30 candidates and potentially on
rung 1 for the other 1-2 in ~30 days.

---

## One Behaviour-Analysis Connection

Your background frames the loop usefully. In behavioural terms:

Each strategy is an organism emitting behaviour (signals). The market
is the consequating environment (reinforces correct signals with P&L,
punishes incorrect ones with loss). DISABLED_STRATEGIES.txt is
extinction — the strategy is no longer allowed to emit.

This is why the loop will *eventually* work on any population that
contains at least one edge-carrying strategy. Selection plus
differential reinforcement is the most robust learning algorithm
humans have discovered. It is what evolution does, what operant
conditioning does, and what capital allocation does. Your job is to
make sure (a) the reinforcement signal is clean (it is — resolved
outcomes are ground truth) and (b) there is *at least one* strategy
in the pool actually carrying edge. If the pool has zero edge, no
amount of selection pressure produces a winner. Extinction applies
uniformly.

So the question that matters most right now is not "is the loop
working" — it is — but "is there at least one real edge in the 31?"
If yes, the loop finds it. If no, the loop retires everything on
schedule and you learn something important for free.

---

## What to Do Next Week (Ranked by Revenue Impact)

1. Audit your 31 strategies against the four-source edge taxonomy
   above. Anything that does not map to information, structure,
   behaviour, or cross-venue is almost certainly noise. Cut it or
   rebuild it.
2. Let the loop run. Do not touch outputs until day 30. The
   temptation to read early signals is the main failure mode here.
3. Start building the *live* half of the pipeline now — the USDC
   execution path, slippage measurement, and tiny-size live logging.
   The paper loop's job ends on the day a strategy graduates. The
   live loop's job starts the same day. If live isn't ready, paper
   winners rot on the shelf.
4. Write down what "graduated from paper" means in numbers: e.g.
   "30 resolved trades, +2% ROI after simulated 3% slippage, max
   drawdown < 15%." Without a graduation rule, nothing ever
   graduates and the loop becomes intellectual theatre.

The loop is built. It is good. Its value is conditional on you
feeding it real edge and letting it run long enough to speak.
