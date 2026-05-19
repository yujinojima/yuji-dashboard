# Freqtrade data freshness report

- Report date: 2026-05-19
- Scope: local Freqtrade OHLCV feather files only; no network access and no config/env/secret reads.
- Canonical data dir: `/home/yuji/Desktop/YujiProject/freqtrade/user_data/data`
- Duplicate/suspect data dir: `/home/yuji/Desktop/YujiProject/YujiProject/freqtrade/user_data/data`
- Determinism: files are sorted by relative path; timestamps are normalized to UTC; report date is fixed to the play date.

## Dataset reconciliation

| Directory | Exists | Feather files | OHLCV files | Total size | Latest file mtime ns |
|---|---|---|---|---|---|
| canonical | True | 76 | 65 | 197.9 MiB | 1777071709616465300 |
| duplicate/suspect | True | 76 | 65 | 197.9 MiB | 1777071709616465300 |

- Overlapping feather files: 76
- Byte-identical overlapping files: 76
- Divergent overlapping files: 0
- Unique canonical files: 0
- Unique duplicate/suspect files: 0
- Newer/larger assessment: `tie`.

### Divergent overlapping files

- None detected by SHA-256 comparison.

### Unique canonical files

- None.

### Unique duplicate/suspect files

- None.

### Existing 4-year Binance history usability

- Configured Binance `4h` files usable for backtesting without redownloading full history: 3/3.
- Usable files: `binance/BTC_USDT-4h.feather`, `binance/ETH_USDT-4h.feather`, `binance/SOL_USDT-4h.feather`
- Conclusion: existing 4-year Binance `4h` history is usable for `BTC/USDT`, `ETH/USDT`, and `SOL/USDT`; only a stale-tail refresh is recommended before Stage 5 execution review.

## Canonical OHLCV freshness

