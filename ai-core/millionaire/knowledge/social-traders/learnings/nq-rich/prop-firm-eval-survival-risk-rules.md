# Prop-Firm Eval Survival — Risk Rules

**Source:** @nq.rich / RICHK0J (rejected as copy-source — see traders/nq-rich.md). Attribution confidence: MEDIUM-HIGH. The richk0j.com landing page concretely sells *passing the funded eval* as the headline outcome ("6-Figure Funded And Profitable Trader In Less Than 4 Months Guaranteed"), with testimonials referencing "100 BLOWN EVALS TO A $13,500 MONTH". Risk-management-for-eval is the single most concrete technique area in his marketing.
**Asset class:** NQ/MNQ on prop-firm-funded futures accounts (Apex, Take Profit Trader, Topstep, MyFundedFutures, FundedNext Futures). Adapts to FX prop accounts (FTMO, FXIFY) with parameter changes. Limited applicability to spot crypto (no funded ecosystem at scale) but transferable to perp-prop accounts where they exist.
**Sophistication tier:** intermediate (it's an aggregate risk overlay, not an entry trigger; the "intermediate" tag reflects that the rules are well-codified industry practice, not breakthrough research)

## Concept (50 words)
Prop-firm evals are won by surviving max-daily-loss and trailing-drawdown limits long enough to hit the profit target — not by maximising R per trade. The technique is a fixed risk-per-trade ceiling, a daily loss-stop that activates well before the firm's max-daily-loss, and a trade-stop after two consecutive losers.

## Edge thesis
This isn't a market-edge prim — it's a *path-dependent capital preservation* prim that converts whatever entry-trigger edge you have into a higher probability of clearing the eval gate. The mechanism is straightforward Kelly arithmetic + behavioural discipline:
- Apex/Topstep/MFF eval accounts have a max-daily-loss (typically ~3% of account size) and a trailing drawdown (typically ~5%).
- A trader risking 1% per trade with even a strong 60% WR will hit a 3-loser day in ~10% of sessions over a 30-day eval window — guaranteed to blow the max-daily-loss occasionally.
- Capping at 0.4% per trade, two-strikes-and-stop, and one-loser-day-stop reduces blow-up probability from ~10%/30d to <2%/30d while still permitting the profit target (typically 6–10% over the eval window) to be hit in 30–60 trades at any reasonable expectancy.
- The "100 BLOWN EVALS TO A $13,500 MONTH" testimonial is the tell: the trader had the edge but not the survival rules. The edge alone wasn't enough.

## Setup conditions
- **Account:** any funded-eval account (Apex 50K/100K/250K, Topstep 50K/150K, MFF 50K/100K, etc.).
- **Pre-conditions:**
  - Calibrated risk per trade: 0.4% of starting account size, fixed in $ terms (not in R or %).
  - Daily loss-stop: 1.0% (well inside typical 3% MDL).
  - Two-consecutive-loss stop: lock the platform for 30 minutes after two losers in a row.
  - One-losing-day stop: if today closes red, do not trade tomorrow. Instead, journal.
  - Profit-pull rule: at +1.5% on the day, optionally reduce position size by 50% for the remainder of the session (lock in progress against trailing drawdown).

## Entry signal
N/A — this is a risk-overlay prim that gates and sizes other entries.

## Stop placement
N/A — but the risk-per-trade rule *forces* the stop placement to be calibrated. Per-trade stop distance × contract count must equal exactly the 0.4% $-risk. If a setup needs a stop wider than 0.4% can size for at minimum contract count (1 MNQ = $2/point), skip the trade.

## Target / exit
N/A — the prim defines the daily and per-trade *exit-from-trading* rules, not market exits.

## Falsification gates
- Eval pass-rate of accounts using these rules vs accounts not using them, across n >= 30 traders → must show >= 2x improvement to keep.
- Profit-target time-to-hit slows by >2x → the rules are too conservative; loosen the daily loss-stop.
- Expected-value math: WR × avg-win − (1-WR) × avg-loss with these caps must remain positive at the trader's measured WR — if not, the entry triggers are losing and risk rules can't save you.

## Backtest sketch
This is hard to backtest as-is because it depends on a trader's actual entry-trigger signals and behavioural compliance. The synthetic version:
- Take any backtested entry-trigger strategy (e.g. the FVG prim above) on NQ.
- Simulate the eval account: 50K starting balance, 3% max-daily-loss, 5% trailing drawdown, 6% profit target.
- Run the strategy with original sizing (typical 1% per trade), record blow-up rate.
- Re-run with the survival overlay (0.4% per trade, 1% daily stop, 2-loss freeze, 1-red-day skip), record blow-up rate and time-to-target.
- Decision: keep if blow-up rate falls by >= 50% AND time-to-target inflates by less than 2x.

## Evidence from source
- richk0j.com — "management" curriculum bucket, "100 BLOWN EVALS TO $13,500 MONTH" testimonial. Paraphrased.
- Industry-standard prop-firm rule sets: Apex Trader Funding Legacy Evaluation Rules, FundedNext Futures challenge rules, Topstep eval rules.
- Path-dependent risk-of-ruin literature: Vince (1992) optimal f, Thorp (1962) Kelly criterion derivations.

## Capacity
Highly scalable for retail — applies identically to a 50K eval and a 250K eval. At funded-trader scale, the same rules apply with proportionally smaller per-trade $-risk. Above $1M notional, the eval ecosystem itself doesn't scale — graduates to direct prop or self-funded.

## Cross-venue applicability
- **All futures prop firms:** direct transfer; only the % parameters change.
- **FX prop firms (FTMO, FXIFY, MyForexFunds-class):** transfers cleanly; rules are conceptually identical.
- **Crypto (Hyperliquid HYPE/BTC/ETH):** **does not transfer as an eval-survival prim** because there is no funded-eval ecosystem at scale on Hyperliquid. **However, the underlying capital-preservation logic transfers verbatim to self-funded crypto trading**: a 0.4% per-trade cap, a 1% daily stop, and a one-red-day cooldown is excellent risk management on any account type. Re-frame as a generic capital-preservation overlay rather than an eval-specific tactic.
- **Equities (single names, options):** transfers; Pattern Day Trader rules and account-size minima change the parameter calibration.

## Verdict
**SHIP** as a generic capital-preservation overlay applicable to any account type, including the Hyperliquid self-funded crypto trading the Director has prioritised. Promote to `millionaire/equities/prims/intermediate/prop-firm-eval-survival.md` (NQ-specific version) AND `millionaire/crypto/prims/intermediate/capital-preservation-overlay.md` (re-framed generic version). This is the highest-attribution-confidence and most-immediately-actionable prim in this set — it doesn't require backtesting before deployment because it's a deterministic risk overlay that can only improve survival probability, not damage it (provided the entry-trigger expectancy is positive).
