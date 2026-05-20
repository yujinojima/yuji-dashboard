# Orderflow scoring and allocator integration design — Stage 4

Generated: 2026-05-20

Research-only artifact for `ai-core/plays/2026-05-20-orderflow-prim-research.md` Stage 4.

This design explains how orderflow features should feed the existing allocator/scoring stack without replacing `data/primitive_scores.csv` or the locked `final_score` promotion model. No trading, exchange/API use, backfill, config change, container action, or Stage 5 checkpoint was performed.

## Non-negotiable scoring boundary

Orderflow is **not** a new promotion model.

Existing locked primitive score remains primary:

```text
final_score =  0.55 * profit_n
             + 0.15 * ddq_n
             + 0.10 * sharpe_n
             + 0.10 * profit_factor_n
             + 0.10 * trades_per_month_n
```

Rules:

- `final_score` remains the ranking/promotion authority.
- Orderflow features may create candidate primitives or modifiers, but they must earn evidence through Freqtrade/walk-forward/replay before promotion.
- Missing/blank score rows remain `UNSCORED/TEST`; do not invent scores for PivotBreakout, Swarm, or orderflow.
- Exit diagnostics stay separate and must not be blended into `final_score`.
- Orderflow context is evidence, not proof.

## Target architecture

Best-case architecture:

```text
1. Strategy map says which strategy/primitive is being evaluated
2. Market-state allocator says whether the state is eligible or hostile
3. Orderflow layer asks whether participation confirms, rejects, or crowds the setup
4. Evidence layer checks replay/backtest quality
5. Locked score layer ranks/promotes only when evidence exists
```

Orderflow should sit **between market-state eligibility and final scoring**, as an attribution and decision-quality layer.

```text
market_state_label
+ strategy_prim_map
+ orderflow_feature_rows
+ primitive/state evidence
+ primitive_scores.csv
→ research decision: boost / allow / down-weight / block / hold / exit-aid
```

## Role definitions

### 1. Confirmation role

A confirmation feature supports the base strategy thesis when market state is already acceptable.

Examples:

- PivotBreakout: `trend_up + normal_vol + rising CVD`.
- PivotBreakout: `breakout + OI expansion + neutral funding`.
- Swarm: `pullback + sell-delta exhaustion/absorption`.
- Swarm: `profile_support_retest + reclaim`.

Allocator behavior:

- Adds `orderflow_confirmation_count`.
- Adds reason codes such as `of_confirm_rising_cvd` or `of_confirm_profile_acceptance`.
- Can turn `allow` into `boost_research_candidate` only if score/state evidence is not hostile.
- Cannot override a weak/missing `final_score` into a promoted strategy.

### 2. Filter role

A filter feature identifies hostile participation or crowding that weakens a setup.

Examples:

- `underperform + negative delta`.
- `expansion + funding_crowded_long`.
- `price_down + OI_up` before reclaim.
- `upside_breakout + absorption_resistance_proxy`.

Allocator behavior:

- Adds `orderflow_filter_count`.
- Adds reason codes such as `of_filter_underperform_negative_delta`.
- Can turn `allow` into `down_weight_research_candidate`.
- Can turn already-weak state setups into `block_research_candidate` only after replay evidence supports a hard block.
- Before evidence exists, prefer down-weight/attribution over hard block.

### 3. Quality multiplier role

A quality multiplier adjusts research confidence/weight after the base allocator has made a state/score-aware decision.

Examples:

- Multiple confirming flow features: CVD up + OI expansion + profile acceptance.
- Multiple danger features: expansion + funding crowding + CVD divergence.
- Local proxy feature with lower confidence: volume impulse proxy should have lower weight than true CVD.

Allocator behavior:

- Compute an `orderflow_quality_multiplier` for research reports only.
- Suggested bounded range for research attribution: `0.75` to `1.25`.
- Multiplier applies to **candidate sizing/priority in reports**, not to `final_score`.
- Never write multiplier-adjusted values back into `data/primitive_scores.csv`.

Suggested initial research-only formula:

```text
base = 1.00
+ 0.05 * high_confidence_confirmation_count
+ 0.025 * proxy_confirmation_count
- 0.075 * high_confidence_filter_count
- 0.04 * proxy_filter_count
clamp to [0.75, 1.25]
```

This is for attribution/reporting only until validated.

### 4. Exit-aid role

Exit aids identify weakening flow after entry or near target/extension.

Examples:

- Bearish CVD divergence after breakout.
- Late volume climax during `expansion`.
- Profile rejection at next HVN/value boundary.
- Funding/OI crowding after strong move.

Allocator behavior:

