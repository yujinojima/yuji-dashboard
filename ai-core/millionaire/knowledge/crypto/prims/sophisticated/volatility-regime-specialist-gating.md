---
name: volatility-regime-specialist-gating
level: sophisticated
project: freqtrade
parent_prim: rmt-complexity-gap-shock
created: 2026-04-22
last_validated: 2026-04-22
reaction_validated: assumed
---

## Situation

### Setup
Multiple volatility forecasting specialists are available (e.g., GARCH, HAR-RV, EGARCH, neural vol estimators). No single specialist dominates across all market conditions — GARCH-family models outperform in calm regimes; realized-vol-based models outperform in stressed regimes. Market is in a knowable state: either calm (low VIX-equivalent, stable realized vol) or stressed (elevated VIX-equivalent, vol-of-vol rising).

### Trigger
Online risk-sensitive evaluation detects a regime shift: the current specialist's rolling performance deteriorates beyond a threshold measured by a risk-sensitive score (e.g., Sortino contribution, loss asymmetry, or specialist error on recent bars). The gate fires and switches active specialist.

### Reaction
- **Accepted:** Specialist switch improves subsequent vol forecast accuracy; position sizing and stop placement derived from the new specialist outperform the old specialist over the next N bars.
- **Rejected:** Specialist switch triggers on noise (false regime signal); the new specialist underperforms the old one immediately after gate fires.
- **Unclear:** Both specialists perform similarly; gate signal is ambiguous — insufficient regime differentiation.

### Agent Behaviour
- **Who is acting:** Algorithmic vol traders and options market makers — they reprice vol surfaces in response to regime shifts. Their repricing creates the observable vol signal that validates the specialist switch.
- **Who is trapped:** Strategies running a single vol model in the wrong regime — they size positions incorrectly (too large in stressed markets using calm-regime vol estimates; too small in calm markets using stressed-regime overestimates).
- **Who is wrong:** Static vol model users who don't adapt to regime: they overpay for risk in calm periods and underprice it in stressed periods, creating exploitable mispricings.

### Outcome
- **If accepted:** Use active specialist's vol forecast for: (a) position sizing (Kelly fraction scaled by specialist vol), (b) stop-loss distance, (c) take-profit targets. Continue until next regime shift signal.
- **If rejected:** Revert to previous specialist. Flag gate logic for recalibration.
- **If unclear:** Use ensemble of calm + stressed specialists weighted by their recent loss scores. Do not gate — blend.

## Rule
Maintain two or more volatility specialists in parallel. Score each on a rolling risk-sensitive metric (e.g., weighted loss asymmetry over last 20 bars). When the score differential between specialists exceeds `gate_threshold`, switch active specialist. In stressed regimes (complexity gap open OR realized vol > 2× 30d mean), route to stressed specialist regardless of score differential.

## Mechanism
Volatility is non-stationary across regimes. Calm-regime vol models are calibrated to mean-reversion dynamics and underestimate tail risk in stressed regimes. Stressed-regime models overestimate vol in calm periods, inflating position costs. The regime-aware gate exploits this asymmetry: by knowing which specialist fits the current regime, position sizing is more accurate than static models. The agent-behaviour layer: options market makers who run similar specialist routing create systematic vol surface patterns at regime transitions — these patterns are the observable trigger for the gate.

## Conditions
- **Works when:** At least 2 distinct regimes are present in the data; specialists are genuinely different (not just parameter variants of the same model); online evaluation window ≥ 20 bars
- **Fails when:** Regime shifts are too rapid for online evaluation to detect (< 5-bar regimes); specialists are too similar to differentiate; gate fires too frequently and transaction costs erode gains
- **Best pairs:** BTC/USDT, ETH/USDT (sufficient vol dynamics); all-weather on liquid pairs
- **Best timeframe:** 1h (regime classification) + 15m (position management)
- **Best regime:** Works across trending and volatile; least useful in pure low-vol grinding regime where all specialists converge

## Evidence

### Source Quality
- **Source:** paper
- **Certainty:** evidence
- **Scope:** 6 ETFs (equity/bond/commodity), rolling walk-forward, daily data
- **Falsifiable:** tested-pass (walk-forward design; specialist routing outperforms single-model across ETF panel)
- **Reaction observed:** no — crypto adaptation untested

### Data
- Period: Multi-year walk-forward (exact dates not in abstract)
- Trades: Daily panel, 6 ETFs
- Win rate: Not applicable (vol forecasting, not directional trading)
- Profit: Not applicable
- Max drawdown: Not applicable
- Sharpe: Routing outperforms best single specialist (magnitude not specified in abstract)
- Acceptance rate: Not measured for crypto
- Rejection rate: Not measured for crypto
- Unclear rate: Not measured for crypto

## Limitations
- ETF daily data → crypto hourly: regime durations may differ significantly
- Risk-sensitive gating requires calibration of `gate_threshold`; wrong threshold causes thrashing
- Specialists must be pre-trained or have sufficient warm-up period; cold-start in new regime degrades quality
- Does not address directional alpha — only improves vol estimation for sizing/stops

## Implementation
- **File:** TBD — vol regime module in freqtrade strategy layer
- **Parameter:** `gate_threshold` = 0.3 (Sortino differential); `calm_specialist` = GARCH(1,1); `stressed_specialist` = HAR-RV; `eval_window` = 20 bars; `forced_stressed_trigger` = complexity_gap > 2σ OR realized_vol > 2× 30d_mean
- **Code:** Run specialists in parallel. Compute rolling Sortino score per specialist. If score_diff > gate_threshold, switch. If forced_stressed_trigger active, override gate and use stressed specialist.
- **Reaction detection:** Post-switch vol forecast error < pre-switch error over next 10 bars = accepted; post-switch error > pre-switch error = rejected; error equivalent = unclear

## Situation Log
| Date | Pair | TF | Setup | Trigger | Reaction | Outcome | Notes |
|------|------|----|-------|---------|----------|---------|-------|
| — | — | — | — | — | — | — | Not yet observed in crypto |

## Refinement History
- 2026-04-22: Created as sophisticated prim from Zhong (2026-04-12, arXiv 2604.10402v3)
- 2026-04-22: Linked to parent prim rmt-complexity-gap-shock (shared stress-regime trigger)
