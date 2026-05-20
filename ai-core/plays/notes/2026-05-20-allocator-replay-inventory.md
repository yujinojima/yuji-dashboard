# Allocator replay inventory — Stage 1

Generated local: 2026-05-20 14:44 AEST-ish run context. Research-only inventory; no network, secrets, trading actions, container changes, or config swaps.

## Scope

Play: `ai-core/plays/2026-05-20-state-aware-allocator-replay.md`

Target strategies from `ai-core/plays/outputs/allocator/strategy_prim_map.json`:

| Strategy | Prim/proxy | Target timeframe | Replay status |
|---|---|---:|---|
| `YujiPivotBreakoutStrategy` | `structural-pivot-breakout` | `4h` | Usable exported Freqtrade backtest zips available. |
| `YujiSwarmStrategy` | `ema-pullback-dynamic-support + mtf-momentum-alignment` | `1h` | Limited/misaligned local 1h exports available; usable only after pair-normalization decision. A richer Swarm export exists but is `4h`, not the requested `1h`. |

Approval boundary remains research-only: no paper/live trading, no exchange calls, no network downloads, no container starts/restarts, no config swaps, no push.

## Usable trade/backtest inputs

### Primary Freqtrade backtest export format

Backtest zips under:

```text
freqtrade/user_data/backtest_results/
```

Each relevant zip contains:

- `backtest-result-*_*.json` — strategy-level result JSON with `strategy.<Strategy>.trades[]`.
- `backtest-result-*_config.json` — frozen config snapshot.
- `backtest-result-*_<Strategy>.py` — frozen strategy source.
- `backtest-result-*_market_change.feather` — market-change artifact.

Relevant trade fields observed in zips include:

- `pair`
- `open_date`
- `close_date`
- `open_rate`
- `close_rate`
- `fee_open`, `fee_close`
- `trade_duration`
- `profit_ratio`, `profit_abs` / similar Freqtrade outcome fields
- `enter_tag`, `exit_reason` when present
- `min_rate`, `max_rate` when present, useful for MFE/MAE approximation

### `YujiPivotBreakoutStrategy` / `4h`

Usable local exports are available for Binance-style `BTC/USDT`, `ETH/USDT`, `SOL/USDT` and align with the available 4h label pair universe.

Best candidate set for Stage 2/3 replay: use one deduplicated run per timerange, preferring the newest `2026-05-19_17-30-*` rerun where available, plus one full-window export only for cross-checking.

