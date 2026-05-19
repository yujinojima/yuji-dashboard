# Prim × market-state test matrix plan — 2026-05-19

- Play: `ai-core/plays/2026-05-19-market-state-prim-allocation.md`
- Stage: 3 only
- Scope: map implemented Freqtrade strategies / researched prim proxies to deterministic market-state labels and executable local-data windows.
- Safety boundary: plan only; no network downloads, no secrets/config dumps, no live container reconfiguration, no pushes.

## Scoring / promotion boundary

This plan does **not** create a competing scoring system. Market-state labels are grouping/context columns only. Strategy quality and promotion remain owned by the existing TradePractice score-builder path and `data/primitive_scores.csv`.

Expected score-builder fields to preserve or derive from Freqtrade/backtest exports:

- core score inputs: `monthly_geo_return_pct`, `max_dd_pct`, `avg_sharpe`, `avg_profit_factor`, `trades_per_month`, `total_trades`, `avg_win_rate_pct`.
- normalized/control fields later built by the existing score workflow: `profit_n`, `ddq_n`, `sharpe_n`, `pf_n`, `tpm_n`, `final_score`, `confidence`, `score_bucket`.
- exit diagnostics kept separate from `final_score`: `avg_capture_pct`, `avg_premature_exit_pct`, `avg_missed_continuation_pct`, `avg_mfe_pct`, `force_exit_refine`.
- state grouping fields from Stage 2 labels: `trend_vs_range`, `volatility_compression_expansion`, `relative_strength_vs_btc_eth`, `reclaim_breakdown`, `liquidity_sweep_fakeout_proxy`, `state_key`.

## Existing assets to reuse

### Preferred config / data layer

| Use | File | Reason |
|---|---|---|
| Primary local Binance 4h tests | `freqtrade/user_data/config-binance-usdt.json` | Standalone dry-run spot config, exchange `binance`, stake `USDT`, pair whitelist `BTC/USDT`, `ETH/USDT`, `SOL/USDT`; aligns with Stage 2 `market-state-binance-4h.csv`. |
| Legacy/current Kraken 1h tests | `freqtrade/user_data/config.json` | Standalone dry-run spot config for Kraken USD pairs, but only ~2026-03-10→2026-04-09 local history; use only for smoke/diagnostics, not high-confidence matrix. |
| Partial overlays | `config-challenger-a.json`, `config-challenger-b.json`, `config-champion.json`, `config-usd-live.json` | Do **not** use as standalone matrix configs; they omit exchange/pair whitelist in-file. |

### Existing scripts/tools

| Tool | Use in plan | Caveat |
|---|---|---|
| `ai-core/tradepractice/tools/market_state_report.py` | Generate candle-level state CSV/markdown for each exchange/timeframe before grouping trades. | Already run for Binance 4h. Generate Binance 1h labels only if 1h strategy smoke is selected. |
| `ai-core/tradepractice/tools/walk_forward.sh` | Existing rolling-window Freqtrade harness and CSV extractor. | Defaults point at Kraken/current container settings; for Binance use overrides. It uses `docker exec` into a running container, so Stage 4 should avoid live-service interference or use a throwaway `docker compose run --rm` equivalent if reviewer approves. |
| `ai-core/tradepractice/tools/walk_forward_results.csv` | Existing historical result artifact for `YujiPivotBreakoutStrategy` and partial `YujiBriefRsiReclaimStrategy`. | Useful evidence, but not state-grouped yet. Stage 4 should regenerate/export trades for at least one controlled smoke. |

## Market-state label files

| Timeframe | Label file | Status | Intended strategies |
|---:|---|---|---|
| 4h | `ai-core/plays/outputs/market-state/market-state-binance-4h.csv` | Exists, 28,134 rows for BTC/USDT, ETH/USDT, SOL/USDT. | `YujiPivotBreakoutStrategy`, `YujiLorentzianKNNStrategy`. |
| 1h | `ai-core/plays/outputs/market-state/market-state-binance-1h.csv` | Not generated in Stage 2; generate before 1h grouping. | `YujiFluidStrategy`, `YujiSmartMoneyStrategy`, `YujiBriefRsiReclaimStrategy`, `YujiSwarmStrategy`. |

Command to generate 1h labels if needed in Stage 4:

