# Freqtrade historical data inventory

- Play: `ai-core/plays/2026-05-19-historical-data-backfill.md`
- Stage: 1 — Inventory current data + config matrix
- Inspected: 2026-05-19 (Australia/Melbourne request timestamp)
- Scope: `freqtrade/user_data/config*.json` and `freqtrade/user_data/data`
- Secret handling: parsed configs only for safe metadata; did not print API keys, secrets, env values, wallet keys, or full config dumps.

## Config matrix

| Config file | Parse | Exchange | Mode safe to state | Trading mode | Stake | Timeframe | Configured pairs | Notes |
|---|---:|---|---|---|---|---|---|---|
| `config-binance-usdt.json` | ok | binance | dry-run | spot | USDT | 4h | BTC/USDT, ETH/USDT, SOL/USDT | standalone trading config |
| `config-challenger-a.json` | ok | not set in this file | not set in this file | not set in this file | not set in this file | 1h | none declared | partial/overlay config; exchange and pairs not declared here |
| `config-challenger-b.json` | ok | not set in this file | not set in this file | not set in this file | not set in this file | 1h | none declared | partial/overlay config; exchange and pairs not declared here |
| `config-champion.json` | ok | not set in this file | not set in this file | not set in this file | not set in this file | 1h | none declared | partial/overlay config; exchange and pairs not declared here |
| `config-usd-live.json` | ok | not set in this file | dry-run | not set in this file | USD | not set in this file | none declared | partial/overlay config; exchange and pairs not declared here |
| `config.json` | ok | kraken | dry-run | spot | USD | 1h | BTC/USD, ETH/USD, SOL/USD, XRP/USD, ADA/USD, AVAX/USD, LINK/USD, DOGE/USD | standalone trading config |

### Config parsing blockers

- None: all `config*.json` files parsed as JSON.
- `config-challenger-a.json`, `config-challenger-b.json`, `config-champion.json`, and `config-usd-live.json` are incomplete as standalone inventory sources because they do not declare exchange and pair whitelist in-file. They are documented as partial/overlay configs rather than inferred from another file.

## Local data directories

- Data root exists: `freqtrade/user_data/data`
- Exchange directories found: `binance`, `kraken`
- OHLCV feather files found: 65
- Trade feather files found: 11

## Coverage for configured standalone pairs/timeframes

| Config | Exchange | Pair | Timeframe | Local file | First candle | Last candle | Candles | Gap count | Missing coverage |
|---|---|---|---|---|---:|---:|---:|---:|---|
| `config-binance-usdt.json` | binance | BTC/USDT | 4h | `binance/BTC_USDT-4h.feather` | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | before 2022-01-01 00:00 UTC if deeper history is required; after 2026-04-08 16:00 UTC to current |
| `config-binance-usdt.json` | binance | ETH/USDT | 4h | `binance/ETH_USDT-4h.feather` | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | before 2022-01-01 00:00 UTC if deeper history is required; after 2026-04-08 16:00 UTC to current |
| `config-binance-usdt.json` | binance | SOL/USDT | 4h | `binance/SOL_USDT-4h.feather` | 2022-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 9428 | 0 | before 2022-01-01 00:00 UTC if deeper history is required; after 2026-04-21 04:00 UTC to current |
| `config.json` | kraken | BTC/USD | 1h | `kraken/BTC_USD-1h.feather` | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | before 2026-03-10 00:00 UTC if deeper history is required; after 2026-04-09 15:00 UTC to current |
| `config.json` | kraken | ETH/USD | 1h | `kraken/ETH_USD-1h.feather` | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | before 2026-03-10 00:00 UTC if deeper history is required; after 2026-04-09 15:00 UTC to current |
| `config.json` | kraken | SOL/USD | 1h | `kraken/SOL_USD-1h.feather` | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | before 2026-03-10 00:00 UTC if deeper history is required; after 2026-04-09 16:00 UTC to current |
| `config.json` | kraken | XRP/USD | 1h | `kraken/XRP_USD-1h.feather` | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | before 2026-03-10 00:00 UTC if deeper history is required; after 2026-04-09 16:00 UTC to current |
| `config.json` | kraken | ADA/USD | 1h | `kraken/ADA_USD-1h.feather` | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | before 2026-03-10 00:00 UTC if deeper history is required; after 2026-04-09 16:00 UTC to current |
| `config.json` | kraken | AVAX/USD | 1h | `kraken/AVAX_USD-1h.feather` | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | before 2026-03-10 00:00 UTC if deeper history is required; after 2026-04-09 16:00 UTC to current |
| `config.json` | kraken | LINK/USD | 1h | `kraken/LINK_USD-1h.feather` | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | before 2026-03-10 00:00 UTC if deeper history is required; after 2026-04-09 16:00 UTC to current |
| `config.json` | kraken | DOGE/USD | 1h | `kraken/DOGE_USD-1h.feather` | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | before 2026-03-10 00:00 UTC if deeper history is required; after 2026-04-09 16:00 UTC to current |

