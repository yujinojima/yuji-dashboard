# Local orderflow proxy generation — Stage 3

Play: `ai-core/plays/2026-05-20-local-orderflow-proxy-features.md`  
Stage: 3 — generate Binance 4h proxy feature dataset  
Status: complete; research-only local OHLCV proxy generation.

## Safety boundary

No network/API/secrets/trading/container changes were performed. This stage only read local Freqtrade OHLCV and market-state CSV files and wrote local research artifacts.

These outputs are **local OHLCV-derived proxies, not true orderflow**. They do not observe executed aggressor side, CVD, taker buy/sell imbalance, open interest, funding, liquidation prints, or order book depth.

## Command run

```bash
python3 ai-core/tradepractice/tools/local_orderflow_proxy_features.py \
  --input-dir freqtrade/user_data/data/binance \
  --exchange binance \
  --timeframe 4h \
  --output ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv \
  --stdout-format summary
```

Generator summary:

```text
local_orderflow_proxy_features complete
output=ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv
rows=281340 features_per_candle=10
market_state_csv=ai-core/plays/outputs/market-state/market-state-binance-4h.csv
BTC/USDT: candles=9353 feature_rows=93530 range=2022-01-01T00:00:00Z->2026-04-08T16:00:00Z source=freqtrade/user_data/data/binance/BTC_USDT-4h.feather
ETH/USDT: candles=9353 feature_rows=93530 range=2022-01-01T00:00:00Z->2026-04-08T16:00:00Z source=freqtrade/user_data/data/binance/ETH_USDT-4h.feather
SOL/USDT: candles=9428 feature_rows=94280 range=2022-01-01T00:00:00Z->2026-04-21T04:00:00Z source=freqtrade/user_data/data/binance/SOL_USDT-4h.feather
boundary=offline research-only local OHLCV proxies; not true orderflow
```

## Output artifact

```text
ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv
```

- File size: 216,474,027 bytes
- Rows: 281,340
- Columns: 47
- Grain: one row per `exchange + pair + timeframe + candle_open_ts + feature_name`
- Features per candle: 10

## Pair coverage and date ranges

| Pair | Candle count | Feature rows | UTC date range |
|---|---:|---:|---|
| BTC/USDT | 9,353 | 93,530 | 2022-01-01T00:00:00Z → 2026-04-08T16:00:00Z |
| ETH/USDT | 9,353 | 93,530 | 2022-01-01T00:00:00Z → 2026-04-08T16:00:00Z |
| SOL/USDT | 9,428 | 94,280 | 2022-01-01T00:00:00Z → 2026-04-21T04:00:00Z |

All rows use:

```text
exchange = binance
timeframe = 4h
source_type = derived_local_proxy
source_grain = ohlcv
source_confidence = proxy_only
data_access_status = build_now_local
```

## Expected feature validation

Expected v0 feature names were all present, with no unexpected names:

```text
absorption_resistance_proxy
absorption_support_proxy
close_location_value
distance_to_poc_pct
late_volume_climax_proxy
profile_acceptance
profile_rejection
sweep_reclaim_volume_confirmed
value_area_position
volume_impulse_zscore
```

Per-pair row counts by feature:

| Pair | Each feature row count |
|---|---:|
| BTC/USDT | 9,353 |
| ETH/USDT | 9,353 |
| SOL/USDT | 9,428 |

## Join-key validation

Required join keys are present and non-null:

| Join key | Null count |
|---|---:|
| `exchange` | 0 |
| `pair` | 0 |
| `timeframe` | 0 |
| `candle_open_ts` | 0 |

Duplicate rows by `exchange + pair + timeframe + candle_open_ts + feature_name`: `0`.

Join to market-state labels:

```text
features.exchange = market_state.exchange
features.pair = market_state.pair
features.timeframe = market_state.timeframe
features.candle_open_ts = market_state.date
```

Future Stage 4 join to PivotBreakout replay:

```text
features.exchange = replay.exchange
features.pair = replay.pair
features.timeframe = replay.timeframe
features.candle_open_ts = replay.label_timestamp
```

## Missing values

Missing `feature_value` counts by feature:

| Feature | Missing values | Reason |
|---|---:|---|
| `absorption_resistance_proxy` | 0 | Boolean proxy emits 0/1 after warm-up fallback. |
| `absorption_support_proxy` | 0 | Boolean proxy emits 0/1 after warm-up fallback. |
| `close_location_value` | 0 | Direct candle formula available for all rows. |
| `distance_to_poc_pct` | 87 | Warm-up rows before minimum profile lookback. |
| `late_volume_climax_proxy` | 0 | Boolean proxy emits 0/1 after warm-up fallback. |
| `profile_acceptance` | 0 | Boolean proxy emits 0/1; warm-up is neutral/0. |
| `profile_rejection` | 0 | Boolean proxy emits 0/1; warm-up is neutral/0. |
| `sweep_reclaim_volume_confirmed` | 0 | Boolean proxy emits 0/1; warm-up is neutral/0. |
| `value_area_position` | 87 | Warm-up rows before minimum profile lookback. |
| `volume_impulse_zscore` | 90 | Warm-up rows before minimum volume lookback. |