| Candidate export | Timeframe | Backtest window from meta | Trades | Pairs | Trade open range | Notes |
|---|---:|---|---:|---|---|---|
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-29-59.zip` | 4h | 2022-02-13 → 2022-06-30 | 8 | BTC/USDT, ETH/USDT, SOL/USDT | 2022-02-15 04:00 → 2022-04-01 20:00 UTC | Duplicate-equivalent earlier runs: `2026-05-18_15-44-48`, `2026-05-18_15-45-47`. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-02.zip` | 4h | 2022-06-30 → 2022-12-27 | 11 | BTC/USDT, ETH/USDT, SOL/USDT | 2022-07-19 00:00 → 2022-11-04 16:00 UTC | Duplicate-equivalent earlier runs: `2026-05-18_15-44-51`, `2026-05-18_15-45-50`. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-06.zip` | 4h | 2022-12-27 → 2023-06-25 | 28 | BTC/USDT, ETH/USDT, SOL/USDT | 2023-01-08 16:00 → 2023-05-30 20:00 UTC | Duplicate-equivalent earlier runs: `2026-05-18_15-44-54`, `2026-05-18_15-45-53`. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-09.zip` | 4h | 2023-06-25 → 2023-12-22 | 31 | BTC/USDT, ETH/USDT, SOL/USDT | 2023-06-27 12:00 → 2023-12-19 00:00 UTC | Duplicate-equivalent earlier runs: `2026-05-18_15-44-57`, `2026-05-18_15-45-56`. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-12.zip` | 4h | 2023-12-22 → 2024-06-19 | 28 | BTC/USDT, ETH/USDT, SOL/USDT | 2023-12-22 08:00 → 2024-06-10 16:00 UTC | Duplicate-equivalent earlier/newer same-window runs: `2026-05-18_15-45-00`, `2026-05-18_15-45-59`, `2026-05-19_08-13-49`. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-15.zip` | 4h | 2024-06-19 → 2024-12-16 | 25 | BTC/USDT, ETH/USDT, SOL/USDT | 2024-07-19 16:00 → 2024-12-06 04:00 UTC | Duplicate-equivalent earlier runs: `2026-05-18_15-45-03`, `2026-05-18_15-46-02`. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-19.zip` | 4h | 2024-12-16 → 2025-06-14 | 17 | BTC/USDT, ETH/USDT, SOL/USDT | 2024-12-16 20:00 → 2025-06-09 20:00 UTC | Duplicate-equivalent earlier runs: `2026-05-18_15-45-06`, `2026-05-18_15-46-05`; one earlier duplicate had 19 trades, so check strategy/source/config differences before mixing. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-22.zip` | 4h | 2025-06-14 → 2025-12-11 | 20 | BTC/USDT, ETH/USDT, SOL/USDT | 2025-06-16 08:00 → 2025-10-05 08:00 UTC | Duplicate-equivalent earlier runs: `2026-05-18_15-45-09`, `2026-05-18_15-46-08`. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-18_15-44-38.zip` | 4h | 2025-01-01 → 2026-03-19 | 41 | BTC/USDT, ETH/USDT, SOL/USDT | 2025-01-06 04:00 → 2026-01-14 00:00 UTC | Full/single-window cross-check. Duplicate-ish run `2026-05-18_15-45-36` has 39 trades; do not combine with split windows without de-duplication. |

Notes:

- These zips are directly replayable because their `open_date` values are already UTC and land on 4h boundaries.
- Stage 2 should de-duplicate if it accepts multiple files: natural key = `(strategy_class, pair, timeframe, open_date, close_date, open_rate, close_rate, enter_tag)` plus source file for traceability.
- `data/all_trades_dataset.csv` is not useful for this stage because it contains 3,300 trades but no rows for `YujiPivotBreakoutStrategy` or `YujiSwarmStrategy`.

### `YujiSwarmStrategy` / `1h`

Local 1h Swarm exports exist but are weak replay inputs as-is:

| Candidate export | Timeframe | Backtest window from meta | Trades | Pairs | Trade open range | Replay caveat |
|---|---:|---|---:|---|---|---|
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-18_15-35-10.zip` | 1h | 2026-03-20 → 2026-04-01 | 3 | BTC/USD, ETH/USD, SOL/USD | 2026-03-25 17:00 UTC only | Pair quote is `USD`, while label files are `USDT`; needs explicit normalization or rejection. Very low n. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-18_15-35-27.zip` | 1h | 2026-03-20 → 2026-04-01 | 3 | BTC/USD, ETH/USD, SOL/USD | 2026-03-25 17:00 UTC only | Same caveats; likely duplicate of `15-35-10`. |
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-18_16-25-44.zip` | 1h | 2026-03-20 → 2026-03-25 | 0 | none | none | Not useful except as a zero-trade control. |

A richer Swarm export exists:

| Export | Timeframe | Trades | Pairs | Trade open range | Status |
|---|---:|---:|---|---|---|
| `freqtrade/user_data/backtest_results/backtest-result-2026-05-20_02-45-31.zip` | 4h | 37 | BTC/USDT, ETH/USDT, SOL/USDT | 2025-01-20 08:00 → 2026-01-13 08:00 UTC | Not a target input for `YujiSwarmStrategy` 1h replay; useful only if the play scope later allows Swarm 4h or if this was accidentally run with the wrong timeframe. |

Blocker for Swarm 1h: the performance matrix says Stage 3 one-hour Swarm evidence covers `20250101-20260409` with 37 trades, but the locally discoverable 37-trade Swarm export is `4h`, not `1h`. Stage 2/4 should not silently treat that as 1h evidence.

## Market-state label inputs

Historical label files are available for the required timeframes:

| Label file | Rows | Timeframe | Exchange | Pairs | Date coverage | Columns relevant to allocator |
|---|---:|---:|---|---|---|---|
| `ai-core/plays/outputs/market-state/market-state-binance-4h.csv` | 28,134 | 4h | binance | BTC/USDT, ETH/USDT, SOL/USDT | 2022-01-01 00:00 → 2026-04-21 04:00 UTC | `trend_vs_range`, `volatility_compression_expansion`, `relative_strength_vs_btc_eth`, `reclaim_breakdown`, `liquidity_sweep_fakeout_proxy`, `state_key` |
| `ai-core/plays/outputs/market-state/market-state-binance-1h.csv` | 121,289 | 1h | binance | BTC/USDT, ETH/USDT, SOL/USDT | 2020-01-01 00:00 → 2026-04-21 10:00 UTC | same state dimensions |

Supporting performance/evidence matrices:

| File | Rows | Use |
|---|---:|---|
| `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv` | 1,051 | Consolidated allocator evidence source used by the prototype. |
| `ai-core/plays/outputs/market-state-performance/pivot-breakout-4h-state-performance.csv` | 943 | PivotBreakout 4h state-performance evidence. |
| `ai-core/plays/outputs/market-state-performance/one-hour-state-performance.csv` | 108 | Swarm 1h state-performance evidence. |
| `ai-core/plays/outputs/market-state-smoke/YujiPivotBreakoutStrategy-20231222-20240619-by-market-state.csv` | not re-counted in this note | Smoke/diagnostic artifact; secondary only. |

Label coverage is sufficient for the discovered PivotBreakout 4h trade windows. It also covers the discovered Swarm 1h USD-quoted sample timestamps, but pair-symbol normalization is the blocker.

## Timestamp alignment method

Use deterministic candle-open alignment, not nearest future state:

1. Parse all trade `open_date` values as timezone-aware UTC.
2. Parse label `date` values as timezone-aware UTC candle opens.
3. Require matching strategy timeframe from `strategy_prim_map.json` and backtest meta:
   - PivotBreakout: `4h`
   - Swarm: `1h`
4. Normalize pair symbols only if explicitly allowed:
   - Safe/no-op: `BTC/USDT`, `ETH/USDT`, `SOL/USDT` exactly match labels.
   - Blocked-by-default: `BTC/USD`, `ETH/USD`, `SOL/USD` → `*/USDT`; this can be a research convenience but should be reported as `pair_normalized=true` because fee venue/quote assumptions changed.
5. Join on exact `(pair, timeframe, open_date == label.date)` whenever possible.
6. If exact match is missing, use a backward-asof join to the most recent label candle with the same `(pair, timeframe)` where `label.date <= trade.open_date`, constrained by maximum age:
   - 4h replay: `0 <= age < 4h`
   - 1h replay: `0 <= age < 1h`
7. Never use labels after trade open; that would leak future state.
8. Emit alignment diagnostics per trade:
   - `label_timestamp`
   - `label_age_seconds`
   - `alignment_method` = `exact` or `backward_asof`
   - `alignment_ok`
   - `alignment_warning` when pair/timeframe/time window is normalized, stale, missing, or outside label coverage.

## Pair/timeframe assumptions

- PivotBreakout replay assumes Binance spot-style `BTC/USDT`, `ETH/USDT`, `SOL/USDT` on `4h` candles.
- Swarm intended replay assumes Binance `BTC/USDT`, `ETH/USDT`, `SOL/USDT` on `1h` candles, matching `one-hour-state-performance.csv` and `market-state-binance-1h.csv`.
- The available 1h Swarm exports are `*/USD`, not `*/USDT`; do not merge them into the Binance USDT label set without making that normalization visible in output.
- The available 37-trade Swarm export is `4h`; do not use it as Stage 4 1h evidence unless the play scope is amended.
- Label timestamps and Freqtrade trade timestamps are already UTC strings with `+00:00`; no local-time conversion is needed.

## Proposed replay output schema

One row per historical trade decision. Recommended CSV/JSON columns:

### Source identity