## Available OHLCV data coverage

| Exchange | Pair | Timeframe | First candle | Last candle | Candles | Gap count | File |
|---|---|---:|---:|---:|---:|---:|---|
| binance | ADA/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | `ADA_USDT-15m.feather` |
| binance | ADA/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | `ADA_USDT-1h.feather` |
| binance | ADA/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | `ADA_USDT-4h.feather` |
| binance | AVAX/USDT | 15m | 2020-09-22 06:30 UTC | 2025-04-04 23:00 UTC | 158853 | 10 | `AVAX_USDT-15m.feather` |
| binance | AVAX/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | `AVAX_USDT-1h.feather` |
| binance | AVAX/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | `AVAX_USDT-4h.feather` |
| binance | BNB/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | `BNB_USDT-15m.feather` |
| binance | BNB/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-14 08:00 UTC | 9387 | 0 | `BNB_USDT-4h.feather` |
| binance | BTC/USDT | 15m | 2020-02-01 00:00 UTC | 2026-04-09 14:45 UTC | 216771 | 15 | `BTC_USDT-15m.feather` |
| binance | BTC/USDT | 1d | 2026-01-10 00:00 UTC | 2026-04-08 00:00 UTC | 89 | 0 | `BTC_USDT-1d.feather` |
| binance | BTC/USDT | 1h | 2020-01-01 00:00 UTC | 2026-04-09 10:00 UTC | 54939 | 15 | `BTC_USDT-1h.feather` |
| binance | BTC/USDT | 1m | 2026-01-10 00:00 UTC | 2026-04-09 15:45 UTC | 129106 | 0 | `BTC_USDT-1m.feather` |
| binance | BTC/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | `BTC_USDT-4h.feather` |
| binance | BTC/USDT | 5m | 2026-01-10 00:00 UTC | 2026-04-09 15:40 UTC | 25821 | 0 | `BTC_USDT-5m.feather` |
| binance | DOGE/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | `DOGE_USDT-15m.feather` |
| binance | DOGE/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | `DOGE_USDT-1h.feather` |
| binance | DOGE/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | `DOGE_USDT-4h.feather` |
| binance | ETH/USDT | 15m | 2020-02-01 00:00 UTC | 2026-04-09 14:45 UTC | 216771 | 15 | `ETH_USDT-15m.feather` |
| binance | ETH/USDT | 1d | 2026-01-10 00:00 UTC | 2026-04-08 00:00 UTC | 89 | 0 | `ETH_USDT-1d.feather` |
| binance | ETH/USDT | 1h | 2020-01-01 00:00 UTC | 2026-04-09 10:00 UTC | 54939 | 15 | `ETH_USDT-1h.feather` |
| binance | ETH/USDT | 1m | 2026-01-10 00:00 UTC | 2026-04-09 15:45 UTC | 129106 | 0 | `ETH_USDT-1m.feather` |
| binance | ETH/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-08 16:00 UTC | 9353 | 0 | `ETH_USDT-4h.feather` |
| binance | ETH/USDT | 5m | 2026-01-10 00:00 UTC | 2026-04-09 15:40 UTC | 25821 | 0 | `ETH_USDT-5m.feather` |
| binance | LINK/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | `LINK_USDT-15m.feather` |
| binance | LINK/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | `LINK_USDT-1h.feather` |
| binance | LINK/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | `LINK_USDT-4h.feather` |
| binance | SOL/USDT | 15m | 2020-08-11 06:00 UTC | 2025-04-04 23:00 UTC | 162887 | 10 | `SOL_USDT-15m.feather` |
| binance | SOL/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | `SOL_USDT-1h.feather` |
| binance | SOL/USDT | 4h | 2022-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 9428 | 0 | `SOL_USDT-4h.feather` |
| binance | XRP/USDT | 15m | 2020-02-01 00:00 UTC | 2025-04-04 23:00 UTC | 181284 | 15 | `XRP_USDT-15m.feather` |
| binance | XRP/USDT | 1h | 2025-01-01 00:00 UTC | 2026-04-21 10:00 UTC | 11411 | 0 | `XRP_USDT-1h.feather` |
| binance | XRP/USDT | 4h | 2025-01-01 00:00 UTC | 2026-04-21 04:00 UTC | 2852 | 0 | `XRP_USDT-4h.feather` |
| kraken | ADA/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2946 | 0 | `ADA_USD-15m.feather` |
| kraken | ADA/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | `ADA_USD-1h.feather` |
| kraken | ADA/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | `ADA_USD-4h.feather` |
| kraken | AVAX/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2941 | 5 | `AVAX_USD-15m.feather` |
| kraken | AVAX/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | `AVAX_USD-1h.feather` |
| kraken | AVAX/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | `AVAX_USD-4h.feather` |
| kraken | BTC/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 2901 | 38 | `BTC_AUD-15m.feather` |
| kraken | BTC/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | `BTC_AUD-1h.feather` |
| kraken | BTC/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | `BTC_AUD-4h.feather` |
| kraken | BTC/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:30 UTC | 2943 | 0 | `BTC_USD-15m.feather` |
| kraken | BTC/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | `BTC_USD-1h.feather` |
| kraken | BTC/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | `BTC_USD-4h.feather` |
| kraken | DOGE/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:15 UTC | 2946 | 0 | `DOGE_USD-15m.feather` |
| kraken | DOGE/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | `DOGE_USD-1h.feather` |
| kraken | DOGE/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | `DOGE_USD-4h.feather` |
| kraken | ETH/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 14:45 UTC | 2727 | 168 | `ETH_AUD-15m.feather` |
| kraken | ETH/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 14:00 UTC | 734 | 1 | `ETH_AUD-1h.feather` |
| kraken | ETH/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | `ETH_AUD-4h.feather` |
| kraken | ETH/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:45 UTC | 2944 | 0 | `ETH_USD-15m.feather` |
| kraken | ETH/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | `ETH_USD-1h.feather` |
| kraken | ETH/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | `ETH_USD-4h.feather` |
| kraken | LINK/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:30 UTC | 2947 | 0 | `LINK_USD-15m.feather` |
| kraken | LINK/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | `LINK_USD-1h.feather` |
| kraken | LINK/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | `LINK_USD-4h.feather` |
| kraken | SOL/AUD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 2781 | 131 | `SOL_AUD-15m.feather` |
| kraken | SOL/AUD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 15:00 UTC | 736 | 0 | `SOL_AUD-1h.feather` |
| kraken | SOL/AUD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 12:00 UTC | 184 | 0 | `SOL_AUD-4h.feather` |
| kraken | SOL/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 2945 | 0 | `SOL_USD-15m.feather` |
| kraken | SOL/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | `SOL_USD-1h.feather` |
| kraken | SOL/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | `SOL_USD-4h.feather` |
| kraken | XRP/USD | 15m | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 2945 | 0 | `XRP_USD-15m.feather` |
| kraken | XRP/USD | 1h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 737 | 0 | `XRP_USD-1h.feather` |
| kraken | XRP/USD | 4h | 2026-03-10 00:00 UTC | 2026-04-09 16:00 UTC | 185 | 0 | `XRP_USD-4h.feather` |