| Exchange | Pair | Timeframe | First candle | Last candle | Candles | Gap count | Max gap | Warning | File |
|---|---|---|---|---|---|---|---|---|---|
| binance | ADA/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/ADA_USDT-15m.feather` |
| binance | ADA/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/ADA_USDT-1h.feather` |
| binance | ADA/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/ADA_USDT-4h.feather` |
| binance | AVAX/USDT | 15m | 2020-09-22 06:30 UTC | 2025-04-04 23:00 UTC | 158853 | 10 | 0 days 04:45:00 | 10_gap(s) | `binance/AVAX_USDT-15m.feather` |
| binance | AVAX/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/AVAX_USDT-1h.feather` |
| binance | AVAX/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/AVAX_USDT-4h.feather` |
| binance | BNB/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/BNB_USDT-15m.feather` |
| binance | BNB/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-14 08:00 UTC | 9387 | 0 | 0 days 04:00:00 | ok | `binance/BNB_USDT-4h.feather` |
| binance | BTC/USDT | 15m | 2020-02-01 00:00 UTC | 2026-04-09 14:45 UTC | 216771 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/BTC_USDT-15m.feather` |
| binance | BTC/USDT | 1d | 2026-01-10 00:00 UTC | 2026-04-08 00:00 UTC | 89 | 0 | 1 days 00:00:00 | ok | `binance/BTC_USDT-1d.feather` |
| binance | BTC/USDT | 1h | 2020-01-01 00:00 UTC | 2026-04-09 10:00 UTC | 54939 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/BTC_USDT-1h.feather` |
| binance | BTC/USDT | 1m | 2026-01-10 00:00 UTC | 2026-04-09 15:45 UTC | 129106 | 0 | 0 days 00:01:00 | ok | `binance/BTC_USDT-1m.feather` |
| binance | BTC/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | 0 days 04:00:00 | ok | `binance/BTC_USDT-4h.feather` |
| binance | BTC/USDT | 5m | 2026-01-10 00:00 UTC | 2026-04-09 15:40 UTC | 25821 | 0 | 0 days 00:05:00 | ok | `binance/BTC_USDT-5m.feather` |
| binance | DOGE/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/DOGE_USDT-15m.feather` |
| binance | DOGE/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/DOGE_USDT-1h.feather` |
| binance | DOGE/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/DOGE_USDT-4h.feather` |
| binance | ETH/USDT | 15m | 2020-02-01 00:00 UTC | 2026-04-09 14:45 UTC | 216771 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/ETH_USDT-15m.feather` |
| binance | ETH/USDT | 1d | 2026-01-10 00:00 UTC | 2026-04-08 00:00 UTC | 89 | 0 | 1 days 00:00:00 | ok | `binance/ETH_USDT-1d.feather` |
| binance | ETH/USDT | 1h | 2020-01-01 00:00 UTC | 2026-04-09 10:00 UTC | 54939 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/ETH_USDT-1h.feather` |
| binance | ETH/USDT | 1m | 2026-01-10 00:00 UTC | 2026-04-09 15:45 UTC | 129106 | 0 | 0 days 00:01:00 | ok | `binance/ETH_USDT-1m.feather` |
| binance | ETH/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | 0 days 04:00:00 | ok | `binance/ETH_USDT-4h.feather` |
| binance | ETH/USDT | 5m | 2026-01-10 00:00 UTC | 2026-04-09 15:40 UTC | 25821 | 0 | 0 days 00:05:00 | ok | `binance/ETH_USDT-5m.feather` |
| binance | LINK/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/LINK_USDT-15m.feather` |
| binance | LINK/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/LINK_USDT-1h.feather` |
| binance | LINK/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/LINK_USDT-4h.feather` |
| binance | SOL/USDT | 15m | 2020-08-11 06:00 UTC | 2025-04-04 23:00 UTC | 162887 | 10 | 0 days 04:45:00 | 10_gap(s) | `binance/SOL_USDT-15m.feather` |
| binance | SOL/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/SOL_USDT-1h.feather` |
| binance | SOL/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 9428 | 0 | 0 days 04:00:00 | ok | `binance/SOL_USDT-4h.feather` |
| binance | XRP/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/XRP_USDT-15m.feather` |
| binance | XRP/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/XRP_USDT-1h.feather` |
| binance | XRP/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/XRP_USDT-4h.feather` |
| kraken | ADA/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2946 | 0 | 0 days 00:15:00 | ok | `kraken/ADA_USD-15m.feather` |
| kraken | ADA/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/ADA_USD-1h.feather` |
| kraken | ADA/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/ADA_USD-4h.feather` |
| kraken | AVAX/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2941 | 5 | 0 days 00:30:00 | 5_gap(s) | `kraken/AVAX_USD-15m.feather` |
| kraken | AVAX/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/AVAX_USD-1h.feather` |
| kraken | AVAX/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/AVAX_USD-4h.feather` |
| kraken | BTC/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 2901 | 38 | 0 days 00:45:00 | 38_gap(s) | `kraken/BTC_AUD-15m.feather` |
| kraken | BTC/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | 0 days 01:00:00 | ok | `kraken/BTC_AUD-1h.feather` |
| kraken | BTC/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/BTC_AUD-4h.feather` |
| kraken | BTC/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:30 UTC | 2943 | 0 | 0 days 00:15:00 | ok | `kraken/BTC_USD-15m.feather` |
| kraken | BTC/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | 0 days 01:00:00 | ok | `kraken/BTC_USD-1h.feather` |
| kraken | BTC/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/BTC_USD-4h.feather` |
| kraken | DOGE/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2946 | 0 | 0 days 00:15:00 | ok | `kraken/DOGE_USD-15m.feather` |
| kraken | DOGE/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/DOGE_USD-1h.feather` |
| kraken | DOGE/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/DOGE_USD-4h.feather` |
| kraken | ETH/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 14:45 UTC | 2727 | 168 | 0 days 01:15:00 | 168_gap(s) | `kraken/ETH_AUD-15m.feather` |
| kraken | ETH/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 14:00 UTC | 734 | 1 | 0 days 02:00:00 | 1_gap(s) | `kraken/ETH_AUD-1h.feather` |
| kraken | ETH/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/ETH_AUD-4h.feather` |
| kraken | ETH/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:45 UTC | 2944 | 0 | 0 days 00:15:00 | ok | `kraken/ETH_USD-15m.feather` |
| kraken | ETH/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | 0 days 01:00:00 | ok | `kraken/ETH_USD-1h.feather` |
| kraken | ETH/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/ETH_USD-4h.feather` |
| kraken | LINK/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:30 UTC | 2947 | 0 | 0 days 00:15:00 | ok | `kraken/LINK_USD-15m.feather` |
| kraken | LINK/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/LINK_USD-1h.feather` |
| kraken | LINK/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/LINK_USD-4h.feather` |
| kraken | SOL/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 2781 | 131 | 0 days 01:15:00 | 131_gap(s) | `kraken/SOL_AUD-15m.feather` |
| kraken | SOL/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | 0 days 01:00:00 | ok | `kraken/SOL_AUD-1h.feather` |
| kraken | SOL/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/SOL_AUD-4h.feather` |
| kraken | SOL/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 2945 | 0 | 0 days 00:15:00 | ok | `kraken/SOL_USD-15m.feather` |
| kraken | SOL/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/SOL_USD-1h.feather` |
| kraken | SOL/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/SOL_USD-4h.feather` |
| kraken | XRP/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 2945 | 0 | 0 days 00:15:00 | ok | `kraken/XRP_USD-15m.feather` |
| kraken | XRP/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/XRP_USD-1h.feather` |
| kraken | XRP/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/XRP_USD-4h.feather` |

## Duplicate/suspect OHLCV freshness

| Exchange | Pair | Timeframe | First candle | Last candle | Candles | Gap count | Max gap | Warning | File |
|---|---|---|---|---|---|---|---|---|---|
| binance | ADA/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/ADA_USDT-15m.feather` |
| binance | ADA/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/ADA_USDT-1h.feather` |
| binance | ADA/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/ADA_USDT-4h.feather` |
| binance | AVAX/USDT | 15m | 2020-09-22 06:30 UTC | 2025-04-04 23:00 UTC | 158853 | 10 | 0 days 04:45:00 | 10_gap(s) | `binance/AVAX_USDT-15m.feather` |
| binance | AVAX/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/AVAX_USDT-1h.feather` |
| binance | AVAX/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/AVAX_USDT-4h.feather` |
| binance | BNB/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/BNB_USDT-15m.feather` |
| binance | BNB/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-14 08:00 UTC | 9387 | 0 | 0 days 04:00:00 | ok | `binance/BNB_USDT-4h.feather` |
| binance | BTC/USDT | 15m | 2020-02-01 00:00 UTC | 2026-04-09 14:45 UTC | 216771 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/BTC_USDT-15m.feather` |
| binance | BTC/USDT | 1d | 2026-01-10 00:00 UTC | 2026-04-08 00:00 UTC | 89 | 0 | 1 days 00:00:00 | ok | `binance/BTC_USDT-1d.feather` |
| binance | BTC/USDT | 1h | 2020-01-01 00:00 UTC | 2026-04-09 10:00 UTC | 54939 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/BTC_USDT-1h.feather` |
| binance | BTC/USDT | 1m | 2026-01-10 00:00 UTC | 2026-04-09 15:45 UTC | 129106 | 0 | 0 days 00:01:00 | ok | `binance/BTC_USDT-1m.feather` |
| binance | BTC/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | 0 days 04:00:00 | ok | `binance/BTC_USDT-4h.feather` |
| binance | BTC/USDT | 5m | 2026-01-10 00:00 UTC | 2026-04-09 15:40 UTC | 25821 | 0 | 0 days 00:05:00 | ok | `binance/BTC_USDT-5m.feather` |
| binance | DOGE/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/DOGE_USDT-15m.feather` |
| binance | DOGE/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/DOGE_USDT-1h.feather` |
| binance | DOGE/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/DOGE_USDT-4h.feather` |
| binance | ETH/USDT | 15m | 2020-02-01 00:00 UTC | 2026-04-09 14:45 UTC | 216771 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/ETH_USDT-15m.feather` |
| binance | ETH/USDT | 1d | 2026-01-10 00:00 UTC | 2026-04-08 00:00 UTC | 89 | 0 | 1 days 00:00:00 | ok | `binance/ETH_USDT-1d.feather` |
| binance | ETH/USDT | 1h | 2020-01-01 00:00 UTC | 2026-04-09 10:00 UTC | 54939 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/ETH_USDT-1h.feather` |
| binance | ETH/USDT | 1m | 2026-01-10 00:00 UTC | 2026-04-09 15:45 UTC | 129106 | 0 | 0 days 00:01:00 | ok | `binance/ETH_USDT-1m.feather` |
| binance | ETH/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | 0 days 04:00:00 | ok | `binance/ETH_USDT-4h.feather` |
| binance | ETH/USDT | 5m | 2026-01-10 00:00 UTC | 2026-04-09 15:40 UTC | 25821 | 0 | 0 days 00:05:00 | ok | `binance/ETH_USDT-5m.feather` |
| binance | LINK/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/LINK_USDT-15m.feather` |
| binance | LINK/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/LINK_USDT-1h.feather` |
| binance | LINK/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/LINK_USDT-4h.feather` |
| binance | SOL/USDT | 15m | 2020-08-11 06:00 UTC | 2025-04-04 23:00 UTC | 162887 | 10 | 0 days 04:45:00 | 10_gap(s) | `binance/SOL_USDT-15m.feather` |
| binance | SOL/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/SOL_USDT-1h.feather` |
| binance | SOL/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 9428 | 0 | 0 days 04:00:00 | ok | `binance/SOL_USDT-4h.feather` |
| binance | XRP/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | 0 days 06:00:00 | 15_gap(s) | `binance/XRP_USDT-15m.feather` |
| binance | XRP/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | 0 days 01:00:00 | ok | `binance/XRP_USDT-1h.feather` |
| binance | XRP/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | 0 days 04:00:00 | ok | `binance/XRP_USDT-4h.feather` |
| kraken | ADA/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2946 | 0 | 0 days 00:15:00 | ok | `kraken/ADA_USD-15m.feather` |
| kraken | ADA/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/ADA_USD-1h.feather` |
| kraken | ADA/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/ADA_USD-4h.feather` |
| kraken | AVAX/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2941 | 5 | 0 days 00:30:00 | 5_gap(s) | `kraken/AVAX_USD-15m.feather` |
| kraken | AVAX/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/AVAX_USD-1h.feather` |
| kraken | AVAX/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/AVAX_USD-4h.feather` |
| kraken | BTC/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 2901 | 38 | 0 days 00:45:00 | 38_gap(s) | `kraken/BTC_AUD-15m.feather` |
| kraken | BTC/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | 0 days 01:00:00 | ok | `kraken/BTC_AUD-1h.feather` |
| kraken | BTC/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/BTC_AUD-4h.feather` |
| kraken | BTC/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:30 UTC | 2943 | 0 | 0 days 00:15:00 | ok | `kraken/BTC_USD-15m.feather` |
| kraken | BTC/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | 0 days 01:00:00 | ok | `kraken/BTC_USD-1h.feather` |
| kraken | BTC/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/BTC_USD-4h.feather` |
| kraken | DOGE/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2946 | 0 | 0 days 00:15:00 | ok | `kraken/DOGE_USD-15m.feather` |
| kraken | DOGE/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/DOGE_USD-1h.feather` |
| kraken | DOGE/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/DOGE_USD-4h.feather` |
| kraken | ETH/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 14:45 UTC | 2727 | 168 | 0 days 01:15:00 | 168_gap(s) | `kraken/ETH_AUD-15m.feather` |
| kraken | ETH/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 14:00 UTC | 734 | 1 | 0 days 02:00:00 | 1_gap(s) | `kraken/ETH_AUD-1h.feather` |
| kraken | ETH/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/ETH_AUD-4h.feather` |
| kraken | ETH/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:45 UTC | 2944 | 0 | 0 days 00:15:00 | ok | `kraken/ETH_USD-15m.feather` |
| kraken | ETH/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | 0 days 01:00:00 | ok | `kraken/ETH_USD-1h.feather` |
| kraken | ETH/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/ETH_USD-4h.feather` |
| kraken | LINK/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:30 UTC | 2947 | 0 | 0 days 00:15:00 | ok | `kraken/LINK_USD-15m.feather` |
| kraken | LINK/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/LINK_USD-1h.feather` |
| kraken | LINK/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/LINK_USD-4h.feather` |
| kraken | SOL/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 2781 | 131 | 0 days 01:15:00 | 131_gap(s) | `kraken/SOL_AUD-15m.feather` |
| kraken | SOL/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | 0 days 01:00:00 | ok | `kraken/SOL_AUD-1h.feather` |
| kraken | SOL/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | 0 days 04:00:00 | ok | `kraken/SOL_AUD-4h.feather` |
| kraken | SOL/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 2945 | 0 | 0 days 00:15:00 | ok | `kraken/SOL_USD-15m.feather` |
| kraken | SOL/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/SOL_USD-1h.feather` |
| kraken | SOL/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/SOL_USD-4h.feather` |
| kraken | XRP/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 2945 | 0 | 0 days 00:15:00 | ok | `kraken/XRP_USD-15m.feather` |
| kraken | XRP/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | 0 days 01:00:00 | ok | `kraken/XRP_USD-1h.feather` |
| kraken | XRP/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | 0 days 04:00:00 | ok | `kraken/XRP_USD-4h.feather` |

