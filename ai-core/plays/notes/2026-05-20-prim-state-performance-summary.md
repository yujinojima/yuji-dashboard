# Prim-state performance summary — Stage 4

Consolidates Stage 2 and Stage 3 grouped backtest outputs into one normalized research matrix. This does **not** promote any primitive or strategy; every row remains `promotion_decision=none_research_only` and `allocator_action=research_evidence_only`.

## Outputs

- Consolidated CSV: `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv`
- Source Stage 2 CSV: `ai-core/plays/outputs/market-state-performance/pivot-breakout-4h-state-performance.csv`
- Source Stage 3 CSV: `ai-core/plays/outputs/market-state-performance/one-hour-state-performance.csv`
- Generated at UTC: `2026-05-20T02:50:23Z`

## Coverage

| Strategy | Timeframe | Timerange scope | Aggregate trades | Aggregate profit % | Source |
|---|---:|---|---:|---:|---|
| `YujiPivotBreakoutStrategy` | `4h` | 8 walk windows plus `ALL_WINDOWS` aggregate | 168 | 83.6255 | `stage2_pivot_breakout_4h` |
| `YujiSwarmStrategy` | `1h` | 20250101-20260409 | 37 | 9.1198 | `stage3_one_hour_swarm` |

## Candidate state boosters / positive-fit buckets

These are candidate weighting/eligibility ideas only. They need Stage 5 review and more validation before allocator code.

| Strategy | TF | Dimension | Label | Trades | Profit % | PF | Win % | Note |
|---|---:|---|---|---:|---:|---:|---:|---|
| `YujiPivotBreakoutStrategy` | `4h` | `liquidity_sweep_fakeout_proxy` | `upside_breakout` | 39 | 82.8347 | 4.8698 | 87.18 | candidate_boost_when_state_matches |
| `YujiPivotBreakoutStrategy` | `4h` | `liquidity_sweep_fakeout_proxy` | `upside_sweep_reject` | 59 | 21.2938 | 1.2977 | 69.49 | candidate_boost_when_state_matches |
| `YujiPivotBreakoutStrategy` | `4h` | `reclaim_breakdown` | `none` | 159 | 60.6481 | 1.2791 | 69.18 | candidate_boost_when_state_matches |
| `YujiPivotBreakoutStrategy` | `4h` | `relative_strength_vs_btc_eth` | `inline` | 39 | 34.4772 | 2.0203 | 79.49 | candidate_boost_when_state_matches |
| `YujiPivotBreakoutStrategy` | `4h` | `relative_strength_vs_btc_eth` | `outperform` | 39 | 29.8392 | 1.6012 | 66.67 | candidate_boost_when_state_matches |
| `YujiPivotBreakoutStrategy` | `4h` | `relative_strength_vs_btc_eth` | `strong_underperform` | 21 | 20.8067 | 1.9691 | 76.19 | candidate_boost_when_state_matches |
| `YujiPivotBreakoutStrategy` | `4h` | `trend_vs_range` | `trend_up` | 137 | 73.9192 | 1.4128 | 70.80 | candidate_boost_when_state_matches |
| `YujiPivotBreakoutStrategy` | `4h` | `volatility_compression_expansion` | `normal_vol` | 92 | 94.3385 | 2.0711 | 76.09 | candidate_boost_when_state_matches |
| `YujiPivotBreakoutStrategy` | `4h` | `volatility_compression_expansion` | `high_vol` | 10 | 10.6601 | 1.9376 | 80.00 | candidate_boost_when_state_matches |
| `YujiSwarmStrategy` | `1h` | `reclaim_breakdown` | `none` | 32 | 10.8039 | 1.4483 | 75.00 | candidate_boost_when_state_matches |
| `YujiSwarmStrategy` | `1h` | `relative_strength_vs_btc_eth` | `outperform` | 16 | 7.1916 | 1.6345 | 75.00 | candidate_boost_when_state_matches |
| `YujiSwarmStrategy` | `1h` | `trend_vs_range` | `trend_up` | 28 | 18.7770 | 2.2928 | 82.14 | candidate_boost_when_state_matches |
| `YujiSwarmStrategy` | `1h` | `volatility_compression_expansion` | `normal_vol` | 21 | 17.1696 | 3.1106 | 85.71 | candidate_boost_when_state_matches |

## Candidate avoid/filter buckets

These buckets are negative or weak enough to consider as avoid/weight-down candidates, not hard rules yet.

