# Orderflow interaction matrix — Stage 2

Generated: 2026-05-20

Research-only artifact for `ai-core/plays/2026-05-20-orderflow-prim-research.md` Stage 2.

Primary CSV:

```text
ai-core/plays/outputs/orderflow/orderflow-indicator-interaction-matrix.csv
```

This maps Stage 1 orderflow primitives against the existing market-state labels and implemented strategy families. It does **not** place trades, use exchange/API keys, fetch data, start backfills, create `final_score`, approve paper/live gating, or replace the locked `data/primitive_scores.csv` promotion layer.

## Existing context used

### Market-state labels

Current allocator labels are OHLCV-derived stratifiers:

- `trend_vs_range`: `trend_up`, `trend_down`, `range`, `unknown`
- `volatility_compression_expansion`: `compression`, `normal_vol`, `high_vol`, `expansion`, `unknown`
- `relative_strength_vs_btc_eth`: `strong_outperform`, `outperform`, `inline`, `underperform`, `strong_underperform`, `unknown`
- `reclaim_breakdown`: `range_low_reclaim`, `range_low_breakdown`, `range_high_breakout`, `ema50_reclaim`, `ema50_breakdown`, `none`
- `liquidity_sweep_fakeout_proxy`: `downside_sweep_reclaim`, `downside_sweep_breakdown`, `upside_sweep_reject`, `upside_breakout`, `none`

These are context labels, not proof or execution signals.

### Strategy families

- `YujiPivotBreakoutStrategy` → `structural-pivot-breakout`, 4h, currently `UNSCORED/TEST`.
- `YujiSwarmStrategy` → `ema-pullback-dynamic-support + mtf-momentum-alignment`, 1h target, currently `UNSCORED/TEST`.

Orderflow's job is to ask whether market-state eligibility has real liquidity/participation behind it.

## Matrix structure

The CSV has one row per interaction pattern, not one row per primitive. Columns:

- `orderflow_primitive`
- `feature_signal`
- `market_state_dimension`
- `state_labels`
- `strategy_family`
- `interaction_type`: `best_case` or `danger`
- `role`: confirmation, filter, standalone candidate, exit aid, or scoring modifier
- `best_case_combination`
- `danger_combination`
- `expected_effect`
- `timeframe_fit`
- `source_feasibility`
- `implementation_note`
- `evidence_status`

## Highest-value best-case combinations

### 1. `trend_up + normal_vol + rising CVD`

Best fit:

- PivotBreakout: trend continuation with not-yet-overextended volatility.
- Swarm: pullback continuation where trend state is supportive and flow recovers.

Why it matters:

- `trend_up` gives directional structure.
- `normal_vol` avoids late expansion/chase conditions.
- Rising CVD confirms aggressive participation rather than passive drift.

Recommended role:

- Confirmation and scoring modifier.
- Not standalone until CVD/taker data is collected and replayed.

Danger mirror:

- `trend_up + expansion + flattening/negative CVD` → price is extended while participation fades.

### 2. `breakout + OI expansion`

Best fit:

- PivotBreakout primary confirmation.

Why it matters:

- `upside_breakout` or `range_high_breakout` tells us price breached structure.
- OI expansion tells us new derivative participation is entering.
- If paired with positive delta and neutral funding, this is the cleanest continuation version.

Recommended role:

- Confirmation and scoring modifier.

Danger mirror:

- `breakout + OI spike + funding_crowded_long + expansion` → crowded late leverage chase.

### 3. `pullback + sell-delta exhaustion/absorption`

Best fit:

- Swarm primary confirmation around EMA/dynamic support.
- PivotBreakout secondary confirmation after breakout retest.

Why it matters:

- A pullback is only attractive if sellers stop making progress.
- Sell delta exhaustion, absorption at support, lower wick/reclaim, or volume-climax reclaim can identify the transition from liquidation/selling pressure to continuation.

Recommended role:

- Confirmation, filter, and future standalone candidate.

Danger mirror:

- `ema50_breakdown` or `range_low_breakdown` + persistent taker-sell dominance → do not treat the dip as support.

### 4. `downside_sweep_reclaim + liquidation flush + CVD recovery`

Best fit:

- Swarm continuation after forced-selling washout.
- PivotBreakout if reclaim happens inside larger trend-up structure.

Why it matters:

- The current system already has an OHLCV-only `downside_sweep_reclaim` proxy.
- True liquidation context would separate a random wick from forced leverage flush.

Recommended role:

- Confirmation and standalone candidate after data feasibility is proven.

Danger mirror:

- `downside_sweep_breakdown + liquidation cascade` → continuation risk to downside.

### 5. `breakout + profile acceptance`

Best fit:

- PivotBreakout, because it can be approximated from local OHLCV without API keys.
- Swarm, as support confluence during pullbacks to accepted high-volume nodes.

Why it matters:

- Acceptance above value/HVN helps distinguish real breakout from rejection.
- It can also provide exit/target context near next high-volume node.

Recommended role:

- Confirmation, exit aid, scoring modifier.

## Primary danger combinations

### 1. `expansion + funding crowding`

This is the most important broad danger combination.

Why it matters:

- `expansion` already means volatility is elevated or late.
- Extreme positive funding means longs are paying up and may be crowded.
- Together they warn against chasing a breakout or buying a pullback that has not actually reset.

