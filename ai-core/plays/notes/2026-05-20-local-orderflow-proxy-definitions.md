# Local orderflow proxy feature definitions — Stage 1

Play: `ai-core/plays/2026-05-20-local-orderflow-proxy-features.md`  
Stage: 1 — local data inventory and feature definitions  
Status: research-only definitions; no generator, network, API, secrets, trading, or container changes performed.

## Scope and boundary

These v0 features are **local OHLCV-derived proxies**, not true orderflow. They cannot observe executed aggressor side, CVD, taker buy/sell volume, open interest, funding, liquidation prints, or order book depth. They are designed only as deterministic, replayable candle-aligned research features for Binance 4h BTC/USDT, ETH/USDT, and SOL/USDT.

Canonical local input directory:

```text
freqtrade/user_data/data/binance
```

A duplicate directory also exists:

```text
YujiProject/freqtrade/user_data/data/binance
```

For the target 4h files, canonical and duplicate copies are byte-identical by file size and SHA-256 prefix, so Stage 2 should read the canonical path unless explicitly told otherwise.

## Available input files

| Pair | Canonical file | Duplicate file | Columns | Rows | UTC date range | Cadence/data quality | SHA-256 prefix |
|---|---|---|---|---:|---|---|---|
| BTC/USDT | `freqtrade/user_data/data/binance/BTC_USDT-4h.feather` | `YujiProject/freqtrade/user_data/data/binance/BTC_USDT-4h.feather` | `date`, `open`, `high`, `low`, `close`, `volume` | 9,353 | 2022-01-01 00:00:00+00:00 → 2026-04-08 16:00:00+00:00 | Monotonic, no duplicate timestamps, all observed diffs 4h | `448dda96dab6a3df` |
| ETH/USDT | `freqtrade/user_data/data/binance/ETH_USDT-4h.feather` | `YujiProject/freqtrade/user_data/data/binance/ETH_USDT-4h.feather` | `date`, `open`, `high`, `low`, `close`, `volume` | 9,353 | 2022-01-01 00:00:00+00:00 → 2026-04-08 16:00:00+00:00 | Monotonic, no duplicate timestamps, all observed diffs 4h | `7d619d98f66c86d1` |
| SOL/USDT | `freqtrade/user_data/data/binance/SOL_USDT-4h.feather` | `YujiProject/freqtrade/user_data/data/binance/SOL_USDT-4h.feather` | `date`, `open`, `high`, `low`, `close`, `volume` | 9,428 | 2022-01-01 00:00:00+00:00 → 2026-04-21 04:00:00+00:00 | Monotonic, no duplicate timestamps, all observed diffs 4h | `7854afc505e1efa2` |

Related local join/context artifacts:

