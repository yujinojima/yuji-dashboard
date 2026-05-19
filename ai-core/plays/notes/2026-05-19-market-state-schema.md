# Market-state schema — local OHLCV labeller

- Play: `ai-core/plays/2026-05-19-market-state-prim-allocation.md`
- Stage: 2 only
- Tool: `ai-core/tradepractice/tools/market_state_report.py`
- First run output:
  - CSV: `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
  - Markdown: `ai-core/plays/outputs/market-state/market-state-binance-4h.md`
- First run command: `python3 ai-core/tradepractice/tools/market_state_report.py --data-dir freqtrade/user_data/data --exchange binance --timeframe 4h --pairs BTC/USDT,ETH/USDT,SOL/USDT --out-dir ai-core/plays/outputs/market-state`
- Scope: local Binance OHLCV feather files only; no network calls, no config/env reads, no live containers.

## Purpose

Create deterministic market-state labels that can be joined to later Freqtrade backtest trades/candles for prim × state grouping. These labels are **context stratifiers**, not a promotion/ranking model. Promotion remains the existing `primitive_scores.csv` / locked `final_score` workflow.

## Output grain

One CSV row per pair/candle:

- `date`, `exchange`, `pair`, `timeframe`
- OHLCV: `open`, `high`, `low`, `close`, `volume`
- categorical labels:
  - `trend_vs_range`
  - `volatility_compression_expansion`
  - `relative_strength_vs_btc_eth`
  - `reclaim_breakdown`
  - `liquidity_sweep_fakeout_proxy`
  - `state_key`
- supporting numeric fields:
  - `atr_pct`, `atr_pct_rank_120`, `bb_width_20`, `bb_width_rank_120`, `adx14`
  - `ret_20`, `ret_60`, `rs_vs_btc_20`, `rs_vs_eth_20`

`state_key` concatenates the five categorical labels with `|` so later scripts can group trade results by full market-state tuple or split back into individual dimensions.

## Label definitions

### `trend_vs_range`

Deterministic OHLCV proxy using EMA structure/slope and ADX:

- `trend_up`: close > EMA200, EMA50 > EMA200, EMA200 slope over 12 candles > 0, and ADX14 ≥ 18.
- `trend_down`: close < EMA200, EMA50 < EMA200, EMA200 slope over 12 candles < 0, and ADX14 ≥ 18.
- `range`: all other sufficiently warmed-up cases.
- `unknown`: insufficient warmup for EMA/ADX fields.

Use case: separates trend-following candidates (`YujiPivotBreakoutStrategy`, `YujiSwarmStrategy`, MTF momentum) from range/reversion candidates.

### `volatility_compression_expansion`

Deterministic OHLCV proxy using ATR% and Bollinger width percentile ranks over a 120-candle rolling window:

- `compression`: ATR% rank ≤ 0.25 and Bollinger-width rank ≤ 0.30.
- `expansion`: ATR% rank ≥ 0.75 and Bollinger-width rank ≥ 0.60.
- `high_vol`: ATR% rank ≥ 0.75 but Bollinger-width rank is below expansion threshold.
- `normal_vol`: warmed-up non-extreme cases.
- `unknown`: insufficient rolling history.

Use case: separates squeeze/breakout setups from normal or already-expanded volatility states.

### `relative_strength_vs_btc_eth`

Rolling 20-candle return spread:

- For non-BTC pairs: pair 20-candle return minus BTC/USDT 20-candle return.
- For BTC/USDT: BTC 20-candle return minus ETH/USDT 20-candle return.

Labels:

- `strong_outperform`: spread ≥ +3%.
- `outperform`: spread ≥ +1% and < +3%.
- `inline`: spread between -1% and +1%.
- `underperform`: spread ≤ -1% and > -3%.
- `strong_underperform`: spread ≤ -3%.
- `unknown`: missing aligned benchmark candles or insufficient 20-candle history.

Use case: BTC-led/correlation and alt relative-strength grouping without external dominance data.

### `reclaim_breakdown`

OHLCV price-level transition proxy:

Priority order:

1. `range_low_reclaim`: candle low breaches prior rolling 20-candle low and closes back above that prior low.
2. `range_low_breakdown`: close breaks below prior rolling 20-candle low after previous close was above/equal to prior low.
3. `range_high_breakout`: close breaks above prior rolling 20-candle high after previous close was below/equal to prior high.
4. `ema50_reclaim`: close crosses back above EMA50.
5. `ema50_breakdown`: close crosses below EMA50.
6. `none`: no transition.

Use case: groups reclaim/breakdown states for pullback, breakout, and mean-reversion hypotheses.

### `liquidity_sweep_fakeout_proxy`

OHLCV-only liquidity sweep/fakeout proxy using prior rolling 20-candle high/low:

- `downside_sweep_reclaim`: candle low breaches prior 20-candle low and closes back above it.
- `downside_sweep_breakdown`: candle low breaches prior 20-candle low and closes at/below it.
- `upside_sweep_reject`: candle high breaches prior 20-candle high and closes back below it.
- `upside_breakout`: candle high breaches prior 20-candle high and closes at/above it.
- `none`: no high/low sweep event.

Use case: deterministic approximation for liquidity-sweep/fakeout prims using only candle data.

## First offline run result

The tool was run against existing local Binance `4h` data for `BTC/USDT`, `ETH/USDT`, and `SOL/USDT`.

- Rows labelled: 28,134.
- Pairs labelled: BTC/USDT, ETH/USDT, SOL/USDT.
- Latest labels observed in the generated markdown:
  - BTC/USDT at 2026-04-08 16:00 UTC: `range`, `expansion`, `underperform`, `none`, `none`.
  - ETH/USDT at 2026-04-08 16:00 UTC: `trend_up`, `expansion`, `outperform`, `none`, `none`.
  - SOL/USDT at 2026-04-21 04:00 UTC: `range`, `normal_vol`, `unknown`, `ema50_reclaim`, `none`.

The SOL latest relative-strength label is `unknown` because SOL has local candles after the latest BTC/ETH 4h candle available in this dataset, so benchmark alignment is missing at the tail.

## Limitations / honest caveats

- Labels are deterministic proxies, not TradingView/Pine judgments and not execution signals.
- OHLCV cannot observe true order-book liquidity, iceberg absorption, CVD, taker flow, funding, OI, options skew, on-chain flow, ETF flow, or BTC dominance. Those remain blocked until external datasets are deliberately added.
- `liquidity_sweep_fakeout_proxy` is candle high/low based. It can find wick-and-close behavior, but it cannot prove actual stop runs or resting liquidity.
- `relative_strength_vs_btc_eth` depends on aligned benchmark candles. If one pair is fresher than BTC/ETH, tail rows become `unknown` rather than forward-filled.
- Thresholds are fixed and simple by design for deterministic grouping. They are sanity stratifiers for later tests, not optimized parameters.
- Warmup periods create `unknown` labels at the start of each series.
- Existing Binance `4h` data is usable for BTC/ETH/SOL, but stale relative to the 2026-05-19 play date; stale-tail refresh remains a future approval-gated data task.

## Stage 3 handoff

For prim × state backtest grouping, join trade open/close timestamps to the nearest or exact candle label from `market-state-binance-4h.csv` for 4h strategies, and generate equivalent `1h` labels for 1h strategies if needed:

```bash
python3 ai-core/tradepractice/tools/market_state_report.py \
  --data-dir freqtrade/user_data/data \
  --exchange binance \
  --timeframe 1h \
  --pairs BTC/USDT,ETH/USDT,SOL/USDT,ADA/USDT,AVAX/USDT,DOGE/USDT,LINK/USDT,XRP/USDT \
  --out-dir ai-core/plays/outputs/market-state
```

Do not treat any grouped result as a new promotion model. Feed performance metrics back into the existing Freqtrade/walk-forward and `primitive_scores.csv` score-builder path.