```bash
python3 ai-core/tradepractice/tools/market_state_report.py \
  --data-dir freqtrade/user_data/data \
  --exchange binance \
  --timeframe 1h \
  --pairs BTC/USDT,ETH/USDT,SOL/USDT \
  --out-dir ai-core/plays/outputs/market-state
```

Use the 3-pair Binance config set first for clean config alignment. Wider 1h alt labels can be generated later, but `config-binance-usdt.json` only whitelists BTC/ETH/SOL.

## Exact local-data test windows

### Primary 4h windows — Binance BTC/ETH/SOL

Data coverage from inventory:

- BTC/USDT 4h: `2022-01-01 00:00 UTC` → `2026-04-08 16:00 UTC`.
- ETH/USDT 4h: `2022-01-01 00:00 UTC` → `2026-04-08 16:00 UTC`.
- SOL/USDT 4h: `2022-01-01 00:00 UTC` → `2026-04-21 04:00 UTC`.

Use windows ending no later than BTC/ETH local tail to avoid benchmark/state-label mismatch:

| Window | Timerange | Purpose |
|---|---|---|
| Full 4h matrix smoke | `20220101-20260408` | Maximum local Binance 4h coverage for BTC/ETH/SOL with Stage 2 labels. |
| Rolling W1 | `20220101-20220630` | Early sample; already appears in existing `YujiPivotBreakoutStrategy` walk-forward results. |
| Rolling W2 | `20220630-20221227` | Bear/downtrend stress. |
| Rolling W3 | `20221227-20230625` | Recovery/regime transition. |
| Rolling W4 | `20230625-20231222` | Trend/range mix. |
| Rolling W5 | `20231222-20240619` | BTC-led trend / expansion candidate. |
| Rolling W6 | `20240619-20241216` | Later out-of-sample slice. |
| Rolling W7 | `20241216-20250614` | Recent-ish local 4h slice. |
| Rolling W8 | `20250614-20251211` | Recent local 4h slice. |

For Stage 4 smoke, prefer one short executable slice first, then full-window grouping if clean:

- Smoke recommendation: `20231222-20240619` for `YujiPivotBreakoutStrategy` because existing walk-forward evidence shows nonzero trades.
- Full recommendation after smoke: `20220101-20260408` grouped by 4h `state_key` and individual labels.

### Secondary 1h windows — Binance BTC/ETH/SOL

Data coverage supports BTC/ETH 1h from 2020-01-01, but SOL 1h starts 2025-01-01. Use a common 3-pair window:

| Window | Timerange | Purpose |
|---|---|---|
| 1h common full | `20250101-20260409` | Common BTC/ETH/SOL 1h coverage ending at BTC/ETH local tail. |
| 1h smoke A | `20250101-20250401` | First 90d test; enough warmup for 1h labels. |
| 1h smoke B | `20250701-20251001` | Mid/recent alternate state slice. |
| 1h smoke C | `20260101-20260409` | Latest common BTC/ETH/SOL 1h slice. |

Kraken `1h` windows (`20260310-20260409`) remain diagnostic only because the history is too short for reliable state-conditioned conclusions.

## Strategy × state matrix

