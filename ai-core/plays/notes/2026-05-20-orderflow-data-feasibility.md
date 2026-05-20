# Orderflow data feasibility and v0 schema — Stage 3

Generated: 2026-05-20

Research-only artifact for `ai-core/plays/2026-05-20-orderflow-prim-research.md` Stage 3.

Schema output:

```text
ai-core/plays/outputs/orderflow/orderflow_feature_schema.json
```

No keys, no exchange/API use, no paid-data dependency, no network backfill, no trading, and no Stage 4 scoring integration were performed.

## Executive summary

Orderflow should be split into two tracks:

1. **Build-now local/proxy track** — uses existing local OHLCV and market-state labels. This cannot prove true orderflow, but it can create auditable, replayable proxies for volume profile, volume impulse, sweep/reclaim refinement, and absorption-like behavior.
2. **Schema-ready external track** — defines how true CVD, taker imbalance, OI, funding, liquidation, order book, basis, and cross-exchange flow would be stored if Yuji later approves public API/manual/paid data collection.

Recommended current direction: start with local/proxy features only after approval for an implementation play. Keep external fields schema-ready but blocked.

## Current local assets and limits

Available local context from prior stages:

- Existing Freqtrade OHLCV data under the known project data area.
- Existing market-state CSVs for Binance 1h/4h labels.
- Existing allocator strategy mapping:
  - `YujiPivotBreakoutStrategy` → 4h `structural-pivot-breakout`, `UNSCORED/TEST`.
  - `YujiSwarmStrategy` → 1h target `ema-pullback-dynamic-support + mtf-momentum-alignment`, `UNSCORED/TEST`.
- Existing Stage 2 matrix:
  - `ai-core/plays/outputs/orderflow/orderflow-indicator-interaction-matrix.csv`

Hard limitation:

- Standard OHLCV cannot observe true CVD, taker side, order book depth, OI, funding, liquidation prints, or long/short ratios.
- Any local implementation using candles must be named as a **proxy** and validated as a proxy.

## Feasibility tiers

### Tier A — build now from local data, no keys, no network

These are the safest first candidates because they can be derived from local OHLCV and existing market-state labels.

| Primitive / feature family | Build-now status | Raw data needed | What v0 can produce | Best use | Caveat |
|---|---|---|---|---|---|
| Volume profile / HVN acceptance-rejection | Build now | Local OHLCV, preferably lower timeframe; rolling/session lookback | `profile_acceptance`, `profile_rejection`, `profile_support_retest`, distance to POC/value area | PivotBreakout breakout acceptance; Swarm support retest | Candle-derived volume-at-price is approximate, not tick profile |
| Volume impulse / bubble proxy | Build now as proxy | Local volume, OHLC, rolling volume baseline | volume z-score, close-location value, late-climax proxy, sell-climax reclaim proxy | Breakout participation proxy; pullback exhaustion proxy | Cannot identify individual large trades or aggressor side |
| Absorption proxy | Build now as proxy | OHLCV, wick size, close location, EMA/rolling high-low levels, volume z-score | `absorption_support_proxy`, `absorption_resistance_proxy`, failed-progress flags | Swarm pullback quality; PivotBreakout fakeout filter | True absorption requires delta/L2; local version is price/volume behavior only |
| Sweep/reclaim refinement | Build now as proxy | Existing `liquidity_sweep_fakeout_proxy`, OHLCV, volume z-score | stronger sweep/reclaim labels with volume and close-location confidence | Distinguish clean reclaims from weak wicks | Still cannot prove stop run or liquidation cluster |
| OBV/close-location delta proxy | Build now but low confidence | OHLCV only | weak `flow_proxy_up/down`, divergence proxy | Experimental fallback for delta divergence | Should not be called true CVD/delta |

Suggested local-first feature names:

```text
profile_acceptance
profile_rejection
profile_support_retest
volume_impulse_zscore
sell_climax_reclaim_proxy
late_volume_climax_proxy
absorption_support_proxy
absorption_resistance_proxy
sweep_reclaim_volume_confirmed
obv_divergence_proxy
```

### Tier B — free/manual, research-only snapshots, no backfill automation

These can support qualitative research or small manually recorded case studies, but are not enough for systematic backtests unless later converted into an approved dataset.

