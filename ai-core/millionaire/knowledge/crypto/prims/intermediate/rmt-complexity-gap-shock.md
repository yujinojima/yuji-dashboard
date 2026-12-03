---
name: rmt-complexity-gap-shock
level: intermediate
project: freqtrade
parent_prim: none
created: 2026-04-22
last_validated: 2026-04-22
reaction_validated: assumed
---

## Situation

### Setup
Market operates in normal correlation regime: the normalized largest eigenvalue of the cross-asset return correlation matrix is close to the average pairwise correlation. Complexity gap (λ_max_norm − mean_corr) is small and stable. This indicates idiosyncratic risk dominates; agents are diversified across uncorrelated bets.

### Trigger
An exogenous shock event arrives (macro announcement, geopolitical escalation, regulatory action, liquidity freeze). The largest eigenvalue spikes sharply — a single dominant market factor emerges. The complexity gap opens beyond 2σ of its rolling baseline.

### Reaction
Three-phase structural response observed across G5 equities and extendable to crypto:
- **Phase 1 (0–24h post-shock):** Correlations compress toward 1. All pairs move together. Complexity gap widens rapidly. Diversification disappears.
- **Phase 2 (1–5d):** Complexity gap stabilises at elevated level. Market structure is simplified — systemic selling pressure from risk managers dominates.
- **Phase 3 (normalization):** Gap closes as idiosyncratic factors reassert. Complexity returns to baseline.

- **Accepted:** Gap opens and holds above 2σ for ≥ 2 bars. Correlated sell-off continues — short bias confirmed.
- **Rejected:** Gap spikes then immediately collapses within 1 bar. Shock absorbed; bounce likely.
- **Unclear:** Gap hovers at 1–2σ — mixed institutional response, no clear directional bet.

### Agent Behaviour
- **Who is acting:** Institutional risk managers executing forced de-risking (VaR breach triggers); algorithmic momentum followers joining the correlated move.
- **Who is trapped:** Late-long retail buyers; carry-trade holders who didn't reduce exposure before the shock.
- **Who is wrong:** Diversified-portfolio holders who expected correlation protection — they must sell to meet redemptions, adding fuel.

### Outcome
- **If accepted:** Correlated drawdown continues. Bias: reduce all longs, hedge or short dominant factor (BTC as crypto's systemic factor).
- **If rejected:** Mean-reversion opportunity. Complexity gap snap-back = cross-pair divergence re-emerges; idiosyncratic longs viable again.
- **If unclear:** Hold cash. Wait for Phase 2 stabilisation signal.

## Rule
If complexity gap opens beyond 2σ of 30-day rolling baseline AND holds for ≥ 2 hourly bars post-shock, apply correlation-compression filter: exit diversified multi-coin long positions, bias toward BTC or stablecoin. If gap spikes then closes within 1 bar, fade the shock with mean-reversion long on strongest relative-strength coins.

## Mechanism
During exogenous shocks, institutional risk managers simultaneously breach VaR limits and execute correlated liquidation. This creates a single dominant eigenvalue in the return covariance matrix — the "market shock factor." Complexity gap quantifies exactly how much systemic correlation has overridden idiosyncratic signals. Agents who hold diversified longs are all wrong simultaneously and must exit, providing directional fuel.

## Conditions
- **Works when:** Genuine exogenous shock (not endogenous trend); liquid market hours; complexity gap computed on ≥ 10 assets
- **Fails when:** Shock is idiosyncratic to one coin; low-liquidity hours where correlation is spuriously high; complexity gap computed on < 5 assets
- **Best pairs:** BTC/USDT as systemic proxy; ETHBTC as relative-strength divergence pair
- **Best timeframe:** 1h (gap detection); 15m (entry/exit timing)
- **Best regime:** Shock-onset volatile; NOT applicable in low-vol drifting regime

## Evidence

### Source Quality
- **Source:** paper
- **Certainty:** evidence
- **Scope:** G5 stock markets (COVID-19, 2025 US tariff event, historical crises) — cross-market signature consistent
- **Falsifiable:** tested-pass (paper validates across multiple shock events)
- **Reaction observed:** no — crypto adaptation untested

### Data
- Period: Multiple crises (COVID Mar 2020, 2025 tariff shock, prior G5 events)
- Trades: N/A — academic simulation
- Win rate: Not provided
- Profit: Not provided
- Max drawdown: Not provided
- Sharpe: Not provided
- Acceptance rate: Not measured for crypto
- Rejection rate: Not measured for crypto
- Unclear rate: Not measured for crypto

## Limitations
- G5 equities study — crypto correlation structure may differ (smaller universe, 24/7 trading, thinner institutional participation)
- Complexity gap requires ≥ 10 liquid pairs; crypto universe may fragment differently
- Phase boundaries (1h, 1–5d) are calibrated for equity markets; crypto moves faster
- Requires real-time covariance matrix computation — latency-sensitive

## Implementation
- **File:** TBD — regime-detector module
- **Parameter:** `complexity_gap_threshold` = 2.0σ; `window` = 30d rolling; `n_assets` ≥ 10
- **Code:** Compute λ_max of Pearson correlation matrix → normalize by N → subtract mean off-diagonal correlation → compare to rolling σ
- **Reaction detection:** Gap > 2σ for ≥ 2 bars = accepted; gap > 2σ then < 1σ within 1 bar = rejected; 1σ < gap < 2σ = unclear

## Situation Log
| Date | Pair | TF | Setup | Trigger | Reaction | Outcome | Notes |
|------|------|----|-------|---------|----------|---------|-------|
| — | — | — | — | — | — | — | Not yet observed in crypto |

## Refinement History
- 2026-04-22: Created as intermediate prim from Mukhia, Ansari, Nurujjaman (2026-04-21, arXiv 2604.19107)
