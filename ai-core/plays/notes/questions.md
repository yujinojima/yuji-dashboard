# Historical data backfill — Stage 5 checkpoint

Date: 2026-05-19

## Decision

Do **not** run live/network backfill yet.

Existing Binance `4h` data for `BTC/USDT`, `ETH/USDT`, and `SOL/USDT` is sufficient for Stage 6 post-backfill/current-data walk-forward smoke:

- `BTC/USDT` `4h`: 2022-01-01 → 2026-04-08, 9353 candles, 0 gaps
- `ETH/USDT` `4h`: 2022-01-01 → 2026-04-08, 9353 candles, 0 gaps
- `SOL/USDT` `4h`: 2022-01-01 → 2026-04-21, 9428 candles, 0 gaps

## Pros of this decision

- Avoids unnecessary network/API downloads.
- Uses Yuji's existing local multi-year dataset first.
- Keeps the validation loop moving without touching live trading containers or secrets.
- Preserves the option to do a targeted stale-tail refresh later.

## Deferred operator approval

If Yuji wants full/deeper data refresh later, review and explicitly approve one or both commands below. These are network/data-write actions and were **not** run during Stage 5.

```bash
freqtrade download-data --userdir /home/yuji/Desktop/YujiProject/freqtrade/user_data --config /home/yuji/Desktop/YujiProject/freqtrade/user_data/config.json --exchange kraken --timeframes 1h --pairs BTC/USD ETH/USD SOL/USD XRP/USD ADA/USD AVAX/USD LINK/USD DOGE/USD --timerange 20200101-
```

```bash
freqtrade download-data --userdir /home/yuji/Desktop/YujiProject/freqtrade/user_data --config /home/yuji/Desktop/YujiProject/freqtrade/user_data/config-binance-usdt.json --exchange binance --timeframes 4h --pairs BTC/USDT ETH/USDT SOL/USDT --timerange 20220101-
```

## Recommended next move

Proceed to Stage 6 using existing Binance data and document any remaining data limitations honestly.