| Primitive / feature family | Source type | What can be done now | Use | Caveat |
|---|---|---|---|---|
| Funding-rate crowding | Free/manual pages/screenshots | Manually note extreme funding examples around historical setups if visible | Context for `expansion + funding crowding` danger | Manual, sparse, non-replayable unless timestamped carefully |
| Long/short ratio | Free/manual pages/screenshots | Manually record crowding snapshots | Context for crowded-long/short cases | Venue-specific, lagged, not systematic |
| Liquidation heatmaps/clusters | Free/manual public charts | Hypothesis notes only | Identify likely liquidation sweep examples | Estimated and changing; cannot be joined reliably without data capture |
| Order book imbalance | Manual/live screenshots | Qualitative notes around current examples | Execution intuition | Not historical; spoofable; not backtestable |
| Cross-exchange visual flow | Manual chart comparison | Case-study only | Spot-led vs perp-led narratives | Not systematic, subjective |

Manual observations should use the same schema with:

```text
source_type = free_manual
source_grain = manual_snapshot
source_confidence = manual_only
```

### Tier C — approved free/public API required before use

These are high-upside but blocked until explicit approval for exact source, scope, rate limits, and storage path. No collection was performed in this stage.

| Primitive / feature family | Data needed | Why useful | Approval needed |
|---|---|---|---|
| CVD / executed-flow imbalance | Historical trades or taker buy/sell volume | Confirms real participation behind breakouts/pullbacks | Public market-data endpoint and backfill scope |
| Taker buy/sell imbalance | Taker buy volume and total volume by candle/window | Lightweight CVD substitute | Public endpoint and storage plan |
| Open interest | OI contracts/notional by symbol/time | Breakout participation and trapped leverage regimes | Public OI endpoint and symbol mapping |
| OI + price regimes | OI + local/venue candles | `price_up/OI_up`, `price_down/OI_up`, etc. | Same as OI plus candle alignment |
| Funding history | Funding rates, next funding time, mark/index price | Crowding filter, especially `expansion + funding crowding` | Public funding endpoint and history range |
| Long/short ratios | Account/position ratios | Positioning crowd filter | Public endpoint and interpretation rules |
| Liquidation prints | Liquidation side/price/size/time | Confirms true leverage flush/cascade | Public stream/history availability check |
| Perp/spot basis | Spot price, perp mark/index price | Spot-led vs leverage-led breakout filter | Spot/perp source mapping |
| Cross-exchange flow | Synchronized venue data | Broad participation confirmation | Multi-venue source plan |

### Tier D — paid or prospectively collected data likely required

These are powerful but not practical for immediate historical replay unless Yuji chooses a vendor or a forward-collection plan.

| Primitive / feature family | Why paid/prospective | Use |
|---|---|---|
| Historical L2 order book depth | Exchanges usually provide live snapshots, not convenient historical books | Bid/ask depth skew, support/resistance execution filter |
| Accurate tick-based volume profile | Requires trade prints or tick volume-at-price | More accurate acceptance/rejection and HVN/LVN levels |
| Historical liquidation heatmaps | Heatmap levels are often proprietary/estimated | Cluster/sweep context |
| Normalized multi-venue derivatives data | Synchronization and symbol normalization are complex | Cross-exchange flow and broad participation |
| Options/dealer gamma style flow | Not core to this crypto orderflow v0 and often paid | Later macro/derivatives context only |

## Per-primitive feasibility verdict

| Primitive | Build now locally? | Free/manual now? | Needs approved API? | Paid optional? | v0 recommendation |
|---|---:|---:|---:|---:|---|
| CVD / executed-flow imbalance | No | Case-study only | Yes | Yes | Schema-ready only; do not proxy as true CVD |
| Taker buy/sell imbalance | No unless local taker fields exist | Case-study only | Yes | Yes | Schema-ready only |
| Open interest expansion/contraction | No | Snapshot only | Yes | Yes | Schema-ready only |
| OI + price regimes | No | Snapshot only | Yes | Yes | Schema-ready once OI exists |
| Funding-rate crowding | No | Yes, sparse | Yes | Yes | Manual/context now; systematic later |
| Long/short ratio | No | Yes, sparse | Yes | Yes | Manual/context now; systematic later |
| Liquidation clusters/prints | OHLCV sweep proxy only | Yes, qualitative | Yes for prints if available | Yes | Local sweep proxy now; true liquidations later |
| Order book imbalance/depth skew | No | Live screenshot only | Prospective only | Yes | Defer; not backtestable locally |
| Large trade / volume bubble impulse | Volume proxy yes | Case-study yes | Yes for true prints | Yes | Build local volume impulse proxy first |
| Absorption at support/resistance | Proxy yes | Case-study yes | Yes for delta/L2 | Yes | Build local absorption proxy first |
| Delta divergence vs price | OBV/CLV proxy only | Case-study yes | Yes for true CVD | Yes | Keep true delta blocked; local proxy low confidence |
| Perp-spot basis | Maybe only if local spot+perp exists; assume no | Snapshot yes | Yes | Yes | Schema-ready only |
| Cross-exchange flow divergence | No | Qualitative only | Yes | Yes | Defer |
| Volume profile / HVN acceptance-rejection | Yes, approximate | Yes | Optional | Yes | Highest local-first candidate |

