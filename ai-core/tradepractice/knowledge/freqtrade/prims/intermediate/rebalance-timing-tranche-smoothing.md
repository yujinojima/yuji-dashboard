---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:27:43+10:00
cycle: 1
superseded_by: sophisticated/rebalance-timing-tranche-smoothing (RESEARCH cycle 3, 2026-04-24)
status: SUPERSEDED
---

---

## Prim: rebalance-timing-tranche-smoothing
**Level:** intermediate
**Project:** freqtrade
**Parent:** naive/rebalance-timing-tranche-smoothing
**Axis:** null (execution layer — not routed by composite)

### Rule
Split entries across T ∈ {1, 2, 3} tranches over T×interval bars, where T is selected by the **signal decay class** of the firing prim, and interval width is conditioned on ADX regime. Re-evaluate composite direction at each tranche bar; abort-and-restart if direction flips or confidence < 0.4.

### Mechanism
Rebalance Timing Luck (RTL) — Zarattini & Pagani 2026: identical signal logic entered at different bars diverges by ~350 bps annual (monthly scale, equity momentum). Tranching across T bars reduces entry variance by √T at no cost to directional expectation. The naive prim applied T=3 universally; the intermediate tier adds the key insight that **signal decay rate determines correct T**, and that breakout signals die before tranche 3 fills.

### 6 Advances Over Naive

**A1 — Signal decay taxonomy (core advance):**

| Decay class | Horizon | T | Prim examples |
|---|---|---|---|
| DECAY_FAST | < 5 bars | 1 (excluded from tranching) | bollinger-squeeze-breakout, liquidity-sweep-reversal, fair-value-gap, hidden-bullish-rsi-div |
| DECAY_MED | 5–30 bars | 2 | ema-pullback, cvd-flow-imbalance, oi-price-divergence |
| DECAY_SLOW | > 30 bars | 3 | rsi-oversold, vwap-deviation, funding-rate-reversal, all regime-gate axes |

DECAY_FAST prims tagged `tranche_compatible: false` in registry — executor skips them.

**A2 — ADX regime-conditional interval width:**

| ADX | Regime | Interval multiplier |
|---|---|---|
| > 30 | Trending | 2× (wider → trending markets move toward you) |
| 20–30 | Transition | 1× (standard) |
| < 20 | Ranging | 1× + activate composite recheck at every bar |

**A3 — Fee-drag break-even gate (dynamic, per-entry):**
`tranch_fee_gate = (σ_slip_1h_ema × (√T − 1)) > (fee_per_fill × (T − 1))`

Maker-fill recommendation: halves fee drag. BTC/ETH/SOL qualify for T=3 at mid-high vol; altcoins capped at T=2.

**A4 — Abort + reset protocol:**
1.5×ATR adverse move → abort remaining tranches → WAITING → re-read composite at next bar → if direction confirmed: RESTART from tranche 1 (never continue from tranche N) → else: ABANDON. Limit-only fills; no chasing.

**A5 — Composite reassessment gate:**
At each tranche interval: direction flip → abort; confidence < 0.4 → pause and recheck next bar; unchanged → proceed.

**A6 — Kelly-consistent per-tranche sizing:**
`tranche_size = f_kelly × bankroll × confidence / T`
where `f_kelly = (W×R − L)/R`. Default `f=0.25` when Kelly unknown (new prim).

### Evidence
- Source: peer-reviewed-adjacent + academic + statistical
- Certainty: hypothesis at intraday scale; evidence at monthly scale
- Zarattini & Pagani (2026) "The Tranching Dilemma" — QuantPedia 2026-04-20 — ~350 bps annual RTL divergence (equity momentum)
- Bocconi BSIC (2026) "Lucky Numbers" — 20% threshold rule → ~70% dispersion reduction
- Newfound Research (Corey Hoffstein) — multi-year RTL corpus; √T variance reduction: standard statistical law

### Limitations (FM1–FM6)
- **FM1:** DECAY_FAST mis-tagged as SLOW → alpha destroyed (mitigation: registry `decay_class` tag mandatory; signal autocorrelation at lag 1/5/10 bars validates class)
- **FM2:** All tranches fill at worsening prices before abort triggers → limit-only fills required; never market-order tranches 2/3
- **FM3:** σ_slip drops below fee threshold in low-vol window → gate must be evaluated per-entry dynamically, not at load time
- **FM4:** Composite computed on longer timeframe than tranche interval → composite timeframe must be ≤ tranche interval; otherwise use fast-proxy (15m CVD)
- **FM5:** Partial fill (1 of 3 tranches) → stop set from weighted avg fill (not tranche 1 price); position sized as if full 3-tranche completed
- **FM6:** Incorrect Kelly belief (3 correlated tranches ≠ 3 independent trades, ρ≈1.0) → A6 already accounts for T; do NOT increase total size when tranching

### WR Ladder (Sharpe delta vs no-tranche baseline)

| Hypothesis | IS target | OOS floor | Retirement |
|---|---|---|---|
| H1: DECAY_SLOW Sharpe delta | ≥ +0.15 | ≥ 0.00 | < −0.10 on 3 consecutive monthly windows |
| H2: Fee gate A3 identifies value-destructive cases | gate=True → Sharpe delta > 0 in ≥ 75% windows | ≥ 50% | < 50% (gate is noise) |
| H3: Abort A5 reduces max drawdown | ≥ 20% reduction on aborted entries | ≥ 10% | 0% (no effect) |

### Implementation
- `prim_registry` schema: add `decay_class: FAST|MED|SLOW|UNKNOWN` + `tranche_compatible: bool` fields
- `swarm/tranche_executor.py`: new module consuming registry entry, composite_score, ADX, rolling σ_slip; emits tranche schedule
- `custom_stake_amount` hook: returns tranche 1 size; subsequent tranches via limit orders at bar_offset
- Validation: backtest 3 DECAY_SLOW prims with/without executor; H1 IS gate must pass before live deployment

### Conditions Log Entry
- Works when: DECAY_SLOW or DECAY_MED signal; maker fills; σ_slip ≥ fee break-even (A3); composite stable at reassessment (A5)
- Fails when: DECAY_FAST (excluded); low-vol fee drag (FM3); adverse fill before abort (FM2); composite staleness mismatch (FM4)
- Last validated: never (intermediate elevation — RESEARCH cycle 1, 2026-04-24; all gates PENDING; `tranche_executor.py` not yet implemented)

---

**Files written:** `knowledge/freqtrade/prims/intermediate/rebalance-timing-tranche-smoothing.md` | `knowledge/freqtrade/prims/naive/rebalance-timing-tranche-smoothing.md` (SUPERSEDED) | `conditions-log.md` | `epistemic-index.md`

**Bank state after RESEARCH cycle 1 (rebalance-timing-tranche-smoothing intermediate elevation):** freqtrade **42 naive** (−1 SUPERSEDED) / **45 intermediate** (+1: null-axis meta-prim) / **50 sophisticated** (unchanged). **40 regime axes** (unchanged). Polymarket unchanged (29 sophisticated).
