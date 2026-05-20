# PivotBreakout state/orderflow backtest gate design — Stage 1

- Play: `ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md`
- Stage: 1 — Backtest gate design and safe mode contract
- Status: design only; no strategy/code/container changes
- Scope: research-only Freqtrade backtests for `YujiPivotBreakoutStrategy`, `4h`, Binance spot USDT pairs `BTC/USDT`, `ETH/USDT`, `SOL/USDT`

## Decision

Use a separate inert backtest wrapper/derived strategy in Stage 2, rather than modifying the operational meaning of `YujiPivotBreakoutStrategy` directly.

Recommended shape:

```text
YujiPivotBreakoutStrategy                 # baseline, unchanged behavior
YujiPivotBreakoutBacktestGateStrategy     # research-only derived wrapper for this play
```

The wrapper should inherit the existing PivotBreakout indicators/entries/exits, then annotate or suppress `enter_long` after the baseline signal is already calculated. The original strategy must remain the baseline control.

Why this direction is good:

- Preserves a clean unchanged baseline.
- Keeps the experimental gate visibly separate from any paper/live bot class.
- Makes `off` a genuine no-op and easy to parity-test against baseline.
- Allows attribution columns/tags without contaminating the original strategy.

## Hard safety contract

This experiment is **backtest-only**.

Allowed:

- Read local CSV artifacts from this repository.
- Run local throwaway Freqtrade backtests only.
- Write local research outputs under `ai-core/plays/outputs/...` and notes under `ai-core/plays/notes/...`.

Not allowed:

- No paper trading.
- No live trading.
- No active bot config swaps.
- No live container starts/restarts.
- No exchange/API keys.
- No network backfills or downloads.
- No changes to `data/primitive_scores.csv`.
- No invented `final_score`.
- No remote push.

The implementation must refuse to gate unless all backtest-only guards pass.

## Gate modes

Exact mode values:

```text
off
annotation_only
state_block_only
state_block_plus_proxy_danger
```

Default mode:

```text
off
```

### `off`

Contract:

- Default if no flag is provided.
- Does not load gate CSVs.
- Does not add gate-driven entry filters.
- Does not alter `enter_long`, `enter_tag`, exits, ROI, stoploss, protections, timeframe, or pairlist.
- Expected to match `YujiPivotBreakoutStrategy` except for harmless class-name/report metadata if the wrapper class itself is backtested.

### `annotation_only`

Contract:

- Loads local state/proxy CSVs.
- Joins state/proxy fields to each candle by `(pair, timeframe, candle open timestamp)`.
- Adds research annotation columns and entry tags.
- Does **not** block or alter entries.
- Used to prove the wrapper itself does not materially change baseline trade behavior and to create rejected-winner/avoided-loser attribution labels before any gate is applied.

Suggested annotation columns:

```text
pivot_gate_mode
pivot_gate_join_ok
pivot_gate_state_decision
pivot_gate_state_block
pivot_gate_proxy_filtered
pivot_gate_proxy_confirmed
pivot_gate_proxy_confirmation_count
pivot_gate_proxy_filter_count
pivot_gate_reason_codes
pivot_gate_would_block_state_only
pivot_gate_would_block_state_plus_proxy_danger
```

Suggested entry-tag suffixes when `enter_long == 1`:

```text
pb_gate=annotation_only
state=<allocator decision>
state_block=<0|1>
proxy_danger=<0|1>
proxy_confirmed=<0|1>
```

### `state_block_only`

Contract:

- Blocks baseline entries only when the joined state allocator decision is exactly:

```text
block_research_candidate
```

- Does not block `down_weight_research_candidate` in v0.
- Does not require proxy confirmation.
- Keeps annotations for attribution.

Suppression logic:

```text
if baseline enter_long == 1 and allocator_decision == block_research_candidate:
    enter_long = 0
```

### `state_block_plus_proxy_danger`

Contract:

- Blocks baseline entries when either condition is true:

```text
allocator_decision == block_research_candidate
OR orderflow_proxy_filtered == True
```

- Does not block merely because `orderflow_proxy_confirmed == False`.
- Keeps `down_weight_research_candidate` separate and unblocked in v0.
- Keeps proxy confirmation as a quality/attribution tag only.

Suppression logic:

```text
if baseline enter_long == 1 and (
    allocator_decision == block_research_candidate
    or orderflow_proxy_filtered is True
):
    enter_long = 0
```

## Mode flags

Use explicit environment flags for the Stage 2 wrapper. These flags are intentionally noisy so accidental operational use is obvious.

Required mode flag:

```text
YUJI_PIVOT_GATE_MODE=off|annotation_only|state_block_only|state_block_plus_proxy_danger
```

Default if absent:

```text
YUJI_PIVOT_GATE_MODE=off
```

Required enable flag for any non-off mode:

```text
YUJI_PIVOT_GATE_BACKTEST_ONLY=1
```

Required artifact path flags for any non-off Docker backtest mode:

```text
YUJI_PIVOT_GATE_STATE_CSV=/freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv
YUJI_PIVOT_GATE_PROXY_CSV=/freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv
```

