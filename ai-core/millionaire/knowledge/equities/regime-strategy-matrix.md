# Regime → Strategy Routing Matrix

**Status:** v0.1 — DRAFT (awaiting Director sign-off before live capital gating)
**Owner:** Director (policy) · Money Maker (review) · Regime Detector (consumer)
**Updated:** 2026-04-28

This file is the single source of truth for which prims are allowed to deploy capital in which market state. The `regime-detector` agent reads this file every tick and joins the current state label against the matrix to produce `active_prims` and `deactivated_prims` lists.

**This file is policy.** Changes require a diff signed by Director. The detector never modifies it.

---

## How to read the matrix

- ✅ **Full** — strategy runs at full configured size
- ⚠ **Half** — strategy runs at 50% size (degraded confidence in this state)
- 🚫 **Stand down** — strategy must not deploy new capital; existing positions exit per their own rules
- — **N/A** — strategy is structurally inapplicable to this state (e.g. event prim during quiet tape)

If a prim has no ✅ entry across the row, it is dormant until the regime changes.

---

## State labels (mirror of `regime-detector.md`)

| Label | Tuple | Plain name |
|-------|-------|------------|
| S1 | `RANGE / VOL_LOW / QUIET` | Calm balance |
| S2 | `RANGE / VOL_NORMAL / QUIET` | Active rotation |
| S3 | `TREND_UP / VOL_NORMAL / QUIET` | Healthy uptrend |
| S4 | `TREND_DOWN / VOL_HIGH / SHOCK` | Risk-off / liquidation |
| S5 | `RANGE / VOL_HIGH / SCHEDULED` | Pre-event coil |
| S6 | `TREND_UP / VOL_HIGH / SHOCK` | Squeeze / chase |
| S?_TRANSITION | between states, gates not yet met | Transition (stand down all) |

Symmetric `TREND_DOWN` variants of S3/S6 (orderly downtrend, capitulation chase) inherit the same routing as their up-trend counterparts with sign-flipped exposure where applicable.

---

## Equities prims

| Prim | S1 Calm | S2 Rotation | S3 Uptrend | S4 Liquidation | S5 Pre-event | S6 Squeeze |
|------|:-------:|:-----------:|:----------:|:--------------:|:------------:|:----------:|
| `hvn-mean-reversion` *(new — pending)* | ✅ | ✅ | ⚠ | 🚫 | 🚫 | 🚫 |
| `lvn-acceleration-breakout` *(new — pending)* | 🚫 | ⚠ | ✅ | ⚠ | 🚫 | ✅ |
| `earnings-anchored-stock-momentum` | — | ✅ | ✅ | — | ✅ | ⚠ |
| `earnings-date-stock-specific-momentum` | — | ✅ | ✅ | — | ✅ | — |
| `earnings-call-speaker-weighted-sentiment` | — | ✅ | ✅ | — | ✅ | ⚠ |
| `factor-max-timing` | ✅ | ✅ | ✅ | 🚫 | — | — |
| `factor-max-rotation-signal` | ✅ | ✅ | ✅ | 🚫 | — | — |
| `momentum-rebalance-tranche-timing` | ✅ | ✅ | ✅ | ⚠ | — | — |
| `staggered-rebalance-timing-diversification` | ✅ | ✅ | ⚠ | 🚫 | ⚠ | 🚫 |
| `conditional-skip-month-momentum` | ⚠ | ✅ | ✅ | 🚫 | — | — |
| `skip-month-momentum-conditioning` | ⚠ | ✅ | ✅ | 🚫 | — | — |
| `llm-filtered-semantic-cross-stock-momentum` | — | ✅ | ✅ | 🚫 | ⚠ | ⚠ |
| `llm-semantic-cross-stock-lead-lag` | — | ✅ | ✅ | 🚫 | ⚠ | ⚠ |
| `llm-semantic-network-cross-stock` | — | ⚠ | ✅ | 🚫 | — | — |
| `rebalance-tranching-rtl-mitigation` | ✅ | ✅ | ✅ | ⚠ | ⚠ | — |
| `rmt-complexity-gap-shock-regime` | — | — | — | ✅ | ⚠ | ✅ |
| `rmt-complexity-gap-shock-phase` | — | — | — | ✅ | ⚠ | ✅ |
| `risk-sensitive-volatility-specialist-routing` | ⚠ | ✅ | ✅ | ⚠ | ✅ | ⚠ |
| `multi-agent-llm-equity-monthly` | ✅ | ✅ | ✅ | ⚠ | ⚠ | — |
| `multi-agent-llm-equity-synthesis` | ✅ | ✅ | ✅ | ⚠ | ⚠ | — |
| `factor-max-predictable-factor-returns` | ✅ | ✅ | ✅ | 🚫 | — | — |
| `speaker-weighted-earnings-sentiment` | — | ✅ | ✅ | — | ✅ | ⚠ |

