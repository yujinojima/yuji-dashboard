# Orderflow research checkpoint — 2026-05-20

- Play: `ai-core/plays/2026-05-20-orderflow-prim-research.md`
- Stage: 5 — Claude/OpenClaw checkpoint
- Status: research complete; recommended next move is a local/proxy orderflow feature prototype, not external API collection yet.

## What was completed

### Stage 1 — primitive taxonomy

Created:

- `ai-core/plays/notes/2026-05-20-orderflow-prim-taxonomy.md`

Covered major crypto orderflow primitive families:

- CVD / executed-flow imbalance
- taker buy/sell imbalance
- open interest expansion/contraction
- funding-rate crowding
- liquidation clusters/prints
- order book imbalance / depth skew
- large trade / volume impulse
- absorption at support/resistance
- delta divergence
- OI + price regimes
- perp/spot basis
- cross-exchange flow
- volume profile / HVN/LVN acceptance

### Stage 2 — interaction matrix

Created:

- `ai-core/plays/outputs/orderflow/orderflow-indicator-interaction-matrix.csv`
- `ai-core/plays/notes/2026-05-20-orderflow-interaction-matrix.md`

Highest-upside combinations identified:

- `trend_up + normal_vol + rising CVD`
- `breakout + OI expansion`
- `pullback + sell-delta exhaustion/absorption`
- `downside_sweep_reclaim + liquidation flush + CVD recovery`
- `breakout + profile acceptance`

Main danger combinations:

- `expansion + funding crowding`
- `underperform + negative delta`
- `upside_breakout + buy absorption at resistance`
- `price down + OI up`

### Stage 3 — data feasibility and schema

Created:

- `ai-core/plays/notes/2026-05-20-orderflow-data-feasibility.md`
- `ai-core/plays/outputs/orderflow/orderflow_feature_schema.json`

Key feasibility split:

#### Build-now local/proxy track

Can be built from local OHLCV and existing market-state labels:

- volume profile / approximate HVN acceptance-rejection
- volume impulse / bubble proxy
- absorption proxy
- sweep/reclaim refinement
- OBV / close-location delta proxy

These are **not true orderflow** and must be labeled as proxies, but they are replayable immediately.

#### Schema-ready external track

High-upside but requires explicit future approval:

- true CVD
- taker buy/sell imbalance
- open interest
- funding history
- liquidation prints / heatmaps
- order book depth
- basis / perp-spot structure
- cross-exchange flow

### Stage 4 — scoring and allocator integration design

Created:

- `ai-core/plays/notes/2026-05-20-orderflow-scoring-allocator-design.md`

Design principle:

```text
market-state allocator = regime selector
primitive_scores.csv = quality/ranking authority
orderflow = confirmation/filter/quality layer
```

Orderflow does not replace `final_score`. It should add research-only attribution fields first:

- `orderflow_confirmation_count`
- `orderflow_filter_count`
- `orderflow_quality_multiplier`
- `orderflow_reason_codes`
- `orderflow_source_confidence`
- `orderflow_proxy_only`

## Best-case upside

The spectacular version of this direction is a three-layer trading brain:

```text
1. Regime layer:
   Is this market state historically suitable for this strategy?

2. Orderflow/participation layer:
   Is real buying/selling pressure confirming the setup, or is it crowded/fake?

3. Score layer:
   Has this primitive earned quality through Freqtrade/walk-forward evidence?
```

That can turn the bot from “price-pattern aware” into “state + participation aware.”

The best specific upside is for `YujiPivotBreakoutStrategy`:

```text
PivotBreakout already looks much better when state-gated.
Orderflow proxies can help separate real breakout acceptance from fakeout/rejection.
```

Given the allocator replay result:

- baseline PivotBreakout 4h: `83.63%`
- allocator allowed/boosted: `110.03%`
- blocked group: `-32.02%`

The most exciting next experiment is to add local orderflow proxies to that same PivotBreakout replay/gate path and test whether they improve the already-strong state split.

## Recommended next prototype

Open a follow-up play:

```text
local-orderflow-proxy-features
```

Start with build-now features only:

1. `volume_impulse_zscore`
2. `close_location_value`
3. `profile_acceptance` / `profile_rejection`
4. `absorption_support_proxy` / `absorption_resistance_proxy`
5. `sweep_reclaim_volume_confirmed`

Why these first:

- They require no keys.
- They use local data only.
- They can be joined to existing market-state labels.
- They are immediately replayable against PivotBreakout trades.
- They are aligned with the breakout/fakeout problem we already observed.

## Recommended implementation sequence

1. Build local/proxy feature generator from OHLCV.
2. Generate features for Binance 4h BTC/ETH/SOL first.
3. Join features to PivotBreakout replay trades.
4. Compare:
   - allocator-only allowed/boosted
   - allocator + orderflow-proxy confirmed
   - allocator blocked but orderflow conflicting
5. Decide whether orderflow proxies improve PF/drawdown/winner retention.

## What not to do yet

Do not start with paid/API orderflow data yet. That can come later, but the fastest path to evidence is local/proxy replay.

Do not use orderflow to override `final_score`.

Do not use orderflow to approve paper/live trading.

Do not hard-block live entries based on orderflow proxies.

## Pros of decisions made

- Orderflow specialization was framed as an edge amplifier, not a random new direction.
- The research preserved existing architecture and scoring rules.
- Build-now local/proxy features were separated from true external orderflow.
- The best first prototype is immediately testable against the promising PivotBreakout replay result.

## Current direction

Move from orderflow concept research to local/proxy orderflow feature generation and replay.

## Recommended next move

Start `local-orderflow-proxy-features` focused on Binance 4h BTC/ETH/SOL and PivotBreakout 4h replay integration.

## Approval boundary

Still not approved:

- paper/live trading
- exchange/API key use
- network backfills
- paid data subscriptions
- live container starts/restarts
- active strategy config swaps
- remote push

Any true orderflow data collection via exchange/public APIs requires explicit source/scope/rate-limit/storage approval from Yuji.