- Market-state labels: `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
  - Key columns include `date`, `exchange`, `pair`, `timeframe`, OHLCV, `state_key`, `trend_vs_range`, `volatility_compression_expansion`, `relative_strength_vs_btc_eth`, `reclaim_breakdown`, `liquidity_sweep_fakeout_proxy`.
- PivotBreakout replay: `ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv`
  - Key columns include `exchange`, `pair`, `timeframe`, `open_date`, `label_timestamp`, allocator decision fields, and trade outcome fields.
- Feature schema: `ai-core/plays/outputs/orderflow/orderflow_feature_schema.json`.

## Standard derived candle fields

For each pair and candle `t`, using only candles with `date <= t`:

```text
range_t = high_t - low_t
safe_range_t = max(range_t, eps)
body_t = abs(close_t - open_t)
upper_wick_t = high_t - max(open_t, close_t)
lower_wick_t = min(open_t, close_t) - low_t
close_location_value_t = ((close_t - low_t) / safe_range_t) * 2 - 1
typical_price_t = (high_t + low_t + close_t) / 3
return_t = close_t / close_{t-1} - 1
```

Use `eps = 1e-12` only to avoid division by zero. If `range_t <= 0`, wick/range-dependent labels should default to neutral/false.

## Default lookbacks and thresholds

These v0 defaults are intentionally simple and deterministic for Stage 2 implementation.

| Parameter | Default | Purpose |
|---|---:|---|
| `volume_lookback` | 120 candles | Rolling 4h volume baseline, about 20 days. |
| `profile_lookback` | 120 candles | Rolling local candle-volume profile. |
| `swing_lookback` | 20 candles | Recent support/resistance/sweep levels, about 3.3 days. |
| `late_climax_lookback` | 20 candles | Recent price extension for late-climax detection. |
| `z_confirm` | `1.5` | High-volume confirmation threshold. |
| `z_extreme` | `2.0` | Volume-climax threshold. |
| `clv_bull` | `0.5` | Close in upper quartile of candle range. |
| `clv_bear` | `-0.5` | Close in lower quartile of candle range. |
| `wick_ratio_min` | `0.45` | Dominant wick threshold as fraction of candle range. |
| `failed_progress_pct` | `0.002` | Failed progress tolerance, 0.20% of reference price. |
| `profile_bin_count` | 48 bins | Approximate volume-at-price grid for rolling profile. |
| `value_area_pct` | `0.70` | Approximate 70% value area around highest-volume bins. |
| `poc_near_pct` | `0.005` | Price is near POC if within 0.50%. |

Warm-up rule: features that need a rolling baseline should still emit rows during warm-up if Stage 2 chooses, but the feature label should be `unknown`/neutral until the minimum lookback is available. Recommended minimums: 30 candles for volume z-score, 30 candles for profile, 20 candles for swing/sweep fields.

## Feature formulas

### 1. `volume_impulse_zscore`

Family: `large_trade_volume_impulse`  
Role: participation/impulse proxy  
Required inputs: `volume`

Use a trailing, no-lookahead rolling baseline excluding the current candle:

```text
vol_mean_t = mean(volume_{t-volume_lookback} ... volume_{t-1})
vol_std_t = std(volume_{t-volume_lookback} ... volume_{t-1}, ddof=0)
volume_impulse_zscore_t = (volume_t - vol_mean_t) / max(vol_std_t, eps)
```

Suggested labels:

```text
impulse_high = volume_impulse_zscore_t >= z_confirm
impulse_extreme = volume_impulse_zscore_t >= z_extreme
impulse_low = volume_impulse_zscore_t <= -1.0
```

Interpretation: high positive values mean the candle traded unusually high volume versus its local trailing 4h baseline. This does not identify large trades or aggressor side.

### 2. `close_location_value`

Family: `large_trade_volume_impulse`  
Role: candle outcome/participation direction proxy  
Required inputs: `high`, `low`, `close`

```text
close_location_value_t = ((close_t - low_t) / max(high_t - low_t, eps)) * 2 - 1
```

Range and labels:

```text
+1.0 = close at high
 0.0 = close mid-range
-1.0 = close at low
bull_close = close_location_value_t >= clv_bull
bear_close = close_location_value_t <= clv_bear
```

Interpretation: high-volume candles closing near the high are treated as bullish participation proxies; high-volume candles closing near the low are bearish participation proxies.

### 3. `profile_acceptance`

Family: `volume_profile`  
Role: breakout/continuation confirmation proxy  
Required inputs: `high`, `low`, `close`, `volume`

Build an approximate rolling candle-volume profile over the previous `profile_lookback` candles plus the current completed candle. Because only 4h OHLCV is available, distribute each candle's volume uniformly across all price bins overlapped by `[low_i, high_i]`.

Profile construction for candle `t`:

```text
window = candles max(0, t-profile_lookback+1) ... t
profile_min = min(low_i in window)
profile_max = max(high_i in window)
bins = profile_bin_count equal-width bins from profile_min to profile_max
for each candle i in window:
  add volume_i / overlapped_bin_count_i to each bin overlapped by [low_i, high_i]
