---
name: specialist-routing-synthesis
level: intermediate
project: polymarket
parent_prim: none
created: 2026-04-22
last_validated: 2026-04-22
reaction_validated: assumed
---

## Situation

### Setup
A prediction market question resolves based on information that clusters into distinct domains: news/events, fundamental data, momentum/dynamics, and macro context. Single-model or uniform-weight approaches blend these domains, diluting each signal's strength. Agents in the market are informationally segmented — news traders, fundamental analysts, and momentum chasers each hold partial edges that don't fully cancel out.

### Trigger
New actionable information arrives in ≥ 1 domain simultaneously (e.g., breaking news + macro data release). The synthesis agent's domain-specialist scores diverge — at least one specialist issues a strong directional signal while others are neutral.

### Reaction
- **Accepted:** Synthesis signal aligns with the strongest specialist's direction; market price moves to confirm within 2–6 hours of signal generation. Long-short alpha accrues.
- **Rejected:** Synthesis signal conflicts with market price movement; specialists disagree across domains — no clear edge.
- **Unclear:** All specialists neutral; synthesis defers. No action.

### Agent Behaviour
- **Who is acting:** News-driven traders react first (fastest, lowest certainty); fundamental analysts act slower but with higher certainty; momentum followers reinforce direction after price moves.
- **Who is trapped:** Traders who positioned on incomplete information (news-only, ignoring fundamentals) get squeezed when full synthesis signal arrives.
- **Who is wrong:** Uniform-weight market participants who treat all information types equally — they underweight the highest-signal domain at any given moment.

### Outcome
- **If accepted:** Take position aligned with synthesis signal; size proportional to specialist divergence magnitude (higher divergence = stronger edge).
- **If rejected:** Stay flat. Synthesis noise exceeds signal threshold.
- **If unclear:** Stay flat. Wait for specialist disagreement to resolve.

## Rule
When ≥ 1 specialist issues signal above threshold AND synthesis agent confirms direction, enter position. Weight position size by the magnitude of specialist score divergence from baseline. Use empirically derived specialist weights (News: 49%, Fundamentals: 30%, Dynamics: 16%, Macro: 5%) unless domain-specific recalibration justified.

## Mechanism
Markets price information efficiently only when all information types are simultaneously available and correctly weighted. Specialist routing exploits the lag between domain-specific information arriving and its full incorporation into market prices. News agents see it first; fundamental agents confirm it; synthesis agents integrate the full picture before the market does. The 49% News weight reflects that news creates the fastest price moves — positioning on news + fundamental confirmation captures the gap between news reaction and fundamental validation.

## Conditions
- **Works when:** Question resolves on verifiable public events; multiple distinct information domains are relevant; market has sufficient liquidity for position entry/exit
- **Fails when:** Question resolves on private information or randomness; single information domain dominates (99%+ of signal from one specialist); very illiquid markets
- **Best pairs:** Political/economic outcome markets (multiple information domains naturally relevant); NOT sports markets (fundamentals/macro irrelevant)
- **Best timeframe:** Hours to days per question (monthly thesis generation is too slow for rapidly evolving questions)
- **Best regime:** High information flow; NOT stale/dormant questions

## Evidence

### Source Quality
- **Source:** paper
- **Certainty:** evidence
- **Scope:** S&P 500 equity universe — transferred concept to polymarket
- **Falsifiable:** tested-pass (live portfolio-level validation with no look-ahead bias; out-of-sample IC 0.142 vs 0.115 in-sample; monthly long-short alpha of 2%)
- **Reaction observed:** no — polymarket adaptation untested

### Data
- Period: Live deployment (date range not specified in abstract)
- Trades: Portfolio-level monthly rebalancing
- Win rate: Not provided (IC-based evaluation)
- Profit: ~2% monthly alpha (long-short, equities)
- Max drawdown: Not provided
- Sharpe: Not provided
- Acceptance rate: Not measured for polymarket
- Rejection rate: Not measured for polymarket
- Unclear rate: Not measured for polymarket

## Limitations
- Equities study — polymarket question types vary widely; specialist weight calibration (49/30/16/5) may not transfer directly
- Monthly frequency in paper; polymarket questions may require hourly or daily routing
- "Dynamics" specialist maps poorly to polymarket (no price momentum in the same sense)
- Synthesis agent requires domain-specific data pipelines for each specialist

## Implementation
- **File:** TBD — polymarket agent routing layer
- **Parameter:** `specialist_weights` = {news: 0.49, fundamentals: 0.30, dynamics: 0.16, macro: 0.05}; `signal_threshold` = 0.5 (z-score above mean)
- **Code:** Route question metadata to specialist agents; aggregate weighted scores; synthesis agent takes final position decision
- **Reaction detection:** Synthesis score > threshold AND market price moves in predicted direction within window = accepted; score > threshold but price diverges = rejected

## Situation Log
| Date | Pair | TF | Setup | Trigger | Reaction | Outcome | Notes |
|------|------|----|-------|---------|----------|---------|-------|
| — | — | — | — | — | — | — | Not yet observed on polymarket |

## Refinement History
- 2026-04-22: Created as intermediate prim from Fatouros, Metaxas (2026-04-19, arXiv 2604.17327)
