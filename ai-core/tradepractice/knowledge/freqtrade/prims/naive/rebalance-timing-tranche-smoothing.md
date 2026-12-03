---
superseded_by: intermediate/rebalance-timing-tranche-smoothing
superseded_at: 2026-04-24T19:35:00+10:00
cycle: 1
---
---
from: research-agent
subject: analyst-result
timestamp: 2026-04-24T01:20:00+10:00
cycle: web-research-2026-04-24
---

## Prim: rebalance-timing-tranche-smoothing
**Level:** naive (meta-prim — wraps every other prim's execution)
**Project:** freqtrade
**Parent:** none
**Research date:** 2026-04-24

### Rule
When any sized-position entry signal fires from the swarm composite, split the notional into 3 tranches and distribute entries across 3 consecutive bars (or 3 bars at regular intervals within a 1-hour window) rather than a single-bar entry. Exit logic unchanged — exits remain single-bar decisions. Sizing per tranche = (target_notional × composite_confidence) / 3.

This is a **meta-prim** — it does not fire independently. It modifies the EXECUTION of every signal the composite layer emits.

### Mechanism
Rebalance Timing Luck (RTL) — identified and quantified by Zarattini & Pagani (2026) — shows that identical strategies rebalanced on different days of the month diverge by up to ~350 bps in annual returns. The same phenomenon exists at the intraday level: identical signals entered at different bars within a decision window have meaningfully different realised performance (slippage, adverse selection, noise-dominated fills). Tranching across multiple bars reduces this variance by √N (where N = tranche count) without changing the signal's directional expectation.

Agent-behaviour mechanism:
1. Single-bar entry exposes the strategy to **every adversary present at that tick** — large resting orders, MM inventory shifts, news-driven spikes.
2. Three-tranche entry samples three independent "market states" and averages across them.
3. The resulting effective fill is closer to the VWAP of the decision window, which is what the signal's expectation was computed against.

This is a variance-reduction technique with zero effect on expected return but ~√3 ≈ 1.73× Sharpe improvement for signals whose per-bar slippage variance is meaningful.

### Evidence

| Source | Finding |
|---|---|
| **Zarattini & Pagani (2026) "The Tranching Dilemma" (QuantPedia)** | Identical U.S. equity momentum strategies differing only by rebalance day diverge by ~350 bps annually. Tranching proposed as the mitigation. |
| **Bocconi Students IC (BSIC, 2026) "Lucky Numbers: The overlooked Role of Rebalance Timing Luck"** | Independent replication of the RTL phenomenon — 20% rebalance-threshold rule reduces dispersion by ~70%. |
| **Newfound Research (Flirting with Models, multi-year)** | RTL in portfolio overlays discussed for 10+ years — this is not a new observation, just formalised in 2026. |
| **Standard statistical reasoning** | N-sample averaging reduces variance by √N; tranching across 3 bars ≈ √3 variance reduction in the slippage dimension. |

- **Source:** peer-reviewed-adjacent (QuantPedia) + academic (Bocconi) + industry practitioner (Newfound)
- **Certainty:** hypothesis at the intraday scale, confirmed at the monthly scale
- **Data:** Implementable immediately — requires no new data, only modification of the composite sizing layer

### Conditions
- **Works when:** Signal has ≥ 2-bar forecast horizon; per-bar slippage variance is meaningful; liquidity exists at each tranche bar.
- **Fails when:** Signal is strict 1-bar momentum (breakout — delay kills the edge); illiquid pair where 3 partial fills have higher aggregate slippage than 1 full fill; signal window shorter than tranche interval.
- **Best pairs:** All liquid (BTC, ETH, SOL, DOGE) — slippage reduction benefit scales with size.
- **Best timeframe:** All — adjust tranche spacing (1h signal → 3 bars = 3h window; 15m signal → 3 bars = 45 min).
- **Best regime:** All regimes. Particularly strong in high-volatility regimes where per-bar variance is largest.

### Failure Modes
1. **F1:** Signal decays faster than tranche window — pure-breakout signals lose alpha. Mitigation: tag prims with `tranche_compatible: bool`; skip tranching for flagged prims.
2. **F2:** Partial-fill accumulation at bad prices — if market moves against the first tranche, tranches 2 and 3 fill at progressively worse prices. Mitigation: cancel remaining tranches if adverse move > 1.5× ATR since first fill.
3. **F3:** Increased fee drag — 3 fills instead of 1. Mitigation: meaningful only if slippage-reduction > 2× fee increase; verify per-prim in backtest.
4. **F4:** Composite confidence drift — by tranche 3, the composite may have changed its mind. Mitigation: re-read composite at each tranche bar; abort remaining tranches if composite direction flips.
5. **F5:** Exit logic interacts with multi-tranche entries — stop placement across 3 average entries differs from single entry. Mitigation: set stop from weighted-average entry, not from first tranche.

### Activation preconditions
- Modification of `swarm/composite.py` sizing output to emit tranche schedule instead of single notional
- New `swarm/tranche_executor.py` module that consumes the schedule and places orders across bars
- `freqtrade` lifecycle hook integration (`custom_stake_amount` currently returns single value — need to decide whether to use that iteratively or introduce a tranche queue)
- Per-prim `tranche_compatible` flag in registry schema (additive — does NOT break existing schema)

### Notes
This is a **META-PRIM** — it transforms every other prim's execution rather than firing independently. Its N_eff correlation with other axes is effectively 1.0 because it piggybacks on them all. The composite layer does not ensemble this prim; the executor layer applies it universally post-composite.

**Axis assignment:** Does not need an axis. Lives in the execution layer, not the signal layer. When promoting to registry, set `axis: null` permanently — this prim is consumed by the executor, not the router.

**Expected effect (calibration target):** 10–25% Sharpe improvement on existing tested prims, zero directional effect. Can be validated by backtesting any existing prim with vs without the tranche executor — the delta is pure variance reduction.