## Configured target freshness and download guidance

| Config | Exchange | Pair | Timeframe | Best local source | First | Last | Candles | Gaps | Guidance |
|---|---|---|---|---|---|---|---|---|---|
| config.json | kraken | BTC/USD | 1h | canonical+duplicate | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | extend earlier history and refresh stale tail |
| config.json | kraken | ETH/USD | 1h | canonical+duplicate | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | extend earlier history and refresh stale tail |
| config.json | kraken | SOL/USD | 1h | canonical+duplicate | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | extend earlier history and refresh stale tail |
| config.json | kraken | XRP/USD | 1h | canonical+duplicate | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | extend earlier history and refresh stale tail |
| config.json | kraken | ADA/USD | 1h | canonical+duplicate | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | extend earlier history and refresh stale tail |
| config.json | kraken | AVAX/USD | 1h | canonical+duplicate | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | extend earlier history and refresh stale tail |
| config.json | kraken | LINK/USD | 1h | canonical+duplicate | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | extend earlier history and refresh stale tail |
| config.json | kraken | DOGE/USD | 1h | canonical+duplicate | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | extend earlier history and refresh stale tail |
| config-binance-usdt.json | binance | BTC/USDT | 4h | canonical+duplicate | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | refresh stale tail only |
| config-binance-usdt.json | binance | ETH/USDT | 4h | canonical+duplicate | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | refresh stale tail only |
| config-binance-usdt.json | binance | SOL/USDT | 4h | canonical+duplicate | 2022-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 9428 | 0 | refresh stale tail only |

