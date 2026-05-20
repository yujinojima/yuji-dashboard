# PivotBreakout 4h allocator replay — research-only

Generated UTC: `2026-05-20T05:08:51+00:00`

This is an offline historical replay. It does **not** place trades, approve paper/live trading, call an exchange, use the network, change containers, or change Freqtrade strategy behavior.

## Inputs

- Replay tool: `ai-core/tradepractice/tools/state_aware_allocator_replay.py`
- Output CSV: `ai-core/plays/outputs/allocator/replay-pivot-breakout-4h.csv`
- Strategy: `YujiPivotBreakoutStrategy`
- Timeframe: `4h`
- Pairs: `BTC/USDT`, `ETH/USDT`, `SOL/USDT`
- Trade open range: `2022-02-15T04:00:00+00:00` → `2025-10-05T08:00:00+00:00`
- Label source: `ai-core/plays/outputs/market-state/market-state-binance-4h.csv`
- Rules source: `ai-core/plays/outputs/allocator/strategy_prim_map.json`
- Evidence source: `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv`
- Score source: `data/primitive_scores.csv`

Backtest exports replayed with `--dedupe`:

- `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-29-59.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-02.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-06.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-09.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-12.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-15.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-19.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-19_17-30-22.zip`

## Alignment and coverage

- Replayed trades: **168**
- Label alignments OK: **168/168**
- Alignment warnings: **0**
- Alignment method: each trade `open_date` was joined to the nearest non-future 4h market-state label for the same pair; exact candle-open matches were available in this run.
- Score boundary: `YujiPivotBreakoutStrategy` remains `UNSCORED/TEST`; no `final_score` was invented and no paper/live promotion is implied.

## Replay decision counts

- `down_weight_research_candidate`: 86
- `eligible_boost_research_candidate`: 56
- `block_research_candidate`: 21
- `allow_research_candidate`: 5

Confidence counts:

- `low`: 56
- `low_medium`: 112

## Outcome comparison

| Group | Trades | Profit % sum | Win rate | Profit factor proxy | Drawdown proxy | Winners retained |
|---|---:|---:|---:|---:|---:|---:|
| Baseline all trades | 168 | 83.63% | 70.24% | 1.38 | 24.32% | 100.00% |
| Allocator allowed/boosted | 61 | 110.03% | 81.97% | 4.12 | 9.03% | 42.37% |
| Allocator blocked | 21 | -32.02% | 42.86% | 0.47 | 37.60% | 7.63% |
| Allocator down-weighted | 86 | 5.61% | 68.60% | 1.05 | 30.80% | 50.00% |
| Blocked + down-weighted | 107 | -26.41% | 63.55% | 0.86 | 49.50% | 57.63% |

Metric notes:

- `Profit % sum` is the sum of exported Freqtrade `profit_ratio * 100` across trades, not portfolio-compounded equity.
- `Profit factor proxy` is gross winning trade profit divided by absolute gross losing trade profit from exported trade outcomes.
- `Drawdown proxy` is max peak-to-trough decline of sequential cumulative trade `profit_ratio`; it is a trade-sequence proxy, not full Freqtrade equity drawdown.
- `Winners retained` is group winning trades divided by baseline winning trades (118 baseline winners).

## Interpretation

The historical replay is directionally supportive for a future **backtest-only** gate test, but not for paper/live trading.

Pros of what the replay found:

- The allocator-allowed/boosted group had higher profit (**110.03%** vs **83.63%** baseline) despite taking only **61/168** trades.
- Allowed/boosted trades improved win rate (**81.97%** vs **70.24%**) and profit factor proxy (**4.12** vs **1.38**).
- Blocked trades were strongly negative (**-32.02%**, PF proxy **0.47**), which supports the filter thesis.
- Blocked + down-weighted trades were net negative (**-26.41%**, PF proxy **0.86**), while allowed/boosted trades carried the result.

Important caveats:

- Winner retention for the allowed/boosted set is only **42.37%** of baseline winners, so a hard gate could discard many winners even while improving quality metrics.
- Down-weighted trades were slightly positive on their own (**+5.61%**) but weak quality (PF proxy **1.05**); this supports weight reduction more than a hard block.
- All decisions remain low/low-medium confidence because the score layer is `UNSCORED/TEST` and state-bucket evidence has low-n/partial diagnostics caveats.
- This replay uses split-window exported backtests and a trade-sequence drawdown proxy; it should be validated inside a true backtest-only integration before any operational use.

## Recommendation

Current direction: proceed to the planned checkpoint after Swarm evidence is handled; for PivotBreakout specifically, this replay earns a **research-only backtest-gate experiment**, not paper/live approval.

Recommended next move after this stage/play sequence: test an inert backtest-only gate variant where `block_research_candidate` suppresses entries and `down_weight_research_candidate` is evaluated separately as either a size scalar or no-op attribution bucket. Do not enable dry-run/paper/live gating without explicit approval.