## Crypto / cross-asset prims

| Prim | S1 | S2 | S3 | S4 | S5 | S6 |
|------|:--:|:--:|:--:|:--:|:--:|:--:|
| `kyle-lambda-impact-regime` *(gate, not strategy — sets impact tier)* | low | low | mid | high | high | high |
| `liquidation-heatmap-cluster-signal` | 🚫 | ⚠ | ⚠ | ✅ | 🚫 | ✅ |
| `liquidity-sweep-reversal-ote` | — | ⚠ | — | ✅ | — | ✅ |
| `ema_crossover_momentum_1h` *(crypto-native, prim_lib)* | — | ✅ | ✅ | 🚫 | — | ⚠ |
| `extinction_burst_1h` *(crypto-native, prim_lib)* | 🚫 | — | — | ✅ | — | ⚠ |
| `hvn_mean_reversion_1h` *(crypto-native, prim_lib)* | ✅ | ✅ | ⚠ | 🚫 | 🚫 | 🚫 |

## Polymarket prims

| Prim | S1 | S2 | S3 | S4 | S5 | S6 |
|------|:--:|:--:|:--:|:--:|:--:|:--:|
| `gamma-defined-resolution-date-basket` | ✅ | ✅ | ⚠ | 🚫 | ✅ | 🚫 |
| `pre-resolution-spread-compression-signal` | ✅ | ✅ | — | 🚫 | ✅ | — |
| `polymarket-binary-mean-reversion` | ✅ | ✅ | ⚠ | 🚫 | ⚠ | 🚫 |

---

## Freqtrade book bias (capital allocation gate)

The detector also routes capital weight to the three freqtrade books based on which states are active. A book whose bias does not match the current state goes to cash.

| Book | Bias | Active in states | Idle in states |
|------|------|------------------|----------------|
| `champion` | Steady-state extractor | S1, S2, S3 | S4, S6 |
| `challenger-a` | Event / acceleration | S3, S5, S6 | S1, S4 |
| `challenger-b` | Stress / dislocation | S4, S6 | S1, S2, S3 |

In `S?_TRANSITION`, all three books hold (no new entries; existing positions exit per strategy rules). The 5–6% of tape spent in transitions is the price of avoiding the worst flip-flop drawdowns.

---

## Sizing rules

- ✅ Full = strategy's own configured size (book-level risk budget unchanged)
- ⚠ Half = configured size × 0.5
- Multiple ✅ prims active in the same state share their book's risk budget proportionally to their declared weight, not equally
- A prim with ⚠ in the current state cannot be the *only* active prim in its book — if it would be, the book goes to cash for that tick

---

## Update protocol

The matrix is reviewed weekly. Inputs to the review:

1. `state/regime-log.jsonl` for the prior 7 days
2. `freqtrade/user_data/prim_attribution.jsonl` joined to the regime log
3. Per `(state, prim)` cell: trades, win rate, expectancy in R, drawdown contribution

Promotion / demotion thresholds (after minimum 30 trades in a cell):

| Action | Trigger |
|--------|---------|
| ⚠ → ✅ | Expectancy > +0.30R, win rate stable, drawdown contribution within budget |
| ✅ → ⚠ | Expectancy < +0.10R **or** drawdown contribution exceeds 1.5× budget |
| ✅ → 🚫 | Expectancy < 0R sustained over two review periods |
| 🚫 → ⚠ | Hypothesis-driven re-test only; requires explicit Money Maker proposal |

Diffs are written to `ai-core/millionaire/state/SYNTHESIS-WEEKLY-REGIME.md`. Director signs before the matrix is updated. The detector picks up the new matrix on the next tick — no restart required.

---

## Open questions for v0.2 review

1. Should `S5_pre_event_coil` differentiate between scheduled-macro (FOMC/CPI) and scheduled-single-name (earnings)? Current matrix lumps them; expectation is they behave differently.
2. Symmetric down-trend states (`S3_healthy_downtrend`, `S6_capitulation_chase`) — same matrix flipped, or worth their own row?
3. Cross-asset coupling: when crypto is in S4 and equities are in S2, do the equities prims need a haircut? Currently treated as independent.
4. The HVN/LVN ⚠ entries in S2/S4 are first-principles guesses pending the v1 backtest. Re-evaluate after 30 days of paper trades.

These do not block v0.1 — they are the agenda for the first scheduled review.