## Minimum download recommendation after reconciliation

- Do not download a new full Binance `4h` history for `BTC/USDT`, `ETH/USDT`, or `SOL/USDT`; the existing 2022+ local history is usable and should be preserved.
- If approved in Stage 5, refresh only the stale Binance `4h` tails after the current local last candles.
- Kraken configured `1h` USD pairs need deeper pre-2026-03-10 history for meaningful walk-forward testing plus stale-tail refresh after 2026-04-09.
- The canonical and duplicate/suspect directories are currently equivalent by file counts, size, and SHA-256 overlap; prefer canonical path for future tooling.


## Stage 6 walk-forward smoke — current-data sufficiency path

Stage 5 documented that existing Binance `4h` data is sufficient for a post-backfill/current-data smoke and that no live/network backfill should run yet. I therefore ran a one-off Freqtrade backtesting walk-forward smoke with existing local Binance data only; no live trading containers were restarted or reconfigured.

- Strategy: `YujiPivotBreakoutStrategy`
- Config: `/freqtrade/user_data/config-binance-usdt.json`
- Data: local Binance `BTC/USDT`, `ETH/USDT`, `SOL/USDT` `4h`
- Smoke windows: 8 rolling 180-day windows from `20220101` through `20251211`
- Runner form: `docker compose -f freqtrade/docker-compose.yml run --rm --entrypoint freqtrade freqtrade-champion backtesting ... --cache none --export none`
- Previous failed baseline: `brief-rsi-reclaim-2026-05-19` had `1/10` valid windows, Sharpe `-3.81`, CAGR `-7.72%`.
- Stage 6 result: `8/8` valid windows. This is not worse than the failed baseline and confirms the existing 4-year Binance dataset is sufficient for smoke validation.