## Minimal v0 feature schema

The JSON schema defines one row per:

```text
exchange + venue_type + pair + timeframe + candle_open_ts + feature_family + feature_name + source_type + source_dataset
```

Required join keys:

```text
exchange
pair
timeframe
candle_open_ts
```

Core required fields:

```text
schema_version
generated_at
exchange
venue_type
pair
timeframe
candle_open_ts
feature_family
feature_name
feature_role
feature_direction
feature_label
source_type
source_dataset
source_grain
source_confidence
data_access_status
```

Recommended numeric fields:

```text
feature_value
feature_unit
feature_zscore
feature_percentile
lookback_candles
```

Recommended allocator/context fields:

```text
market_state_key
trend_vs_range
volatility_compression_expansion
relative_strength_vs_btc_eth
reclaim_breakdown
liquidity_sweep_fakeout_proxy
strategy_family_fit
interaction_type
reason_codes
```

## Data-access status definitions

Use these statuses consistently:

- `build_now_local`: can be derived from local files without network/API/secrets.
- `manual_research_only`: can be manually observed but not systematically replayed.
- `requires_approval_free_api`: public data may exist, but collection/backfill needs explicit approval.
- `requires_paid_source`: likely needs commercial data for historical depth/quality.
- `blocked_no_source`: no known source in current environment.
- `schema_placeholder`: defined now only so later data can fit the same shape.

## Minimal local v0 feature set

If an implementation play is later approved, the smallest useful local-only dataset would include:

### 1. Volume impulse proxy

Inputs:

```text
open, high, low, close, volume
rolling volume mean/std or percentile
```

Outputs:

```text
volume_impulse_zscore
volume_impulse_percentile
close_location_value
volume_impulse_confirming
late_volume_climax_proxy
sell_climax_reclaim_proxy
```

Interactions:

- PivotBreakout: `upside_breakout + volume_impulse_confirming`.
- Swarm: `range_low_reclaim/downside_sweep_reclaim + sell_climax_reclaim_proxy`.

### 2. Absorption/sweep refinement proxy

Inputs:

```text
OHLCV
rolling 20-candle highs/lows
EMA/support levels if available
existing reclaim/sweep labels
volume impulse proxy
```

Outputs:

```text
absorption_support_proxy
absorption_resistance_proxy
sweep_reclaim_volume_confirmed
failed_progress_high_volume
```

Interactions:

- Swarm: `pullback + sell-delta exhaustion/absorption` local proxy.
- PivotBreakout: filter `upside_sweep_reject + absorption_resistance_proxy`.

### 3. Volume profile / acceptance-rejection proxy

Inputs:

```text
lower-timeframe local OHLCV if available
lookback window/session definition
```

Outputs:

```text
profile_acceptance
profile_rejection
profile_support_retest
poc_distance_pct
value_area_position
```

Interactions:

- PivotBreakout: `breakout + profile_acceptance`.
- Swarm: `pullback to accepted HVN/value + reclaim`.

## Recommended storage paths

Feature schema:

```text
ai-core/plays/outputs/orderflow/orderflow_feature_schema.json
```

Future generated feature data:

```text
ai-core/plays/outputs/orderflow/features/{feature_family}/{exchange}/{venue_type}/{timeframe}/{pair_slug}.csv
```

Examples:

```text
ai-core/plays/outputs/orderflow/features/volume_profile/binance/derived_local/4h/BTC_USDT.csv
ai-core/plays/outputs/orderflow/features/local_proxy/binance/derived_local/1h/SOL_USDT.csv
```

## Quality and validation requirements before any use

Before any feature can influence allocator behavior, require:

1. Deterministic generation from declared inputs.
2. No lookahead: only candles/data available at or before `candle_open_ts`/entry time.
3. Explicit `source_type`, `source_grain`, and `source_confidence`.
4. Clear proxy naming when using OHLCV approximations.
5. Replay/backtest attribution before any gate.
6. Preservation of `data/primitive_scores.csv` / locked `final_score` as promotion authority.
7. No invented score rows for PivotBreakout, Swarm, or orderflow primitives.

## Recommended next move after Stage 3

Proceed to Stage 4 design only when requested: define how these features should feed the allocator/scoring stack as confirmation, filter, quality multiplier, or exit aid while preserving the locked score system.

Do **not** begin external data collection until Yuji explicitly approves exact sources, symbols, timeframe, date range, rate-limit behavior, and storage paths.