poc_price_t = midpoint of bin with max accumulated volume
value_area_bins_t = highest-volume bins accumulated until >= value_area_pct of total profile volume
value_area_low_t = min lower edge of value_area_bins_t
value_area_high_t = max upper edge of value_area_bins_t
```

Then:

```text
prev_value_area_high = value_area_high_{t-1}
prev_poc = poc_price_{t-1}
profile_acceptance_t = 1 if close_t > prev_value_area_high
                         and close_location_value_t >= clv_bull
                         and volume_impulse_zscore_t >= z_confirm
                       else 0
```

Optional stronger confirmation:

```text
profile_acceptance_strong_t = profile_acceptance_t
                              and close_t > high_{t-1}
                              and distance_to_poc_pct_t > 0
```

Interpretation: price closes above the prior value area on high volume and near the candle high, suggesting local acceptance above the old profile. This is an approximate candle profile, not tick volume-at-price.

### 4. `profile_rejection`

Family: `volume_profile`  
Role: fakeout/rejection filter proxy  
Required inputs: `high`, `low`, `close`, `volume`

Using the prior rolling profile from `t-1`:

```text
upside_profile_rejection_t = 1 if high_t > value_area_high_{t-1}
                                and close_t <= value_area_high_{t-1}
                                and close_location_value_t <= 0
                                and volume_impulse_zscore_t >= z_confirm
                              else 0

downside_profile_rejection_t = 1 if low_t < value_area_low_{t-1}
                                  and close_t >= value_area_low_{t-1}
                                  and close_location_value_t >= 0
                                  and volume_impulse_zscore_t >= z_confirm
                                else 0
```

Store the main `profile_rejection` value as:

```text
profile_rejection_t = 1 if upside_profile_rejection_t or downside_profile_rejection_t else 0
feature_direction = bearish for upside rejection, bullish for downside rejection, neutral otherwise
```

Interpretation: price probes outside prior value but fails to close/hold there on elevated volume.

### 5. `distance_to_poc_pct`

Family: `volume_profile`  
Role: context/risk location proxy  
Required inputs: rolling approximate profile, `close`

Use the current rolling POC after the completed candle `t`:

```text
distance_to_poc_pct_t = (close_t - poc_price_t) / close_t
abs_distance_to_poc_pct_t = abs(distance_to_poc_pct_t)
```

Suggested labels:

```text
above_poc = distance_to_poc_pct_t > poc_near_pct
near_poc = abs_distance_to_poc_pct_t <= poc_near_pct
below_poc = distance_to_poc_pct_t < -poc_near_pct
```

Interpretation: positive means price is above the local POC; negative means below. Large absolute distance can mean extension away from accepted price.

### 6. `value_area_position`

Family: `volume_profile`  
Role: context/acceptance-location proxy  
Required inputs: rolling approximate profile, `close`

Use the current rolling value area after the completed candle `t`:

```text
if close_t < value_area_low_t:
  value_area_position_t = -1
  label = below_value
elif close_t > value_area_high_t:
  value_area_position_t = 1
  label = above_value
else:
  value_area_position_t = (close_t - value_area_low_t) / max(value_area_high_t - value_area_low_t, eps)
  label = inside_value
```

For schema numeric consistency, emit `feature_value = value_area_position_t`. For inside-value rows, values are `0..1`; outside rows use `-1` or `1`.

Interpretation: breakout systems generally prefer clean acceptance above value; chop/reversion risk is higher near/inside value unless the strategy explicitly wants mean reversion.

### 7. `absorption_support_proxy`

Family: `absorption`  
Role: bullish support/reclaim proxy  
Required inputs: OHLCV, rolling swing low, CLV, volume z-score

Define the prior support reference without current-candle lookahead:

```text
support_ref_t = min(low_{t-swing_lookback} ... low_{t-1})
failed_breakdown_t = low_t < support_ref_t
reclaimed_support_t = close_t >= support_ref_t * (1 - failed_progress_pct)
lower_wick_ratio_t = lower_wick_t / safe_range_t
```

Then:

```text
absorption_support_proxy_t = 1 if failed_breakdown_t
                                and reclaimed_support_t
                                and lower_wick_ratio_t >= wick_ratio_min
                                and close_location_value_t >= 0
                                and volume_impulse_zscore_t >= z_confirm
                              else 0