- Emit `orderflow_exit_aid_count` and reason codes.
- Keep exit-aid diagnostics separate from `final_score`.
- Use in replay/post-backtest attribution before any strategy exit changes.

### 5. Standalone candidate role

Some orderflow patterns may become standalone primitives later, but only after they survive the normal evidence path.

Examples:

- Liquidation sweep reclaim.
- Absorption support/resistance.
- Volume-profile acceptance/rejection.

Allocator behavior:

- Store as candidate primitive names, e.g. `orderflow-liquidation-sweep-reclaim`.
- Initial mode is `DISCOVER` or `TEST`, never promoted.
- Must earn its own row/evidence through the score builder and walk-forward process.

## Proposed allocator decision ladder

Orderflow should not be the first decision. It should refine a base state/score decision.

### Step 1 — base strategy eligibility

Inputs:

```text
strategy_prim_map.json
market-state labels
prim-state performance evidence
primitive_scores.csv
```

Output:

```text
base_decision ∈ {boost, allow, down-weight, block, hold}
base_confidence ∈ {low, low_medium, medium, high}
```

### Step 2 — orderflow attribution

Inputs:

```text
orderflow_feature_schema rows
orderflow-indicator-interaction-matrix.csv
market-state labels
strategy family
```

Output columns:

```text
orderflow_best_case_match_count
orderflow_danger_match_count
orderflow_confirmation_count
orderflow_filter_count
orderflow_exit_aid_count
orderflow_quality_multiplier
orderflow_reason_codes
orderflow_source_confidence_min
orderflow_proxy_only
```

### Step 3 — research decision adjustment

Suggested conservative rule table:

| Base decision | Orderflow condition | Research-only adjusted decision |
|---|---|---|
| `boost` | confirmations and no filters | `boost_orderflow_confirmed` |
| `boost` | danger/filter present | `allow_or_down_weight_orderflow_conflict` |
| `allow` | strong confirmations | `boost_research_candidate` |
| `allow` | filters present | `down_weight_research_candidate` |
| `down-weight` | strong confirmations | `hold_or_allow_with_low_confidence` |
| `down-weight` | filters present | `down_weight_orderflow_confirmed` |
| `block` | confirmations present | `hold_conflicting_evidence` |
| `block` | filters present | `block_orderflow_confirmed` |
| `hold` | any | `hold_with_orderflow_notes` |

Important: these labels are for research reports/replay. They do not place or block trades.

## Evidence gates before use

### Gate 0 — schema and source validity

Required before a feature appears in reports:

- Matches `orderflow_feature_schema.json`.
- Has declared `source_type`, `source_grain`, `source_confidence`, and `data_access_status`.
- Proxy features are named with `_proxy` or `source_confidence=proxy_only`.
- No external/API-derived data unless explicitly approved.
- No lookahead: feature timestamp must be available no later than trade entry/candle boundary.

Allowed outcome:

- Feature can appear in offline attribution columns.

### Gate 1 — offline attribution only

Required:

- Join feature rows to historical trades/entries by pair/timeframe/candle timestamp.
- Produce counterfactual labels only:
  - `would_have_confirmed`
  - `would_have_filtered`
  - `orderflow_quality_multiplier`
  - `actual_profit_pct`
- No strategy code changes.
- No Freqtrade config/container changes.

Allowed outcome:

- Research report comparing confirmed vs filtered buckets.

### Gate 2 — historical replay evidence

Required:

- Enough trades per bucket to avoid pure anecdotes.
- Report at minimum:
  - trades count
  - profit % sum
  - win rate
  - profit factor proxy
  - drawdown proxy
  - winners retained
  - losers filtered
- Evidence across relevant windows/pairs, not one lucky segment.
- Separate local proxies from true orderflow data.

Suggested minimum evidence before any hard filter discussion:

```text
>= 30 trades in affected bucket, or explicitly marked low-n
filtered bucket has worse PF / drawdown than baseline
allowed/confirmed bucket improves PF or drawdown without catastrophic winner loss
result holds across more than one pair or window where possible
```

Allowed outcome:

- Candidate for backtest-only inert gate experiment.

### Gate 3 — backtest-only inert gate

Required:

- Explicit Yuji approval for exact experiment.
- No paper/live trading.
- Strategy behavior changes only inside backtest experiment branch/tooling.
- Compare baseline vs:
  - confirmation-only boost/attribution
  - filter-only hard block
  - down-weight/no-op attribution
  - exit-aid attribution

Allowed outcome:

- Backtest evidence for or against orderflow gate.

### Gate 4 — score-layer eligibility

Required before orderflow can affect promotion/ranking:

- The orderflow primitive or modifier has repeatable walk-forward/backtest evidence.
- Score row is created by the normal score-building process, not manually invented.
- `final_score` formula remains unchanged.
- Any multiplier remains an external research field unless the score process is explicitly updated in a separate approved play.