The warm-up missing counts match the expected three-pair effect from minimum lookbacks: `30` volume warm-up rows per pair and `29` profile warm-up rows per pair.

## Feature distributions

### Label distribution

| Feature | Label | Rows |
|---|---|---:|
| `absorption_resistance_proxy` | absorbed | 138 |
| `absorption_resistance_proxy` | neutral | 27,996 |
| `absorption_support_proxy` | absorbed | 179 |
| `absorption_support_proxy` | neutral | 27,955 |
| `close_location_value` | confirming | 13,262 |
| `close_location_value` | neutral | 14,872 |
| `distance_to_poc_pct` | acceptance | 12,601 |
| `distance_to_poc_pct` | neutral | 2,693 |
| `distance_to_poc_pct` | support | 12,753 |
| `distance_to_poc_pct` | unknown | 87 |
| `late_volume_climax_proxy` | exhausted | 334 |
| `late_volume_climax_proxy` | neutral | 27,800 |
| `profile_acceptance` | acceptance | 285 |
| `profile_acceptance` | neutral | 27,849 |
| `profile_rejection` | neutral | 27,888 |
| `profile_rejection` | rejection | 246 |
| `sweep_reclaim_volume_confirmed` | confirming | 106 |
| `sweep_reclaim_volume_confirmed` | neutral | 28,028 |
| `value_area_position` | acceptance | 3,892 |
| `value_area_position` | neutral | 20,319 |
| `value_area_position` | support | 3,836 |
| `value_area_position` | unknown | 87 |
| `volume_impulse_zscore` | impulse | 2,391 |
| `volume_impulse_zscore` | neutral | 25,653 |
| `volume_impulse_zscore` | unknown | 90 |

### Direction distribution

| Feature | Direction | Rows |
|---|---|---:|
| `absorption_resistance_proxy` | bearish | 138 |
| `absorption_resistance_proxy` | neutral | 27,996 |
| `absorption_support_proxy` | bullish | 179 |
| `absorption_support_proxy` | neutral | 27,955 |
| `close_location_value` | bearish | 6,085 |
| `close_location_value` | bullish | 7,177 |
| `close_location_value` | neutral | 14,872 |
| `distance_to_poc_pct` | neutral | 28,047 |
| `distance_to_poc_pct` | unknown | 87 |
| `late_volume_climax_proxy` | bullish | 188 |
| `late_volume_climax_proxy` | neutral | 27,800 |
| `late_volume_climax_proxy` | risk_off | 146 |
| `profile_acceptance` | bullish | 285 |
| `profile_acceptance` | neutral | 27,849 |
| `profile_rejection` | bearish | 118 |
| `profile_rejection` | bullish | 128 |
| `profile_rejection` | neutral | 27,888 |
| `sweep_reclaim_volume_confirmed` | bullish | 106 |
| `sweep_reclaim_volume_confirmed` | neutral | 28,028 |
| `value_area_position` | neutral | 28,047 |
| `value_area_position` | unknown | 87 |
| `volume_impulse_zscore` | neutral | 28,044 |
| `volume_impulse_zscore` | unknown | 90 |

### Boolean proxy positive counts

| Feature | Positive rows | Total feature rows |
|---|---:|---:|
| `profile_acceptance` | 285 | 28,134 |
| `profile_rejection` | 246 | 28,134 |
| `absorption_support_proxy` | 179 | 28,134 |
| `absorption_resistance_proxy` | 138 | 28,134 |
| `sweep_reclaim_volume_confirmed` | 106 | 28,134 |
| `late_volume_climax_proxy` | 334 | 28,134 |

## Caveats

- These are candle-derived proxies only; they must not be described as true orderflow.
- The volume profile approximation uses 4h candle ranges and uniformly distributes volume across overlapped bins. It is not tick-level volume-at-price.
- Boolean proxy warm-up rows emit neutral/0 where rolling references are unavailable; numeric rolling-profile and z-score fields emit missing during warm-up.
- Market-state labels were joined for context and existing sweep labels, but the generated dataset remains research-only.
- The dataset is suitable for Stage 4 offline replay joins; it does not authorize allocator changes, paper/live trading, API collection, paid data, or container operations.