| Strategy | TF | Dimension | Label | Trades | Profit % | PF | Win % | Note |
|---|---:|---|---|---:|---:|---:|---:|---|
| `YujiPivotBreakoutStrategy` | `4h` | `liquidity_sweep_fakeout_proxy` | `none` | 70 | -20.5030 | 0.8384 | 61.43 | candidate_filter_or_weight_down |
| `YujiPivotBreakoutStrategy` | `4h` | `relative_strength_vs_btc_eth` | `underperform` | 16 | -9.1706 | 0.7081 | 56.25 | candidate_filter_or_weight_down |
| `YujiPivotBreakoutStrategy` | `4h` | `volatility_compression_expansion` | `expansion` | 26 | -17.4263 | 0.7216 | 53.85 | candidate_filter_or_weight_down |
| `YujiPivotBreakoutStrategy` | `4h` | `volatility_compression_expansion` | `compression` | 40 | -3.9468 | 0.9316 | 65.00 | candidate_filter_or_weight_down |
| `YujiSwarmStrategy` | `1h` | `liquidity_sweep_fakeout_proxy` | `none` | 28 | -6.8769 | 0.7744 | 64.29 | candidate_filter_or_weight_down |
| `YujiSwarmStrategy` | `1h` | `relative_strength_vs_btc_eth` | `underperform` | 10 | -5.6982 | 0.5538 | 60.00 | candidate_filter_or_weight_down |
| `YujiSwarmStrategy` | `1h` | `volatility_compression_expansion` | `expansion` | 13 | -12.3464 | 0.4475 | 46.15 | candidate_filter_or_weight_down |

## Interpretation for allocator design

- `YujiPivotBreakoutStrategy` / `structural-pivot-breakout` shows its clearest positive fit in `normal_vol`, `upside_breakout`, `trend_up`, and relative-strength `inline`/`outperform` buckets across the Stage 2 multi-window 4h evidence.
- `YujiPivotBreakoutStrategy` looks weaker in `compression`, `expansion`, `underperform`, and `liquidity_sweep_fakeout_proxy=none` buckets; these are candidate weight-down/filter states, not hard kills.
- `YujiSwarmStrategy` / `ema-pullback-dynamic-support+mtf-momentum-alignment` shows a plausible positive fit in `trend_up`, `normal_vol`, and `relative_strength_vs_btc_eth=outperform` on 1h.
- `YujiSwarmStrategy` looks weak in `range`, `expansion`, and `underperform` buckets; this matches the strategy hypothesis that it wants aligned trend/momentum rather than chop or expanded/late-volatility conditions.

## Low-confidence buckets

- Consolidated low-n rows: 959 / 1,051 using each source artifact threshold (`low_n_flag=true`).
- Most `state_key` rows are low-n by construction because the five labels create sparse combinations.
- Per-pair and per-window buckets should be treated as diagnostics, not allocator rules, until sample size improves.
- Buckets with `trades < 10`, single-pair concentration, or `profit_factor=inf` from no losses should be confidence-penalized rather than boosted aggressively.

## Blocked data needs / diagnostic gaps

- Exit-path diagnostics remain incomplete: `premature_exit_pct`, `missed_continuation_pct`, and `force_exit_refine` are `not_available` in the grouped artifacts.
- `mfe_pct`, `mae_pct`, and `mfe_capture_pct` are approximated from exported trade `min_rate`/`max_rate`, not full intratrade path analytics.
- Sharpe, drawdown, profit factor, and monthly return are bucket-level trade-sequence approximations; they are not exact Freqtrade portfolio-equity metrics per state.
- More 1h windows/strategies are needed before comparing `YujiSwarmStrategy` against `YujiSmartMoneyStrategy` or making allocator-level choices.
- SOL local 1h history starts later than BTC/ETH, so 1h cross-pair evidence remains uneven before 2025.

## Next allocator design steps

1. Stage 5 should review this matrix and decide whether allocator implementation is ready or more grouped tests are needed.
2. Draft an allocator rule that starts conservative: `state_weight = quality_score_weight × state_fit_weight × confidence_weight`.
3. Require implemented strategy mapping, non-rejected primitive status, minimum state trades, non-catastrophic drawdown, and confidence penalties before any state boost.
4. Keep `data/primitive_scores.csv` / locked `final_score` as the ranking layer; do not blend exit diagnostics or state fit directly into `final_score`.
5. Before paper/live testing, require explicit approval for strategy class, config, dry-run/live mode, stake/wallet size, kill-switches, and any container changes.

## Pros, current direction, recommended next move

- Pros: the consolidated matrix puts 4h breakout and 1h swarm evidence into one normalized shape while preserving low-n flags, approximations, and explicit unavailable diagnostics.
- Current direction: use this as research evidence for state-aware allocator design, not as a promotion or execution signal.
- Recommended next move: stop here for Codex Stage 4 and let Claude/OpenClaw run Stage 5 allocator readiness review.