```

Stronger bullish support absorption proxy:

```text
absorption_support_strong_t = absorption_support_proxy_t
                              and close_location_value_t >= clv_bull
                              and volume_impulse_zscore_t >= z_extreme
```

Interpretation: a downside probe into/through local support is rejected and closes back in range on elevated volume. True absorption requires delta/order book data; this is only price/volume behavior.

### 8. `absorption_resistance_proxy`

Family: `absorption`  
Role: bearish resistance/fakeout proxy  
Required inputs: OHLCV, rolling swing high, CLV, volume z-score

Define the prior resistance reference without current-candle lookahead:

```text
resistance_ref_t = max(high_{t-swing_lookback} ... high_{t-1})
failed_breakout_t = high_t > resistance_ref_t
rejected_resistance_t = close_t <= resistance_ref_t * (1 + failed_progress_pct)
upper_wick_ratio_t = upper_wick_t / safe_range_t
```

Then:

```text
absorption_resistance_proxy_t = 1 if failed_breakout_t
                                   and rejected_resistance_t
                                   and upper_wick_ratio_t >= wick_ratio_min
                                   and close_location_value_t <= 0
                                   and volume_impulse_zscore_t >= z_confirm
                                 else 0
```

Stronger bearish resistance absorption proxy:

```text
absorption_resistance_strong_t = absorption_resistance_proxy_t
                                 and close_location_value_t <= clv_bear
                                 and volume_impulse_zscore_t >= z_extreme
```

Interpretation: an upside probe through local resistance fails and closes back below/near resistance on elevated volume.

### 9. `sweep_reclaim_volume_confirmed`

Family: `local_proxy` or `liquidation` with explicit proxy notes  
Role: reclaim confirmation/filter proxy  
Required inputs: either local sweep geometry or market-state `liquidity_sweep_fakeout_proxy`, plus CLV and volume z-score

Preferred v0 uses the existing market-state sweep label when joined; if absent, derive the same geometry locally from rolling swing highs/lows.

Existing-label formula:

```text
sweep_reclaim_volume_confirmed_t = 1 if liquidity_sweep_fakeout_proxy_t == "downside_sweep_reclaim"
                                      and close_location_value_t >= clv_bull
                                      and volume_impulse_zscore_t >= z_confirm
                                    else 0
```

Local fallback formula:

```text
downside_sweep_reclaim_local_t = low_t < support_ref_t
                                 and close_t >= support_ref_t
                                 and close_location_value_t >= clv_bull

sweep_reclaim_volume_confirmed_t = 1 if downside_sweep_reclaim_local_t
                                      and volume_impulse_zscore_t >= z_confirm
                                    else 0
```

Optional bearish companion for rejection filtering, not part of the requested output name:

```text
upside_sweep_reject_volume_confirmed_t = 1 if liquidity_sweep_fakeout_proxy_t == "upside_sweep_reject"
                                           and close_location_value_t <= clv_bear
                                           and volume_impulse_zscore_t >= z_confirm
                                         else 0
```

Interpretation: downside liquidity sweep/reclaim is more credible when the reclaim candle closes strongly and volume is elevated. This is not a liquidation or stop-run proof.

### 10. `late_volume_climax_proxy`

Family: `large_trade_volume_impulse`  
Role: exhaustion/risk filter proxy  
Required inputs: OHLCV, volume z-score, price extension

Compute recent extension references excluding current candle:

```text
prior_high_20_t = max(high_{t-late_climax_lookback} ... high_{t-1})
prior_low_20_t = min(low_{t-late_climax_lookback} ... low_{t-1})
ret_20_t = close_t / close_{t-late_climax_lookback} - 1
```

Bullish late-climax risk:

```text
late_bull_climax_t = 1 if high_t >= prior_high_20_t
                        and ret_20_t > 0
                        and volume_impulse_zscore_t >= z_extreme
                        and close_location_value_t <= 0
                      else 0
```

Bearish late-climax / sell-climax candidate:

```text
late_bear_climax_t = 1 if low_t <= prior_low_20_t
                        and ret_20_t < 0
                        and volume_impulse_zscore_t >= z_extreme
                        and close_location_value_t >= 0
                      else 0
