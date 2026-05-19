# Market-state performance matrix schema — 2026-05-20

Stage 1 scaffold for the `market-state-performance-matrix` play. This documents the normalized CSV shape later stages should write under `ai-core/plays/outputs/market-state-performance/` after grouping local Freqtrade backtests by deterministic market-state labels.

## Scope and guardrails

- Inputs are local Binance OHLCV labels plus local Freqtrade backtest results only.
- Freqtrade remains the validator; market-state labels are context/scouting features, not promotion evidence by themselves.
- `data/primitive_scores.csv` and the locked weighted `final_score` remain the primary promotion/ranking layer.
- Exit diagnostics must stay separate from `final_score` and must use explicit `not_available` markers when grouped backtest exports do not contain MFE/exit-path data.

## Stage 1 label artifact

Generated with `ai-core/tradepractice/tools/market_state_report.py`:

- CSV: `ai-core/plays/outputs/market-state/market-state-binance-1h.csv`
- Markdown: `ai-core/plays/outputs/market-state/market-state-binance-1h.md`
- Exchange/timeframe: `binance` / `1h`
- Pairs: `BTC/USDT`, `ETH/USDT`, `SOL/USDT`
- Rows: 121,289
- Source: local `freqtrade/user_data/data` feather files only; no network/config/env reads.

## Normalized performance matrix columns

Later grouped-backtest CSVs should use one row per `(strategy_class, prim_proxy, timerange, pair, state_dimension, state_label)` bucket. A full-state `state_key` grouping can be represented with `state_dimension=state_key` and `state_label=<concatenated key>`.

| Column | Type | Required | Description |
|---|---|---:|---|
| `schema_version` | string | yes | Start with `market_state_performance.v1`. |
| `play_id` | string | yes | `2026-05-20-market-state-performance-matrix`. |
| `stage` | string | yes | Producing stage, e.g. `stage2`, `stage3`, `stage4`. |
| `generated_at_utc` | ISO-8601 string | yes | Generation timestamp in UTC. |
| `data_source` | string | yes | Usually `local_freqtrade_backtest`. |
| `exchange` | string | yes | Exchange label, e.g. `binance`. |
| `timeframe` | string | yes | Strategy/backtest timeframe, e.g. `4h` or `1h`. |
| `timerange` | string | yes | Freqtrade timerange used for the grouped result. |
| `pair` | string | yes | Pair bucket, e.g. `BTC/USDT`; use `ALL` only for explicitly aggregated rows. |
| `strategy_class` | string | yes | Freqtrade strategy class, e.g. `YujiPivotBreakoutStrategy`. |
| `prim_proxy` | string | yes | Research primitive/proxy mapped to the strategy, e.g. `structural-pivot-breakout`. |
| `implementation_status` | string | yes | `implemented`, `proxy`, `planned`, or `blocked`. |
| `state_dimension` | string | yes | One of `trend_vs_range`, `volatility_compression_expansion`, `relative_strength_vs_btc_eth`, `reclaim_breakdown`, `liquidity_sweep_fakeout_proxy`, or `state_key`. |
| `state_label` | string | yes | Label value for `state_dimension`, e.g. `trend_up`, `compression`, `range_high_breakout`. |
| `state_key` | string | no | Full five-label concatenated key when available. |
| `label_source_csv` | path | yes | Market-state CSV used for joining/grouping. |
| `label_rows_available` | integer | yes | Count of labelled candles available for this pair/window before trade grouping. |
| `trades` | integer | yes | Closed trades in the bucket. |
| `wins` | integer | no | Winning trades in the bucket, if available. |
| `losses` | integer | no | Losing trades in the bucket, if available. |
| `win_rate_pct` | number | yes | Score-builder-compatible win-rate percentage. |
| `profit_abs` | number | no | Absolute profit if available from Freqtrade export. |
| `profit_pct` | number | yes | Bucket total/mean profit percentage; document aggregation convention in the producer note. |
| `avg_pnl_pct` | number | yes | Score-builder-compatible average PnL percentage. |
| `monthly_geo_return_pct` | number | yes | Score-builder-compatible monthly geometric return; use approximation marker if derived from bucket profit/window length. |
| `max_dd_pct` | number | yes | Score-builder-compatible max drawdown percentage; use approximation marker if only portfolio-level or bucket-level proxy is available. |
| `sharpe` | number | yes | Bucket Sharpe or explicit approximation. |
| `profit_factor` | number | yes | Bucket profit factor or explicit approximation. |
| `trades_per_month` | number | yes | Score-builder-compatible trade frequency. |
| `profit_n` | number | no | Normalized profit score if calculated by score builder. |
| `ddq_n` | number | no | Normalized drawdown-quality score if calculated by score builder. |
| `sharpe_n` | number | no | Normalized Sharpe score if calculated by score builder. |
| `pf_n` | number | no | Normalized profit-factor score if calculated by score builder. |
| `tpm_n` | number | no | Normalized trades/month score if calculated by score builder. |
| `final_score` | number | no | Locked weighted score only if the row has been passed through the score-builder-compatible calculation. |
| `score_bucket` | string | no | Score bucket if calculated; otherwise `not_scored`. |
| `confidence` | number/string | yes | Numeric confidence or labelled confidence such as `low_n`, `medium`, `high`. |
| `low_n_flag` | boolean | yes | `true` when trade count is below the producer's documented threshold. |
| `approximation_notes` | string | yes | Plain-language notes for approximated Sharpe, PF, drawdown, or monthly return. Use `none` when exact. |
| `exit_diagnostics_status` | string | yes | `available`, `partial`, or `not_available`. |
| `mfe_capture_pct` | number/string | yes | Exit diagnostic. Use literal `not_available` when missing. |
| `premature_exit_pct` | number/string | yes | Exit diagnostic. Use literal `not_available` when missing. |
| `missed_continuation_pct` | number/string | yes | Exit diagnostic. Use literal `not_available` when missing. |
| `mfe_pct` | number/string | yes | Exit diagnostic. Use literal `not_available` when missing. |
| `force_exit_refine` | boolean/string | yes | `true`/`false` when known; use `not_available` only if diagnostics cannot support the flag. |
| `diagnostics_notes` | string | yes | Explain unavailable or partial exit diagnostics. |
| `rejected` | boolean | no | Whether the primitive is currently rejected/killed in the score workflow. |
| `promotion_decision` | string | yes | For this play use `none_research_only`; do not promote from grouped evidence alone. |

