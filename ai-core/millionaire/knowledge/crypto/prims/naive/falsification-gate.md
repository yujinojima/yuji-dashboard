---
name: falsification-gate
level: naive
project: freqtrade
parent_prim: none
created: 2026-04-22
last_validated: 2026-04-22
reaction_validated: assumed
---

## Situation

### Setup
A strategy produces statistically significant walk-forward backtest results (positive Sharpe, win rate, profit factor). Standard backtest passes. The strategy is ready for forward-test or live deployment.

### Trigger
Pre-deployment validation step: the strategy is run against two synthetic reference classes:
1. **Zero-predictability environment** — price series with all autocorrelation destroyed (random shuffled returns)
2. **Microstructure placebo** — real prices but signals shifted by random offsets that break any genuine predictive relationship

### Reaction
- **Accepted (edge is real):** Strategy produces negative or flat performance on both placebos. Walk-forward evidence does NOT hold under synthetic randomness. Strategy survives falsification.
- **Rejected (edge is spurious):** Strategy produces significant positive results on ≥ 1 placebo. The "edge" is an artefact of adaptive specification search (overfitting). Strategy is falsified — do not deploy.
- **Unclear:** Strategy performs positively on one placebo but negatively on the other. Edge is partially real; requires deeper analysis of which signal components survive.

### Agent Behaviour
- **Who is acting:** The backtesting researcher (or pipeline) — selecting specifications based on past results introduces systematic upward bias into apparent edge.
- **Who is trapped:** The researcher who reads significant backtest Sharpe as a genuine signal — trapped by selection bias.
- **Who is wrong:** Any strategy that "works" only because of data mining, not because of a genuine agent-behaviour mechanism.

### Outcome
- **If accepted:** Promote strategy to forward-test. Record the magnitude gap (real backtest performance minus placebo performance) as the true edge estimate.
- **If rejected:** Log to `conductor/rejected/`. Do not forward-test. Diagnose which parameter was data-mined.
- **If unclear:** Strip strategy to its core signal; re-run falsification on each component individually.

## Rule
Before promoting any strategy from backtest to forward-test: run against zero-predictability and microstructure placebo reference classes. If strategy shows significant performance on either placebo, reject. Only strategies that are falsified in placebos carry real edge.

## Mechanism
Adaptive specification search — iterating over parameter choices until a backtest passes — inflates apparent predictability even under martingale-difference (truly random) price series. The magnitude gap between real backtest and placebo performance corrects for this selection inflation. Strategies that survive placebo falsification have edges that are not attributable to lucky parameter fitting.

## Conditions
- **Works when:** Applied before any live deployment; applied to all parameter-selected strategies regardless of apparent backtest quality
- **Fails when:** Placebo construction is incorrect (e.g., shuffling preserves autocorrelation); strategy has so few trades that placebo distribution has wide confidence intervals
- **Best pairs:** Universal — apply to all strategies
- **Best timeframe:** Applied at strategy selection stage, not runtime
- **Best regime:** Universal

## Evidence

### Source Quality
- **Source:** paper
- **Certainty:** evidence
- **Scope:** general financial ML workflows
- **Falsifiable:** tested-pass (paper demonstrates false discoveries in workflows that pass standard walk-forward tests)
- **Reaction observed:** yes — the paper shows specific workflows that fail placebo tests

### Data
- Period: Not specified (simulation study)
- Trades: Not applicable (methodology paper)
- Win rate: Not applicable
- Profit: Not applicable
- Max drawdown: Not applicable
- Sharpe: Not applicable
- Acceptance rate: Not measured
- Rejection rate: Not measured
- Unclear rate: Not measured

## Limitations
- Placebo construction requires custom tooling — not built into standard freqtrade backtesting
- Does not protect against non-stationarity if the strategy was fit on a regime that no longer exists
- Magnitude gap estimate is only as valid as the quality of the placebo reference class

## Implementation
- **File:** TBD — pre-promotion validation script
- **Parameter:** `n_placebo_runs` ≥ 100; `significance_threshold` = 0.05; placebo types: [shuffle_returns, random_signal_offset]
- **Code:** Run strategy on M shuffled versions of price series; if mean placebo Sharpe > 0.5 × real Sharpe, reject
- **Reaction detection:** placebo_sharpe < 0 = accepted; placebo_sharpe > 0.5 × real_sharpe = rejected; intermediate = unclear

## Situation Log
| Date | Pair | TF | Setup | Trigger | Reaction | Outcome | Notes |
|------|------|----|-------|---------|----------|---------|-------|
| — | — | — | — | — | — | — | Pipeline not yet implemented |

## Refinement History
- 2026-04-22: Created as naive prim from Nikolopoulos (2026-04-16, arXiv 2604.15531)
