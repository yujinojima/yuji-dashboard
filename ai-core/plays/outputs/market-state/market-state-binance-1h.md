# Market-state report

- Data dir: `freqtrade/user_data/data`
- Exchange: `binance`
- Timeframe: `1h`
- Candle rows labelled: 121,289
- Pairs: BTC/USDT, ETH/USDT, SOL/USDT
- CSV: `ai-core/plays/outputs/market-state/market-state-binance-1h.csv`
- Source: local OHLCV feather files only; no network/config/env reads.

## Latest label per pair

| Pair | Last candle | Trend/range | Volatility | Relative strength | Reclaim/breakdown | Sweep/fakeout proxy |
|---|---:|---|---|---|---|---|
| BTC/USDT | 2026-04-09 10:00:00+00:00 | range | normal_vol | inline | none | none |
| ETH/USDT | 2026-04-09 10:00:00+00:00 | trend_up | normal_vol | inline | none | none |
| SOL/USDT | 2026-04-21 10:00:00+00:00 | trend_up | compression | unknown | none | none |

## Label counts

### trend_vs_range

| Label | Rows |
|---|---:|
| range | 29,523 |
| trend_down | 43,335 |
| trend_up | 48,245 |
| unknown | 186 |

### volatility_compression_expansion

| Label | Rows |
|---|---:|
| compression | 24,735 |
| expansion | 25,610 |
| high_vol | 6,609 |
| normal_vol | 64,191 |
| unknown | 144 |

### relative_strength_vs_btc_eth

| Label | Rows |
|---|---:|
| inline | 61,660 |
| outperform | 21,503 |
| strong_outperform | 7,838 |
| strong_underperform | 7,691 |
| underperform | 22,249 |
| unknown | 348 |

### reclaim_breakdown

| Label | Rows |
|---|---:|
| ema50_breakdown | 4,040 |
| ema50_reclaim | 4,224 |
| none | 100,047 |
| range_high_breakout | 4,126 |
| range_low_breakdown | 3,479 |
| range_low_reclaim | 5,373 |

### liquidity_sweep_fakeout_proxy

| Label | Rows |
|---|---:|
| downside_sweep_breakdown | 4,558 |
| downside_sweep_reclaim | 5,373 |
| none | 99,473 |
| upside_breakout | 5,727 |
| upside_sweep_reject | 6,158 |

## Notes

- `state_key` concatenates the five categorical labels and is intended for later backtest/trade grouping, not promotion.
- Relative strength is rolling 20-candle return spread vs BTC for non-BTC pairs; BTC uses ETH as the comparison anchor.
- Liquidity sweep/fakeout is an OHLCV proxy using rolling 20-candle high/low breaches and candle close location; it is not order-book liquidity.