| Strategy | Implemented? | Timeframe | Config | Timeranges | Candidate researched prim/proxy | Primary state hypotheses | Expected grouping labels | Stage 4 priority |
|---|---:|---:|---|---|---|---|---|---:|
| `YujiPivotBreakoutStrategy` | yes | 4h | `config-binance-usdt.json` | smoke `20231222-20240619`; full `20220101-20260408`; rolling W1-W8 above | structural-pivot-breakout; loose proxy for `bollinger-squeeze-breakout` / breakout continuation | Should outperform during `trend_up`, `expansion` or transition out of `compression`, `range_high_breakout`, `upside_breakout`, and `outperform/strong_outperform`; should underperform in `range`, `trend_down`, `downside_sweep_breakdown`. | all Stage 2 4h labels + `state_key` at trade open. | **1** |
| `YujiLorentzianKNNStrategy` | yes | 4h | `config-binance-usdt.json` | full `20220101-20260408`; rolling W1-W8 above | ML momentum classifier; possible `mtf-momentum-alignment` proxy, not true meta-labelling | Should be better in `trend_up`/`trend_down` with clear ADX, relative strength alignment, and `normal_vol`/`expansion`; likely weaker in `range` or `unknown` warmup. | all Stage 2 4h labels + `state_key`. | 2 |
| `YujiSwarmStrategy` | yes | 1h | `config-binance-usdt.json` | `20250101-20260409`; smoke C `20260101-20260409` | `ema-pullback-dynamic-support`, `mtf-momentum-alignment` | Should trigger in `trend_up`, `compression`/`normal_vol`, `ema50_reclaim`, `outperform`; should fail in `trend_down`, high-vol breakdowns, and chop if too strict. | Generate 1h labels first; group by `trend_vs_range`, `volatility_compression_expansion`, `reclaim_breakdown`, `relative_strength_vs_btc_eth`. | 3 |
| `YujiSmartMoneyStrategy` | yes | 1h | `config-binance-usdt.json` | `20250101-20260409`; smoke A/B/C | `liquidity-sweep-reversal` | Should work after `downside_sweep_reclaim` / `range_low_reclaim`; should fail when sweep is `downside_sweep_breakdown` below EMA50. Existing diagnosis found strict EMA50 filter may silence entries. | Generate 1h labels first; emphasize `liquidity_sweep_fakeout_proxy` and `reclaim_breakdown`. | 4 |
| `YujiFluidStrategy` | yes | 1h | `config-binance-usdt.json` | `20250101-20260409`; smoke A/B/C | `mtf-momentum-alignment` / EMA crossover continuation | Should work in `trend_up`, `ema50_reclaim`, volume-confirmed continuation; likely sparse because EMA cross + trend filters can conflict. | Generate 1h labels first; group by trend and reclaim labels. | 5 |
| `YujiBriefRsiReclaimStrategy` | yes | 1h | `config-binance-usdt.json` | `20250101-20260409`; smoke C `20260101-20260409` | loose RSI reclaim / not true `bullish-rsi-divergence` | Good falsification/control candidate. Should work, if at all, in `range`, `normal_vol`/`compression`, `ema50_reclaim`; likely weak based on recent Kraken evidence. | Generate 1h labels first; group by range/reclaim/vol labels. | 6 |

## Concrete backtest command shapes for Stage 4

Prefer a single smoke before a larger matrix. These commands are examples for the next stage; do not treat them as already executed here.

### 4h primary smoke — preferred

```bash
docker compose -f freqtrade/docker-compose.yml run --rm --entrypoint freqtrade freqtrade-champion \
  backtesting \
  --userdir /freqtrade/user_data \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutStrategy \
  --timerange 20231222-20240619 \
  --export trades \
  --cache none
```

Then join exported trades to `ai-core/plays/outputs/market-state/market-state-binance-4h.csv` by pair and trade open candle timestamp. Record grouped metrics by each label and by `state_key`.

### Existing walk-forward harness override — larger matrix

If reviewer confirms container usage is safe, reuse `walk_forward.sh` with overrides rather than inventing a new tournament script:

```bash
STRATEGIES=YujiPivotBreakoutStrategy,YujiLorentzianKNNStrategy \
CONFIG_CONTAINER=/freqtrade/user_data/config-binance-usdt.json \
START_DATE=20220101 END_DATE=20260408 TEST_DAYS=180 STEP_DAYS=180 \
CONTAINER=freqtrade-champion \
bash ai-core/tradepractice/tools/walk_forward.sh
```

Caveat: current `walk_forward.sh` uses `docker exec` into a running container. It does not intentionally reconfigure live services, but Stage 4 should avoid interfering with live/paper bots; a throwaway `docker compose run --rm` smoke is cleaner.

### 1h label generation + optional smoke

```bash
python3 ai-core/tradepractice/tools/market_state_report.py \
  --data-dir freqtrade/user_data/data \
  --exchange binance \
  --timeframe 1h \
  --pairs BTC/USDT,ETH/USDT,SOL/USDT \
  --out-dir ai-core/plays/outputs/market-state
```

Then run one of the 1h strategies with the same Binance config and a common 1h timerange, for example:

```bash
docker compose -f freqtrade/docker-compose.yml run --rm --entrypoint freqtrade freqtrade-champion \
  backtesting \
  --userdir /freqtrade/user_data \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiSwarmStrategy \
  --timerange 20260101-20260409 \
  --export trades \
  --cache none
```