- `schema_version` — e.g. `allocator_replay.v1`
- `play_id` — `2026-05-20-state-aware-allocator-replay`
- `source_trade_file`
- `source_meta_file`
- `strategy_class`
- `prim_proxy`
- `timeframe`
- `exchange`
- `pair_original`
- `pair`
- `pair_normalized` — boolean
- `trade_id_source` — if available from export
- `trade_row_n` — per-source sequence number
- `dedupe_key`

### Trade facts

- `open_date`
- `close_date`
- `open_rate`
- `close_rate`
- `profit_ratio`
- `profit_pct`
- `profit_abs`
- `trade_duration_min`
- `enter_tag`
- `exit_reason`
- `is_short`
- `min_rate`
- `max_rate`
- `mfe_pct`
- `mae_pct`

### Label alignment

- `label_source_csv`
- `label_timestamp`
- `label_age_seconds`
- `alignment_method`
- `alignment_ok`
- `alignment_warning`

### Market-state labels at entry

- `trend_vs_range`
- `volatility_compression_expansion`
- `relative_strength_vs_btc_eth`
- `reclaim_breakdown`
- `liquidity_sweep_fakeout_proxy`
- `state_key`

### Allocator replay decision

- `score_status`
- `score_bucket`
- `final_score_available`
- `final_score`
- `boost_match_count`
- `filter_match_count`
- `boost_matches_json`
- `filter_matches_json`
- `allocator_decision` — e.g. `boost_research_candidate`, `allow_research_candidate`, `down_weight_research_candidate`, `block_research_candidate`, `research_only_hold`, `research_only_neutral`
- `execution_decision` — always research-only, e.g. `research_only_no_trade`
- `would_have_allowed`
- `would_have_blocked`
- `would_have_down_weighted`
- `would_have_boosted`
- `confidence`
- `decision_reason`
- `caveats_json`
- `paper_or_live_approved` — always `false`
- `places_trades` — always `false`

### Replay diagnostics

- `rules_source_json` — `ai-core/plays/outputs/allocator/strategy_prim_map.json`
- `performance_source_csv` — `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv`
- `score_source_csv` — `data/primitive_scores.csv`
- `replay_generated_at_utc`
- `research_only` — always `true`

## Blockers / risks for later stages

1. **Swarm 1h pair mismatch:** discovered 1h Swarm exports are `BTC/USD`, `ETH/USD`, `SOL/USD`, while labels are Binance `*/USDT`. Decide whether to normalize for research with explicit caveat or require a proper USDT 1h export.
2. **Swarm 1h low sample:** only 3 nonzero 1h trades were found locally, all opening at `2026-03-25 17:00:00+00:00`. That is too small for meaningful allocator replay conclusions.
3. **Swarm 37-trade mismatch:** a 37-trade `YujiSwarmStrategy` export exists, but its meta says `4h`; it should not be used for a `1h` replay without play-scope change or rerun evidence.
4. **Duplicate PivotBreakout exports:** multiple duplicate-ish runs exist for the same 4h windows. Stage 2 should either accept an explicit file list or de-duplicate by trade key and source precedence.
5. **Score layer still UNSCORED/TEST:** mapping says PivotBreakout has missing score row and Swarm composite rows are UNSCORED/TEST. Replay must not invent `final_score` or promote decisions.
6. **State labels have early warmup unknowns:** label files begin with `unknown` dimensions because rolling features need warmup. Replay should hold/neutralize rows with unknown labels rather than treating them as valid bullish/bearish states.
7. **Grouped performance artifacts are not per-trade:** `prim-state-performance.csv` is evidence/rule support, not a trade source. Replay should read actual trades from Freqtrade zips and use performance files only for allocator-rule evidence/caveats.

## Stage 1 conclusion

- Stage 2 can proceed for `YujiPivotBreakoutStrategy` 4h using the Freqtrade backtest zips and `market-state-binance-4h.csv`.
- Stage 4 should be blocked or explicitly caveated until a proper `YujiSwarmStrategy` 1h `*/USDT` export is available, or until Yuji/Claude approves research-only USD→USDT normalization with the known low-n limitation.