Allowed outcome:

- Orderflow primitive can be ranked by existing score pipeline.

### Gate 5 — paper/live boundary

Still not approved.

Requires explicit Yuji approval for:

- strategy/config/stake/wallet
- exact gate behavior
- kill-switches
- logging
- rollback
- monitoring
- exchange/API permissions

## Integration with existing artifacts

### Inputs

```text
ai-core/plays/outputs/allocator/strategy_prim_map.json
ai-core/plays/outputs/market-state/market-state-binance-{timeframe}.csv
ai-core/plays/outputs/market-state-performance/prim-state-performance.csv
data/primitive_scores.csv
ai-core/plays/outputs/orderflow/orderflow-indicator-interaction-matrix.csv
ai-core/plays/outputs/orderflow/orderflow_feature_schema.json
future: ai-core/plays/outputs/orderflow/features/**.csv
```

### Suggested replay output columns

```text
pair
strategy
open_date
timeframe
base_decision
base_confidence
actual_profit_pct
orderflow_feature_count
orderflow_confirmation_count
orderflow_filter_count
orderflow_exit_aid_count
orderflow_best_case_match_count
orderflow_danger_match_count
orderflow_quality_multiplier
orderflow_proxy_only
orderflow_source_confidence_min
orderflow_adjusted_research_decision
orderflow_reason_codes
```

### Reason-code examples

```text
of_confirm_trend_up_normal_vol_rising_cvd
of_confirm_breakout_oi_expansion
of_confirm_pullback_absorption_support
of_confirm_profile_acceptance
of_filter_expansion_funding_crowding
of_filter_underperform_negative_delta
of_filter_price_down_oi_up
of_exit_bearish_delta_divergence
of_exit_profile_rejection
```

## Strategy-specific design

### PivotBreakout

Primary orderflow confirmations:

1. `upside_breakout + taker_buy_dominant/rising CVD`
2. `breakout + OI expansion + neutral funding`
3. `trend_up + normal_vol + price_up/OI_up`
4. `profile_acceptance above value/HVN`
5. `volume_impulse_confirming` as local proxy

Primary filters:

1. `expansion + funding_crowded_long`
2. `underperform + negative delta`
3. `upside_sweep_reject + CVD divergence`
4. `absorption_resistance_proxy`
5. `perp premium stretched while spot lags`

Initial use:

- Start with attribution and down-weight research candidates.
- Only consider hard block after replay shows filters catch losers without discarding too many winners.

### Swarm

Primary orderflow confirmations:

1. `pullback + sell-delta exhaustion/absorption`
2. `ema50_reclaim/range_low_reclaim + CVD recovery`
3. `profile_support_retest`
4. `sell_climax_reclaim_proxy`
5. `funding reset after pullback`

Primary filters:

1. `underperform + negative delta`
2. `ema50_breakdown + taker_sell_dominant`
3. `price_down + OI_up` before reclaim
4. `range/expansion + persistent negative delta`
5. `crowded positive funding after pullback`

Initial use:

- Use as pullback-quality attribution.
- Swarm evidence is currently low-n, so all orderflow interactions should remain low-confidence until better replay data exists.

## Local-first implementation path, if later approved

Stage 3 identified the safest build-now features:

1. `volume_profile` local proxy
2. `volume_impulse` local proxy
3. `absorption/sweep refinement` local proxy
4. weak OBV/close-location divergence proxy, low confidence

Recommended first research-only path:

```text
Generate local proxy features
→ Join to historical trades and market-state labels
→ Emit attribution columns only
→ Compare confirmed/filter buckets
→ Decide whether any proxy deserves a backtest-only gate experiment
```

Do not begin CVD/OI/funding/liquidation collection without explicit approval.

## Failure controls

Orderflow integration can fail by becoming a noisy overfit layer. Controls:

- Prefer fewer, named reason codes over many weak features.
- Penalize low source confidence.
- Keep proxy-only results separate from true orderflow results.
- Track winner retention, not just filtered losses.
- Require multi-window/pair evidence before hard filters.
- Keep all decisions explainable in markdown/JSON.
- Never silently convert research labels into live/paper gates.

## Acceptance checklist

- Defines orderflow as confirmation, filter, quality multiplier, exit aid, and standalone candidate.
- Preserves `data/primitive_scores.csv` and locked `final_score`.
- Provides evidence gates before orderflow can influence any allocator/gate behavior.
- Keeps local/proxy data separate from approved external/API/paid data.
- Gives PivotBreakout and Swarm-specific integration rules.
- Research-only; no trading, no API keys, no backfills, no Stage 5 checkpoint.