## Expected prim × state output shape

Stage 4 should produce a table with at least:

| Field | Meaning |
|---|---|
| `strategy` | Freqtrade strategy class. |
| `candidate_prim` | Researched prim/proxy name, if mapped. |
| `timerange` | Backtest timerange. |
| `pair` | Pair or `ALL`. |
| `state_dimension` | One of the five market-state columns, or `state_key`. |
| `state_label` | Label value. |
| `trades` | Closed trades in that state. |
| `profit_total` / `monthly_geo_return_pct` | Return metric for score-builder compatibility. |
| `max_dd_pct` | Drawdown metric. |
| `sharpe` | Sharpe from Freqtrade/export or grouped approximation. |
| `profit_factor` | Profit factor by state where feasible. |
| `trades_per_month` | Activity metric. |
| `win_rate_pct` | Win rate. |
| `mfe_pct`, `mae_pct`, `mfe_capture_pct`, `premature_exit_pct`, `missed_continuation_pct` | Exit diagnostics if trade-path data permits; otherwise explicitly `not_available` and keep separate from score. |

Minimum acceptable Stage 4 smoke: one 4h strategy (`YujiPivotBreakoutStrategy`) grouped by `trend_vs_range`, `volatility_compression_expansion`, `reclaim_breakdown`, `liquidity_sweep_fakeout_proxy`, `relative_strength_vs_btc_eth`, and `state_key`, with core Freqtrade metrics where feasible.

## Untestable / blocked prims for this matrix

| Prim family | Blocker | Current status |
|---|---|---|
| `rsi-oversold-mean-reversion`, `vwap-deviation-mean-reversion` | CSV-matched `YujiVWAPMeanReversionStrategy` source is not present in current implemented strategy file. | Historical WEAK evidence only; not executable now. |
| `cointegration-residual-reversion` | CSV-matched `YujiCointegrationResidualReversionStrategy` source is not present; pair-spread harness absent. | Historical WEAK evidence only; not executable now. |
| `bollinger-squeeze-breakout` | Local OHLCV labels can identify compression/expansion, but no implemented Bollinger strategy exists. | Testable as state label, not as Freqtrade strategy. |
| true `bullish-rsi-divergence` / `hidden-bullish-rsi-divergence` | Current `YujiBriefRsiReclaimStrategy` is RSI-band/reclaim, not divergence detection. | Only loose proxy available. |
| `funding-rate-*`, `oi-price-divergence-signal`, `perp-spot-basis-divergence`, `cross-exchange-funding-divergence-signal` | Requires derivatives data not present in local Binance OHLCV. | Blocked. |
| `options-*`, `dealer-gamma-exposure-regime-signal` | Requires options chain/IV/skew/gamma data. | Blocked. |
| on-chain/macro prims: `exchange-netflow-*`, `cdd-dormancy-*`, `miner-supply-*`, `stablecoin-*`, `dxy-*`, `btc-etf-*`, `token-vesting-*` | Requires external on-chain/macro/flow datasets. | Blocked. |
| order-book / flow prims: `order-book-depth-imbalance`, `iceberg-absorption-detection`, `cvd-executed-flow-imbalance`, `taker-flow-streak-momentum-signal` | Binance local layer is OHLCV; Kraken trade feathers need a parser and are not aligned with the Binance state matrix. | Blocked for this matrix; possible later microstructure play. |
| `btc-dominance-regime-signal` | True dominance requires market-cap/external data; Stage 2 only provides BTC-relative return/correlation proxies. | Partially approximated by `relative_strength_vs_btc_eth`; not true dominance. |

## Recommended Stage 4 starting point

Run the 4h primary smoke:

- Strategy: `YujiPivotBreakoutStrategy`.
- Config: `freqtrade/user_data/config-binance-usdt.json`.
- Timeframe: `4h`.
- Timerange: `20231222-20240619` first; then `20220101-20260408` if the export/join path works.
- State labels: existing `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`.
- Why this first: implemented, local Binance-aligned, nonzero historical trades, and directly maps to trend/breakout/vol-expansion labels.

Do not promote anything from the Stage 4 smoke. The output should be evidence for the existing weighted score workflow and later analyst review.