## Trade files observed

Trade files are present under Kraken only. I counted rows but did not rely on first/last timestamps here because a simple feather read shows epoch-like values that need a Freqtrade-aware trade parser before they are meaningful.

| Exchange | File | Rows |
|---|---|---:|
| kraken | `ADA_USD-trades.feather` | 179499 |
| kraken | `AVAX_USD-trades.feather` | 66009 |
| kraken | `BTC_AUD-trades.feather` | 48639 |
| kraken | `BTC_USD-trades.feather` | 1684308 |
| kraken | `DOGE_USD-trades.feather` | 271027 |
| kraken | `ETH_AUD-trades.feather` | 31893 |
| kraken | `ETH_USD-trades.feather` | 722981 |
| kraken | `LINK_USD-trades.feather` | 114914 |
| kraken | `SOL_AUD-trades.feather` | 21943 |
| kraken | `SOL_USD-trades.feather` | 596404 |
| kraken | `XRP_USD-trades.feather` | 538462 |

## Missing coverage and mismatches

- `config.json` is Kraken/USD, dry-run spot, `1h`, with 8 configured pairs. All 8 have local `1h` files, but only about one month of candles (`2026-03-10` to `2026-04-09`) and are stale relative to the 2026-05-19 inventory date.
- `config-binance-usdt.json` is Binance/USDT, dry-run spot, `4h`, with 3 configured pairs. All 3 have local `4h` files. BTC/USDT and ETH/USDT start at `2022-01-01` and end `2026-04-08`; SOL/USDT starts at `2022-01-01` and ends `2026-04-21`. All are stale relative to the inventory date.
- The partial challenger/champion/live overlay configs declare timeframes or stake settings but no exchange/pair whitelist in-file. Stage 2 should not infer a backfill target from these files alone.
- Local data contains additional pairs/timeframes not present in standalone config whitelists (for example Binance ADA/AVAX/DOGE/LINK/XRP and Kraken AUD pairs). These may be useful context but are not required by the current standalone configs.
- Several Binance `15m`/`1h` series show historical gap counts; configured Binance `4h` series show zero detected internal gaps with this simple candle-spacing check.

## Minimum recommended backfill set

Minimum means: cover only pairs/timeframes declared by standalone configs that can be safely resolved without merging secrets or runtime-only config state.

1. Kraken `1h` for configured USD pairs from `config.json`:
   - `BTC/USD`, `ETH/USD`, `SOL/USD`, `XRP/USD`, `ADA/USD`, `AVAX/USD`, `LINK/USD`, `DOGE/USD`
   - Backfill target: extend history earlier than `2026-03-10` for meaningful walk-forward testing and refresh from each current last candle (`2026-04-09` around 15:00–16:00 UTC) through the current date.
2. Binance `4h` for configured USDT pairs from `config-binance-usdt.json`:
   - `BTC/USDT`, `ETH/USDT`, `SOL/USDT`
   - Backfill target: refresh from last local candle through the current date (`BTC/USDT` and `ETH/USDT` after `2026-04-08 16:00 UTC`; `SOL/USDT` after `2026-04-21 04:00 UTC`). If the test horizon requires pre-2022 coverage, request deeper Binance `4h` history separately.

Do not include the partial overlay configs in an automated backfill command until their intended base config is explicitly resolved by the planner/reviewer.