```

Store requested `late_volume_climax_proxy` as:

```text
late_volume_climax_proxy_t = 1 if late_bull_climax_t or late_bear_climax_t else 0
feature_direction = bearish/risk_off for late_bull_climax_t
feature_direction = bullish/reset for late_bear_climax_t
```

Interpretation: unusually high volume after a recent extension, with a poor close in the extension direction, can mark exhaustion/fakeout risk. This should be treated as a filter/diagnostic, not a standalone signal.

## Output grain and join keys

Recommended Stage 2 output grain follows the schema:

```text
one row per exchange + venue_type + pair + timeframe + candle_open_ts + feature_family + feature_name + source_type + source_dataset
```

Core join keys:

```text
exchange = "binance"
pair = "BTC/USDT" | "ETH/USDT" | "SOL/USDT"
timeframe = "4h"
candle_open_ts = source OHLCV `date` normalized to ISO-8601 UTC
```

Join to market-state labels:

```text
features.exchange = market_state.exchange
features.pair = market_state.pair
features.timeframe = market_state.timeframe
features.candle_open_ts = market_state.date
```

Join to PivotBreakout replay trades:

```text
features.exchange = replay.exchange
features.pair = replay.pair
features.timeframe = replay.timeframe
features.candle_open_ts = replay.label_timestamp
```

Fallback if `label_timestamp` is unavailable:

```text
floor replay.open_date to the 4h candle open in UTC, then join to features.candle_open_ts
```

Do not join on `pair_original` for replay because some artifacts can include normalized pair variants. Use replay `pair` after normalization.

## Recommended schema fields for these local proxies

For all v0 local features:

```text
schema_version = "v0.1-research"
exchange = "binance"
venue_type = "derived_local"
timeframe = "4h"
source_type = "derived_local_proxy"
source_dataset = "freqtrade/user_data/data/binance"
source_grain = "ohlcv"
source_confidence = "proxy_only"
data_access_status = "build_now_local"
notes includes "Local OHLCV proxy; not true orderflow."
```

Feature-family mapping:

| Feature | `feature_family` | Primary role | Typical direction/label |
|---|---|---|---|
| `volume_impulse_zscore` | `large_trade_volume_impulse` | confirmation/context | `neutral` + `impulse` unless combined with CLV |
| `close_location_value` | `large_trade_volume_impulse` | direction/context | bullish/bearish/neutral by CLV threshold |
| `profile_acceptance` | `volume_profile` | confirmation | bullish + `acceptance` |
| `profile_rejection` | `volume_profile` | filter | bearish for upside rejection, bullish for downside rejection |
| `distance_to_poc_pct` | `volume_profile` | context | neutral |
| `value_area_position` | `volume_profile` | context | neutral/acceptance |
| `absorption_support_proxy` | `absorption` | confirmation | bullish + `absorbed`/`support` |
| `absorption_resistance_proxy` | `absorption` | filter | bearish + `absorbed`/`resistance` |
| `sweep_reclaim_volume_confirmed` | `local_proxy` | confirmation | bullish + `confirming` |
| `late_volume_climax_proxy` | `large_trade_volume_impulse` | filter/exit aid | risk-off/exhausted or reset/exhausted |

## Caveats

- These features are derived from 4h candles only. They are coarser and less informative than tick/trade/L2 orderflow.
- Approximate volume profile distributes candle volume uniformly across candle ranges; it is not true volume-at-price.
- Volume z-scores can be distorted by exchange regime changes, data gaps, listing effects, or volatility regime shifts.
- Sweep/reclaim and absorption proxies infer behavior from wick/close/volume patterns; they do not prove stops, liquidations, passive absorption, or aggressive flow.
- The features are research-only and must not alter live/paper behavior or active bot configs.
- `data/primitive_scores.csv` and the locked `final_score` remain the promotion/ranking authority; local orderflow proxies are only a confirmation/filter/attribution layer for replay experiments.
