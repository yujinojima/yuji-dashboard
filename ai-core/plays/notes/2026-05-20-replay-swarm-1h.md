# Swarm 1h allocator replay — research-only

Generated UTC: `2026-05-20T05:26:07+00:00`

This is an offline historical replay. It does **not** place trades, approve paper/live trading, call an exchange, use the network, change containers, or change Freqtrade strategy behavior.

## Inputs

- Replay tool: `ai-core/tradepractice/tools/state_aware_allocator_replay.py`
- Output CSV: `ai-core/plays/outputs/allocator/replay-swarm-1h.csv`
- Strategy: `YujiSwarmStrategy`
- Target timeframe: `1h`
- Original exported pairs: `BTC/USD`, `ETH/USD`, `SOL/USD`
- Label-join pairs after explicit research normalization: `BTC/USDT`, `ETH/USDT`, `SOL/USDT`
- Trade open range: `2026-03-25T17:00:00+00:00` → `2026-03-25T17:00:00+00:00`
- Label source: `ai-core/plays/outputs/market-state/market-state-binance-1h.csv`
- Rules source: `ai-core/plays/outputs/allocator/strategy_prim_map.json`
- Evidence source: `ai-core/plays/outputs/market-state-performance/prim-state-performance.csv`
- Score source: `data/primitive_scores.csv`

Backtest exports requested with `--dedupe --normalize-usd-to-usdt`:

- `freqtrade/user_data/backtest_results/backtest-result-2026-05-18_15-35-10.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-18_15-35-27.zip`
- `freqtrade/user_data/backtest_results/backtest-result-2026-05-18_16-25-44.zip`

After de-duplication, the output contains the three unique nonzero exported trades from `2026-05-18_15-35-10`; the second nonzero file is duplicate-equivalent, and `16-25-44` has no trades.

## Alignment and coverage

- Replayed trades: **3**
- Label alignments OK: **3/3**
- Alignment warnings: **3**
  - `normalized USD quote to USDT label pair for research-only replay`
- Pair-normalized rows: **3/3**
- Alignment method: each trade `open_date` was joined to the nearest non-future 1h market-state label for the same normalized pair.
- Score boundary: `YujiSwarmStrategy` remains `UNSCORED/TEST`; no composite `final_score` was invented and no paper/live promotion is implied.

## Replay decision counts

- `down_weight_research_candidate`: 3

Confidence counts:

- `low`: 3

## Outcome comparison

| Group | Trades | Profit % sum | Win rate | Profit factor proxy | Drawdown proxy | Winners retained |
|---|---:|---:|---:|---:|---:|---:|
| Baseline all trades | 3 | -10.33% | 0.00% | 0.00 | 10.33% | n/a |
| Allocator allowed/boosted | 0 | 0.00% | n/a | n/a | 0.00% | n/a |
| Allocator blocked | 0 | 0.00% | n/a | n/a | 0.00% | n/a |
| Allocator down-weighted | 3 | -10.33% | 0.00% | 0.00 | 10.33% | n/a |
| Blocked + down-weighted | 3 | -10.33% | 0.00% | 0.00 | 10.33% | n/a |

Metric notes:

- `Profit % sum` is the sum of exported Freqtrade `profit_ratio * 100` across trades, not portfolio-compounded equity.
- `Profit factor proxy` is gross winning trade profit divided by absolute gross losing trade profit from exported trade outcomes.
- `Drawdown proxy` is max peak-to-trough decline of sequential cumulative trade `profit_ratio`; with only three trades it is especially fragile.
- `Winners retained` is not applicable here because the baseline sample has zero winning trades.

## Low-n and single-window limitations

- This replay has only **3 unique trades**. It is a smoke/attribution check, not statistically meaningful evidence.
- All three trades opened at the same timestamp: `2026-03-25T17:00:00+00:00`, so this is effectively a single market-state snapshot, not a multi-window replay.
- All three exported pairs were `*/USD` and were normalized to `*/USDT` solely to join against the available Binance label files. This is visible in the CSV via `pair_original`, `pair`, `pair_normalized`, and `alignment_warning`.
- The stronger 37-trade local `YujiSwarmStrategy` export found during inventory is `4h`, not `1h`; it was intentionally not used for this Stage 4 1h replay.
- The Swarm composite proxy remains `UNSCORED/TEST`; no final score was synthesized.

## Interpretation

The replay is directionally consistent with caution: all three trades lost money and all three were classified as `down_weight_research_candidate`. However, because n=3, one timestamp, and USD→USDT normalization are involved, this does **not** validate a Swarm 1h state gate.

Pros of the result:

- The allocator did not produce any allow/boost recommendations on this tiny losing sample.
- The down-weight bucket captured all available losses in the local 1h Swarm sample.
- The output schema and timestamp alignment path worked for Swarm 1h, including explicit pair-normalization diagnostics.

Current direction: treat this as a tooling/coverage pass only. The right next evidence step is not paper/live gating; it is finding or generating a proper `YujiSwarmStrategy` 1h `*/USDT` backtest export across the intended 2025-2026 window, then replaying again.

Recommended next move after this stage/play sequence: at checkpoint, mark Swarm 1h replay evidence as **insufficient/blocked by low-n input**, while PivotBreakout 4h can be considered for a research-only backtest-gate experiment.