Because `freqtrade/docker-compose.yml` mounts only `./user_data` into the container, Stage 2 should stage read-only copies of the already-generated local CSV artifacts under:

```text
freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv
freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv
```

Those staged files must be copies of local repository artifacts, not downloads.

The gate must consume only local CSV artifacts. It must never call network APIs, exchange APIs, databases, or remote storage.

### Preferred non-leaky gate inputs

For actual candle-time gating, prefer these local artifacts:

```text
ai-core/plays/outputs/market-state/market-state-binance-4h.csv
ai-core/plays/outputs/orderflow/features/local-proxy/binance/4h/orderflow-local-proxy-4h.csv
```

The replay CSVs are evidence and attribution references, but they contain completed-trade outcomes. The Stage 2 gate should not need profit/outcome fields to decide whether an entry is allowed. If the proxy replay CSV is used for convenience, implementation must ignore all outcome columns and consume only timestamp/pair/proxy flag fields.

## Join contract

Join keys:

```text
pair
4h candle open timestamp in UTC
```

Expected source columns:

State CSV:

```text
date
exchange
pair
timeframe
state_key
trend_vs_range
volatility_compression_expansion
relative_strength_vs_btc_eth
reclaim_breakdown
liquidity_sweep_fakeout_proxy
```

State allocator decision source:

- If using the replay decision map as a reference, use `allocator_replay_decision` only after matching by candle/pair.
- Better Stage 2 implementation: reproduce the deterministic allocator mapping from state labels to `eligible_boost_research_candidate`, `down_weight_research_candidate`, or `block_research_candidate`, using the same local rules source recorded by the replay tooling.

Proxy feature source:

```text
pair
timeframe
candle_open_ts
feature_name
feature_direction
feature_label
reason_codes
```

Proxy replay/reference fields, if used strictly for non-outcome flags:

```text
candle_open_ts
pair
orderflow_confirmation_count
orderflow_filter_count
orderflow_proxy_reason_codes
orderflow_proxy_filter_codes
orderflow_proxy_confirmed
orderflow_proxy_conflicted
orderflow_proxy_filtered
```

Timestamp normalization:

- Treat all timestamps as UTC.
- Normalize Freqtrade dataframe `date` values to UTC candle-open timestamps.
- Accept only exact 4h candle-open matches.
- Missing join rows must annotate `pivot_gate_join_ok = False` and must not silently become a positive confirmation.

Missing-data behavior:

- `off`: no CSV load; no effect.
- `annotation_only`: missing rows annotate as missing and do not change entries.
- gated modes: missing state/proxy rows should fail safe by **not adding a new block unless the specific block flag is present**, while reporting missing coverage in artifacts. This avoids accidental over-blocking from artifact gaps.

## Backtest command contract

All Stage 3/4 runs must use only this throwaway command form, from `freqtrade/`:

```bash
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting
```

No `docker compose up`, no service restart, no paper/live command.

Baseline command shape:

```bash
cd /home/yuji/Desktop/YujiProject/freqtrade
YUJI_PIVOT_GATE_MODE=off \
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutStrategy \
  --timeframe 4h \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades \
  --export-filename /freqtrade/user_data/backtest_results/pivot-gate-baseline.json
```

Wrapper/off parity command shape:

```bash
cd /home/yuji/Desktop/YujiProject/freqtrade
YUJI_PIVOT_GATE_MODE=off \
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutBacktestGateStrategy \
  --timeframe 4h \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades \
  --export-filename /freqtrade/user_data/backtest_results/pivot-gate-wrapper-off.json
```

Annotation command shape:

```bash
cd /home/yuji/Desktop/YujiProject/freqtrade
YUJI_PIVOT_GATE_MODE=annotation_only \
YUJI_PIVOT_GATE_BACKTEST_ONLY=1 \
YUJI_PIVOT_GATE_STATE_CSV=/freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv \
YUJI_PIVOT_GATE_PROXY_CSV=/freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv \
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutBacktestGateStrategy \
  --timeframe 4h \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades \
  --export-filename /freqtrade/user_data/backtest_results/pivot-gate-annotation-only.json
```

State-only gate command shape:

```bash
cd /home/yuji/Desktop/YujiProject/freqtrade
YUJI_PIVOT_GATE_MODE=state_block_only \
YUJI_PIVOT_GATE_BACKTEST_ONLY=1 \
YUJI_PIVOT_GATE_STATE_CSV=/freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv \
YUJI_PIVOT_GATE_PROXY_CSV=/freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv \
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutBacktestGateStrategy \
  --timeframe 4h \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades \
  --export-filename /freqtrade/user_data/backtest_results/pivot-gate-state-block-only.json
```

State + proxy danger gate command shape:

```bash
cd /home/yuji/Desktop/YujiProject/freqtrade
YUJI_PIVOT_GATE_MODE=state_block_plus_proxy_danger \
YUJI_PIVOT_GATE_BACKTEST_ONLY=1 \
YUJI_PIVOT_GATE_STATE_CSV=/freqtrade/user_data/research/pivot-gate/market-state-binance-4h.csv \
YUJI_PIVOT_GATE_PROXY_CSV=/freqtrade/user_data/research/pivot-gate/orderflow-local-proxy-4h.csv \
docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting \
  --config /freqtrade/user_data/config-binance-usdt.json \
  --strategy YujiPivotBreakoutBacktestGateStrategy \
  --timeframe 4h \
  --pairs BTC/USDT ETH/USDT SOL/USDT \
  --export trades \
  --export-filename /freqtrade/user_data/backtest_results/pivot-gate-state-plus-proxy-danger.json
```