| Window start | Window end | Total profit % | CAGR % | Sharpe | Trades | Absolute drawdown | Status |
|---|---|---:|---:|---:|---:|---:|---|
| 20220101 | 20220630 | 0.71 | 1.92 | 2.00 | 8 | 0 USDT (0.00%) | OK |
| 20220630 | 20221227 | -0.41 | -0.83 | -0.23 | 11 | 7.826 USDT (0.78%) | OK |
| 20221227 | 20230625 | 0.62 | 1.26 | 0.36 | 28 | 9.735 USDT (0.96%) | OK |
| 20230625 | 20231222 | 0.71 | 1.45 | 0.44 | 31 | 5.691 USDT (0.57%) | OK |
| 20231222 | 20240619 | 1.25 | 2.54 | 0.76 | 28 | 7.416 USDT (0.73%) | OK |
| 20240619 | 20241216 | 0.58 | 1.19 | 0.34 | 25 | 6.868 USDT (0.69%) | OK |
| 20241216 | 20250614 | 0.24 | 0.50 | 0.12 | 17 | 6.987 USDT (0.70%) | OK |
| 20250614 | 20251211 | 0.48 | 0.97 | 0.31 | 20 | 5.57 USDT (0.55%) | OK |

### Stage 6 interpretation

- Pros: the smoke used the reconciled local Binance dataset first, avoided new downloads, and produced valid outputs across every window.
- Current direction: keep Binance `4h` history as the usable multi-year validation substrate while treating Kraken `1h` as still data-limited until a later approved backfill.
- Recommended next move: planner/reviewer can close the historical-data-backfill play or separately approve targeted stale-tail refreshes; do not promote any strategy from this smoke alone because it is a validation-path check, not a full promotion gate.
