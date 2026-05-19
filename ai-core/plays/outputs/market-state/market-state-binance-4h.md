# Market-state report

- Data dir: `freqtrade/user_data/data`
- Exchange: `binance`
- Timeframe: `4h`
- Candle rows labelled: 28,134
- Pairs: BTC/USDT, ETH/USDT, SOL/USDT
- CSV: `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
- Source: local OHLCV feather files only; no network/config/env reads.

## Latest label per pair

| Pair | Last candle | Trend/range | Volatility | Relative strength | Reclaim/breakdown | Sweep/fakeout proxy |
|---|---:|---|---|---|---|---|
| BTC/USDT | 2026-04-08 16:00:00+00:00 | range | expansion | underperform | none | none |
| ETH/USDT | 2026-04-08 16:00:00+00:00 | trend_up | expansion | outperform | none | none |
| SOL/USDT | 2026-04-21 04:00:00+00:00 | range | normal_vol | unknown | ema50_reclaim | none |

## Label counts

### trend_vs_range

| Label | Rows |
|---|---:|
| range | 6,346 |
| trend_down | 11,898 |
| trend_up | 9,812 |
| unknown | 78 |

### volatility_compression_expansion

| Label | Rows |
|---|---:|
| compression | 5,326 |
| expansion | 5,818 |
| high_vol | 1,573 |
| normal_vol | 15,273 |
| unknown | 144 |

### relative_strength_vs_btc_eth

| Label | Rows |
|---|---:|
| inline | 7,631 |
| outperform | 4,637 |
| strong_outperform | 5,024 |
| strong_underperform | 5,566 |
| underperform | 5,141 |
| unknown | 135 |

### reclaim_breakdown

| Label | Rows |
|---|---:|
| ema50_breakdown | 918 |
| ema50_reclaim | 959 |
| none | 23,059 |
| range_high_breakout | 999 |
| range_low_breakdown | 878 |
| range_low_reclaim | 1,321 |

### liquidity_sweep_fakeout_proxy

| Label | Rows |
|---|---:|
| downside_sweep_breakdown | 1,181 |
| downside_sweep_reclaim | 1,321 |
| none | 22,779 |
| upside_breakout | 1,405 |
| upside_sweep_reject | 1,448 |

## Notes

- `state_key` concatenates the five categorical labels and is intended for later backtest/trade grouping, not promotion.
- Relative strength is rolling 20-candle return spread vs BTC for non-BTC pairs; BTC uses ETH as the comparison anchor.
- Liquidity sweep/fakeout is an OHLCV proxy using rolling 20-candle high/low breaches and candle close location; it is not order-book liquidity.