## Output artifacts

Stage 2/3/4 should write local research artifacts only.

Suggested folder:

```text
ai-core/plays/outputs/backtest-gate/pivot-breakout-state-orderflow/2026-05-20/
```

Suggested files:

```text
commands.txt
baseline-summary.csv
wrapper-off-parity.csv
annotation-only-summary.csv
state-block-only-summary.csv
state-plus-proxy-danger-summary.csv
variant-comparison.csv
rejected-winner-avoided-loser-attribution.csv
monthly-distribution.csv
join-coverage.csv
```

Also keep Freqtrade-native exports in local backtest results:

```text
freqtrade/user_data/backtest_results/pivot-gate-*.json
```

Do not replace existing result files unless the filename is play-specific and intentionally rerun.

## Metrics and comparison plan

Compare these variants in order:

1. `baseline` — `YujiPivotBreakoutStrategy`, unchanged.
2. `wrapper_off` — `YujiPivotBreakoutBacktestGateStrategy` with `YUJI_PIVOT_GATE_MODE=off`.
3. `annotation_only` — wrapper annotations/tags only; no blocks.
4. `state_block_only` — block `block_research_candidate` entries only.
5. `state_block_plus_proxy_danger` — block state blocks plus proxy danger/filter flags.

Primary comparison metrics from Freqtrade-native backtest output where available:

```text
total_trades
winning_trades
losing_trades
win_rate
total_profit_abs
total_profit_pct
profit_factor
expectancy
max_drawdown_abs
max_drawdown_pct
sharpe
sortino
calmar
avg_trade_duration
best_pair
worst_pair
exit_reason_distribution
```

Distribution checks:

```text
monthly_profit_abs
monthly_profit_pct
monthly_trade_count
pair_level_profit_abs
pair_level_profit_pct
pair_level_trade_count
```

Required parity checks before judging gates:

- `baseline` vs `wrapper_off`: trade count and metrics should match or any difference must be explained.
- `baseline` vs `annotation_only`: trade count and entries should match or any difference must be explained.
- If annotation changes behavior, stop and fix Stage 2 before running gated conclusions.

## Rejected-winner / avoided-loser attribution

Use the annotation-only run as the attribution baseline because it preserves all baseline trades while tagging which entries each gate would have blocked.

For each annotation-only trade:

```text
state_only_would_reject = pivot_gate_would_block_state_only
state_plus_proxy_would_reject = pivot_gate_would_block_state_plus_proxy_danger
actual_profit = trade profit from Freqtrade export
```

Classify rejected trades:

```text
avoided_loser: would_reject == true and actual_profit <= 0
rejected_winner: would_reject == true and actual_profit > 0
neutral/rejected_flat: would_reject == true and actual_profit == 0, if exact flats appear separately
kept_winner: would_reject == false and actual_profit > 0
kept_loser: would_reject == false and actual_profit <= 0
```

Report by gate mode:

```text
rejected_trade_count
avoided_loser_count
rejected_winner_count
avoided_loss_abs_sum
rejected_profit_abs_sum
net_attribution_abs = avoided_loss_abs_sum - rejected_profit_abs_sum
avoided_loser_profit_pct_sum
rejected_winner_profit_pct_sum
net_attribution_profit_pct
rejected_winner_rate
avoided_loser_rate
```

Important interpretation:

- Attribution explains what the gate removed from baseline.
- True gated backtest metrics remain the authority because blocked entries can alter wallet exposure, timing, protections, and later trade availability.
- Do not claim proxy features are true orderflow; label them `local OHLCV-derived proxy` throughout.

## Stage 2 implementation checklist

Before implementation, verify:

- `YujiPivotBreakoutStrategy` remains unchanged unless a minimal import/export is absolutely required.
- Wrapper defaults to `off`.
- Non-off modes require `YUJI_PIVOT_GATE_BACKTEST_ONLY=1`.
- Non-off modes require local CSV paths to exist.
- Invalid mode raises a clear error before running.
- Any non-backtest/paper/live run with non-off mode raises a clear error.
- No code reads secrets, exchange config keys, URLs, or network resources.
- No code changes active bot compose services or configs.

## Acceptance mapping

- Defines modes `off`, `annotation_only`, `state_block_only`, `state_block_plus_proxy_danger`: yes.
- Defaults to `off` / no behavior change: yes.
- Uses local CSV artifacts only: yes.
- Explicitly backtest-only: yes.
- No paper/live/active bot changes: yes.
- Uses throwaway command only: yes, command form is `docker compose run --rm --entrypoint freqtrade freqtrade-champion backtesting`.
- Defines exact metrics/comparison plan: yes.
- Defines rejected-winner/avoided-loser attribution: yes.