## Required unavailable markers

When Freqtrade grouped exports do not include exit-path diagnostics, producers must write:

```text
exit_diagnostics_status=not_available
mfe_capture_pct=not_available
premature_exit_pct=not_available
missed_continuation_pct=not_available
mfe_pct=not_available
force_exit_refine=not_available
diagnostics_notes=not_available_from_grouped_freqtrade_backtest_export
```

Do not leave these fields blank. Blank cells are reserved for genuinely optional fields, not unavailable required diagnostics.

## Score-builder compatibility

The following fields intentionally mirror `data/primitive_scores.csv` so Stage 4 can merge grouped state evidence with the existing weighted scoring workflow:

- `total_trades` equivalent: `trades`
- `avg_pnl_pct`
- `monthly_geo_return_pct`
- `max_dd_pct`
- `sharpe` / `avg_sharpe` equivalent
- `profit_factor` / `avg_profit_factor` equivalent
- `trades_per_month`
- `win_rate_pct`
- optional normalized components: `profit_n`, `ddq_n`, `sharpe_n`, `pf_n`, `tpm_n`
- optional `final_score`, `confidence`, `score_bucket`, `force_exit_refine`, `rejected`

If a later stage computes `final_score`, it must use the locked formula from project memory:

```text
final_score = 0.55 * profit_n + 0.15 * ddq_n + 0.10 * sharpe_n + 0.10 * profit_factor_n + 0.10 * trades_per_month_n
```

Exit diagnostics remain separate and must not be blended into `final_score`.

## Recommended grouping rules for later stages

1. Join each closed trade to the latest labelled candle at or before trade open time for the same pair/timeframe.
2. Produce per-dimension buckets plus optional `state_key` buckets.
3. Keep pair-level rows; add `pair=ALL` aggregate rows only when explicitly documented.
4. Flag low sample buckets instead of deleting them.
5. Document approximations in the paired markdown summary for each generated CSV.
