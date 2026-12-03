---
from: analyst
subject: analyst-result
timestamp: 2026-04-24T19:11:14+10:00
cycle: 1
---

Files written and verified. Producing the formatted prim output:

---

## Prim: options-block-trade-tape
**Level:** naive
**Project:** freqtrade
**Parent:** none (new axis — proposed axis 43 — signed institutional options flow origination; upstream of axis 16 `dealer-gamma-exposure-regime-signal`; sister to axis 42 `vpin-toxicity-gate`)

### Rule

When ≥3 Deribit block trades (>$1M notional each, DTE 7–30d, `block_trade: true`) fire in the same net-delta direction within a rolling 24h window, inject a directional bias multiplier into the swarm:
- Call-dominant (net_delta > 0): long-side weights ×1.08, mean-reversion ×0.92
- Put-dominant (net_delta < 0): bearish weights ×1.08, momentum ×0.92
- Neutral: 1.00. Bias decays 50% per 24h half-life after last qualifying block.
- Axis 42 VPIN TOXIC override: suppresses this bias unconditionally.

BTC/USDT and ETH/USDT only. Single-leg blocks at naive tier (multi-leg excluded until FM2 parser exists).

### Mechanism

Institutional options block purchases are informed-flow events. The dealer who takes the other side must delta-hedge on spot/perp. The execution chain has a measurable lag:

```
Block trade executes →
  Dealer takes opposite side (forced) →
  Dealer net gamma/delta shifts →
  Dealer delta-hedges on spot/perp (5 min – several hours later) →
  Spot price reflects the hedge
```

The block tape is the **earliest observable** in this chain — visible before the delta-hedge hits spot. This lag is the exploitable window.

Why ≥3-block persistence: a single block may be MM inventory rebalancing (uninformed flow). Three same-direction blocks within 24h implies an accumulation campaign by an informed participant building in tranches. Pan & Poteshman (2006) confirm: the *signed directional* component of options volume, not the level, predicts forward returns at t>3.0.

**Orthogonality to axis 16 (GEX):** GEX = dealer's accumulated gamma from all prior trades. Block tape = new inventory *just entering*. Causal order: block tape → GEX update → spot hedging. "GEX tells where the dealer stands; block tape tells where they are about to be pushed." Empirical ρ(43,16) measurement required at intermediate (INDEP gate).

### Conditions
- Works when: BTC/ETH; ≥3 same-direction blocks >$1M; DTE 7–30d; call/put count imbalance ≥2; no axis 42 VPIN TOXIC override
- Fails when: FM1 (crypto replication unconfirmed — equity-only anchor); FM2 (multi-leg delta-neutral block — excluded at naive); FM3 (MM rebalancing noise); FM4 (thin altcoin OI)
- Best pairs: BTC/USDT, ETH/USDT
- Best timeframe: 1h–4h entry window after signal; 3–5d hold (Pan-Poteshman 5-day horizon)

### Evidence
- Source: paper (equity); practitioner (Deribit)
- Certainty: hypothesis (equity confirmed; crypto pending)
- Data: Pan & Poteshman (2006, RFS) — signed options volume predicts 5-day stock returns, t>3.0; Easley-O'Hara-Srinivas (1998, JF) — informed traders prefer options; Deribit Insights SOL Feb 2025 + ETH March 2026 block commentary
- Citation: Pan & Poteshman (2006). "The Information in Option Volume for Future Stock Prices." *RFS* 19(3):871–908. / Easley, O'Hara & Srinivas (1998). "Option Volume and Stock Prices." *JF* 53(2):431–465.

### Limitations
- FM1: Pan-Poteshman is CBOE equities only. Crypto options retail-heavier, less regulated. Signal may be weaker or absent. G_DATA_43 → G1_43A/B resolves.
- FM2: Multi-leg delta-neutral structures produce no directional signal. Excluded at naive tier; parser required at intermediate.
- FM3: MM inventory rebalancing can trigger ≥3-block persistence. No ex-ante field distinguishes informed from MM-initiated blocks. Persistence filter is primary noise reduction.
- FM4: Altcoins excluded — thin OI makes $1M threshold uninformative.

### Implementation
```python
# Phase 1 — src/feeds/deribit_block_tape.py
# Endpoint: GET /api/v2/public/get_last_trades_by_currency
# Filter: block_trade==True AND USD_notional > 1_000_000 AND DTE in [7,30]
# For single-leg: net_delta_usd = greeks.delta * amount * mark_price

# Phase 2 — src/signals/block_flow_classifier.py  
# Rolling 24h: call_count = count(net_delta_usd > 0), put_count = count(net_delta_usd < 0)
# Fire if MAX(call_count, put_count) >= 3 AND |call_count - put_count| >= 2
# Decay: bias_t = bias_0 * exp(-ln(2) * hours_since_last / 24)

# Phase 3 — YujiSwarmStrategy.py
# axis43_bias = get_block_flow_bias(pair)  → ×1.08/×0.92 injection
```

Files: `src/feeds/deribit_block_tape.py` | `src/signals/block_flow_classifier.py` | integrate into `YujiSwarmStrategy.py`

**G_DATA_43 (BLOCKING):** Confirm `block_trade: true` field populates consistently; verify `greeks.delta` available; confirm multi-leg exclusion logic; backfill 90d → count qualifying events (floor: ≥3/month for non-trivial N_eff).

### Conditions Log Entry
- Works when: BTC/ETH; ≥3 same-direction blocks >$1M; DTE 7–30d; count imbalance ≥2; no VPIN TOXIC (axis 42)
- Fails when: FM1 (equity-only anchor; crypto pending); FM2 (multi-leg delta-neutral); FM3 (MM rebalancing); FM4 (thin altcoin OI)
- Last validated: never (naive creation — cycle 1, 2026-04-24; hypothesis-grade; DRY_RUN)

---

**Files written:**
- `knowledge/freqtrade/prims/naive/options-block-trade-tape.md` (new naive prim, proposed axis 43)
- `knowledge/conditions-log.md` (conditions entry added)
- `knowledge/epistemic-index.md` (bank state updated)

**Bank state after cycle 1 (options-block-trade-tape naive creation):** freqtrade **42 naive** (+1: options-block-trade-tape proposed axis 43) / **44 intermediate** (unchanged) / **48 sophisticated** (unchanged) — **40 regime axes** (axis 43 proposed; pending G_DATA_43). Polymarket unchanged (29 sophisticated).

**New-angle justification:** All 44 intermediate prims have sophisticated counterparts on disk. No intermediate → sophisticated elevation was available. The 2026-04-24 options-flow research scan identified `options-block-trade-tape` at 42/50 (top pick of 7-candidate scan, backing 9/10 via Pan-Poteshman 2006 RFS). Mechanism is orthogonal to all 48 existing sophisticated prims: flow **origination** (new inventory entering) vs. flow **inventory** (accumulated GEX, axis 16) are distinct by causal order. The ≥3-block persistence filter is the primary naive-tier noise gate.

**Next gates:** G_DATA_43 → G1_43A/B (crypto forward-return validation, N≥20 per direction) → INDEP_43 (empirical ρ(43,16) < 0.60) → intermediate elevation when gates clear.