Recommended behavior:

- Down-weight or filter until replayed.
- Stronger danger if paired with OI spike, negative CVD divergence, or weak relative strength.

### 2. `underperform + negative delta`

Why it matters:

- The allocator already treats `underperform` cautiously for both PivotBreakout and Swarm.
- Negative delta confirms aggressive selling/distribution, not just benchmark noise.

Recommended behavior:

- Filter or down-weight long setups.
- Require repair before re-eligibility: relative strength returns to `inline/outperform`, CVD stabilizes, or price reclaims support.

### 3. `upside_breakout + buy absorption at resistance`

Why it matters:

- Price can breach the prior high while aggressive buyers are absorbed by passive sellers.
- This is a classic fakeout shape: high volume, wick/reject, close back below level, CVD fails.

Recommended behavior:

- PivotBreakout filter or exit aid.
- Especially dangerous if the volatility label is already `expansion`.

### 4. `price down + OI up`

Why it matters:

- More leverage is entering while price weakens.
- For long continuation systems, this can indicate trapped longs or aggressive shorts pressing breakdown.

Recommended behavior:

- Swarm down-weight until there is reclaim plus delta repair.
- PivotBreakout should avoid treating this as healthy pullback without absorption evidence.

### 5. `perp premium spike + spot lag + crowded funding`

Why it matters:

- Move may be leverage-led rather than broad spot demand.
- If paired with expansion, risk of late squeeze exhaustion rises.

Recommended behavior:

- Scoring penalty or exit aid; not a standalone short signal without validation.

## Strategy-family mapping

### PivotBreakout

Best orderflow confirmations:

1. `upside_breakout + taker_buy_dominant + rising CVD`
2. `range_high_breakout/upside_breakout + OI expansion + neutral funding`
3. `trend_up + normal_vol + price_up/OI_up + positive delta`
4. `breakout + profile acceptance above value/HVN`
5. `multi-venue/broad participation` if later data exists

Main filters/dangers:

1. `expansion + funding_crowded_long`
2. `upside_sweep_reject + liquidation spike + CVD divergence`
3. `range_high_breakout + buy absorption at resistance`
4. `underperform + negative delta`
5. `perp premium stretched while spot lags`

Operational research stance:

- Use orderflow first as confirmation/scoring modifier, not a hard gate.
- Hard filters should wait until historical replay shows that blocked trades are lower quality without discarding too many winners.

### Swarm

Best orderflow confirmations:

1. `trend_up + normal_vol + CVD recovery after pullback`
2. `ema50_reclaim/range_low_reclaim + sell-delta exhaustion`
3. `pullback + absorption_support`
4. `downside_sweep_reclaim + liquidation flush + CVD recovery`
5. `pullback to accepted volume-profile support`

Main filters/dangers:

1. `range` or `expansion` plus persistent negative delta
2. `underperform + negative delta`
3. `price down + OI up` before reclaim
4. `ema50_breakdown + taker_sell_dominant`
5. `funding still crowded positive after pullback`

Operational research stance:

- Orderflow is most valuable for Swarm as pullback-quality evidence.
- The best-case version waits for sellers to exhaust/absorb at support before continuation.

## Local-first candidates from the matrix

These can likely be prototyped without exchange keys or paid access, using existing local OHLCV once Stage 3 approves schema/feasibility:

1. **Volume profile / HVN acceptance-rejection**
   - Approximate from lower-timeframe local OHLCV.
   - Strong match for PivotBreakout acceptance and Swarm support retests.

2. **Volume impulse / bubble proxy**
   - Use local volume z-score and close-location value.
   - Cannot classify aggressor side, but useful as a conservative proxy.

3. **Absorption/sweep proxy refinement**
   - Combine current sweep/reclaim labels with high volume, wick size, close location, and failed progress.
   - Does not prove true absorption, but is auditable and replayable.

4. **Profile support/rejection exit aid**
   - Uses local candles and can generate target/risk context without external data.

## External-data candidates to keep schema-ready

These have high upside but should remain blocked until Stage 3 feasibility and explicit approval for data collection:

- CVD and taker buy/sell imbalance
- Open interest and OI+price regimes
- Funding history and crowding
- Long/short ratios
- Liquidation prints/clusters
- Perp/spot basis
- Cross-exchange flow
- Historical order book depth/imbalance

## Implementation guidance for later stages

Recommended row-level label logic for future features:

```text
state labels say: eligible or questionable
orderflow label says: confirming, neutral, diverging, crowded, or exhausted
strategy family says: breakout continuation or pullback continuation
→ output: boost, allow, down-weight, filter, or exit-aid candidate
```

Do not immediately hard-code execution behavior. For backtests/replay, output attribution columns first:

```text
orderflow_best_case_match
orderflow_danger_match
orderflow_confirmation_count
orderflow_filter_count
orderflow_exit_aid_count
orderflow_reason_codes
```

Then compare historical trade quality before any gate is considered.

## Acceptance checklist

- Includes best-case `trend_up + normal_vol + rising CVD`.
- Includes `breakout + OI expansion`.
- Includes `pullback + sell-delta exhaustion/absorption`.
- Includes danger `expansion + funding crowding`.
- Includes `underperform + negative delta` as filter.
- Maps primitives against market-state labels and PivotBreakout/Swarm strategy families.
- Preserves research-only boundary and locked scoring system.
