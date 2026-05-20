# PivotBreakout paper observation logging plan — 2026-05-21

- Play: `ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md`
- Stage: 3 — Observation logging plan
- Status: logging design only; no paper/live process launched.

## Scope and safety boundary

This note designs how paper/dry-run observations should be logged **if Yuji later approves launch**.

This stage does not:

- start paper/dry-run trading
- start live trading
- start, stop, or restart containers
- swap active configs
- use exchange/API keys
- run network backfills/downloads
- change sizing or filtering based on quality tiers
- place or simulate new trades outside a later approved dry-run process
- push remotely

Quality tiers remain observation labels only. They are not execution approval, not filters, not sizing controls, and not a replacement for the locked `final_score` process.

## Logging objective

The first paper phase should answer one question:

```text
Does the historical A+/A/B vs C/D quality separation persist forward in paper conditions while the baseline PivotBreakout signal path remains unchanged?
```

Recommended posture:

```text
YujiPivotBreakoutStrategy 4h baseline signal
→ BTC/USDT, ETH/USDT, SOL/USDT dry-run/paper trades if later approved
→ assign A+/A/B/C/D quality tier at signal/entry time
→ attach TradingView/manual market context where available
→ review outcomes by tier without blocking or resizing trades
```

## Proposed output files

Create these only when paper launch is later approved and the runbook says where/how to write them.

| File | Format | Purpose |
|---|---|---|
| `ai-core/plays/outputs/paper/pivot-paper-signals.csv` | CSV append log | One row per observed PivotBreakout signal / potential entry candle. |
| `ai-core/plays/outputs/paper/pivot-paper-trades.csv` | CSV append log | One row per paper trade lifecycle record, joined to its signal/tier when possible. |
| `ai-core/plays/outputs/paper/pivot-paper-quality-tier-summary.csv` | CSV regenerated report | Tier-level aggregate outcomes for A+/A/B/C/D. |
| `ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl` | JSONL append log | TradingView/manual observation entries based on the existing template. |
| `ai-core/plays/outputs/paper/pivot-paper-review-YYYY-MM-DD.md` | Markdown | Human-readable daily/weekly review notes. |
| `freqtrade/user_data/logs/pivot-paper-draft.log` | Freqtrade/runtime log | Runtime log path candidate if Stage 4 runbook approves it. |
| `freqtrade/user_data/tradesv3.pivot-paper-draft.sqlite` | SQLite | Separate dry-run database from Stage 2 draft config if later launched. |

Directory rule:

```text
ai-core/plays/outputs/paper/
```

should be created only by a later approved implementation/runbook step, not by this design stage.

## Signal log fields

`pivot-paper-signals.csv` should contain one row per baseline signal / candidate entry candle.

Required identity fields:

```text
run_id
config_path
strategy_class
timeframe
pair
signal_id
signal_source
signal_detected_at_utc
candle_open_time_utc
candle_close_time_utc
candle_closed
paper_or_live_approved
research_only
```

Recommended values for this play:

```text
strategy_class = YujiPivotBreakoutStrategy
timeframe = 4h
pair in BTC/USDT, ETH/USDT, SOL/USDT
signal_source = freqtrade_dry_run_or_manual_reconciliation
paper_or_live_approved = false until final approval, true only inside approved paper run metadata
research_only = true
```

PivotBreakout signal fields:

```text
pivot_breakout_signal_present
breakout_level
entry_signal_name
entry_tag
current_price
close_price
volume
```

State / allocator fields:

```text
trend_vs_range
volatility_compression_expansion
relative_strength_vs_btc_eth
reclaim_breakdown
liquidity_sweep_fakeout_proxy
state_key
allocator_decision
allocator_confidence
allocator_decision_reason
would_have_allowed
would_have_blocked
would_have_down_weighted
would_have_boosted
```

Local proxy fields:

```text
local_proxy_join_ok
local_proxy_timestamp_utc
local_proxy_confirmation_count
local_proxy_filter_count
local_proxy_reason_codes
local_proxy_filter_codes
local_proxy_confirmed
local_proxy_filtered
local_proxy_conflicted
local_proxy_feature_snapshot_json
```

Use the honest label `local_proxy`, not `true_orderflow`. These are OHLCV-derived approximations.

Quality-tier fields:

```text
quality_tier
quality_tier_rank
quality_tier_reason_codes
quality_tier_caveats
state_quality_component
proxy_quality_component
quality_tier_contract_version
```

Score-boundary fields:

```text
score_status
score_bucket
final_score_read_only
final_score_source
final_score_recomputed
```

Required value:

```text
final_score_recomputed = false
```

Operational/safety fields:

```text
dry_run
active_config_touched
exchange_api_key_used
network_backfill_used
notes
```

Required values for an approved paper run:

```text
dry_run = true
active_config_touched = false
exchange_api_key_used = false unless separately approved and never committed
network_backfill_used = false
```

## Trade lifecycle log fields

`pivot-paper-trades.csv` should contain one row per paper trade update or one finalized row per closed paper trade. The preferred pattern is one finalized row per closed trade plus optional interim status snapshots if Stage 4 wants them.

Required trade identity fields:

```text
run_id
trade_id
signal_id
pair
timeframe
strategy_class
config_path
db_path
opened_at_utc
closed_at_utc
status
```

Paper execution fields:

```text
entry_rate
exit_rate
stake_amount
amount
fee_open
fee_close
max_open_trades_at_entry
open_trade_count_at_entry
exit_reason
entry_tag
exit_tag
```

Outcome fields:

```text
profit_abs
profit_pct
trade_duration_minutes
mfe_pct
mae_pct
is_win
```

Joined signal/tier fields:

```text
quality_tier_at_entry
quality_tier_rank_at_entry
quality_tier_reason_codes_at_entry
allocator_decision_at_entry
local_proxy_confirmation_count_at_entry
local_proxy_filter_count_at_entry
local_proxy_confirmed_at_entry
local_proxy_filtered_at_entry
local_proxy_conflicted_at_entry
tradingview_observation_id
manual_context_available
```

Safety fields:

```text
dry_run
paper_only
live_order_id_present
```

Required values:

```text
dry_run = true
paper_only = true
live_order_id_present = false
```

## Manual TradingView observation integration

Use the existing template as the manual observation source:

```text
ai-core/plays/outputs/observation/pivot-live-observation-template.json
```

Append filled manual entries to:

```text
ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl
```

Each JSONL entry should preserve the template fields:

```text
observed_at_utc
operator
pair
timeframe
tradingview_url_or_chart_id
candle_open_time_utc
candle_close_time_utc
pivot_breakout_signal_present
signal_source
breakout_level
current_price
candle_closed
trend_vs_range
volatility_compression_expansion
relative_strength_vs_btc_eth
reclaim_breakdown
liquidity_sweep_fakeout_proxy
allocator_decision
would_have_allowed
would_have_blocked
would_have_down_weighted
would_have_boosted
local_proxy_confirmation_count
local_proxy_filter_count
local_proxy_reason_codes
local_proxy_filter_codes
local_proxy_confirmed
local_proxy_filtered
local_proxy_conflicted
quality_tier
quality_tier_reason_codes
manual_notes
research_only
paper_or_live_approved
```

Additional paper-link fields to add when available:

```text
manual_observation_id
run_id
signal_id
trade_id
chart_timeframe_confirmed
operator_confidence
stale_context_warning
```

Required safety values:

```text
research_only = true
paper_or_live_approved = false before approval packet acceptance
```

After an approved dry-run starts, `paper_or_live_approved` may only mean the paper process was approved. It must not imply live trading approval. If needed, split into:

```text
paper_approved = true
live_approved = false
```

## Quality-tier assignment

Use the contract from:

```text
ai-core/plays/notes/2026-05-21-pivot-quality-tier-contract.md
```

Tier mapping:

| Tier | Meaning in paper log | Execution implication |
|---|---|---|
| A+ | allocator boost + local proxy confirmed + no danger | Observe only; no size boost. |
| A | strong state/proxy but not perfect | Observe only; no size boost. |
| B | normal or down-weight rescued by proxy confirmation | Observe only; normal baseline paper behavior. |
| C | mixed / incomplete / uncertain | Observe only; do not auto-block. |
| D | state block or local proxy danger | Observe only; do not auto-block without later approval. |

Tie-breaker order:

```text
D → C → A+ → A → B → C fallback
```

Mandatory tier caveats to carry into logs:

```text
research_only
non_blocking_observation
local_proxy_not_true_orderflow
final_score_not_recomputed
no_live_approval
```

If paper is later approved, replace `no_paper_live_approval` with clearer split caveats:

```text
paper_approved_for_observation_only
no_live_approval
no_tier_based_filtering_or_sizing_approval
```

## Review cadence

Minimum review cadence if paper is later approved:

1. **Startup sanity review** — after first detected signal or first 24 hours, whichever comes first.
   - Confirm logs are writing.
   - Confirm all rows are `dry_run=true`.
   - Confirm only BTC/USDT, ETH/USDT, SOL/USDT appear.
   - Confirm tiers are populated or missing-tier caveats are explicit.

2. **Daily lightweight review** — once per day while paper is running.
   - New signals by pair and tier.
   - Open paper trades.
   - Closed paper trades and PnL.
   - Any missing joins / stale context warnings.
   - Any kill-switch warnings.

3. **Weekly evidence review** — every 7 calendar days or after at least 10 closed paper trades, whichever comes later.
   - Tier-level trade count.
   - Profit %, profit abs, win rate, average win/loss.
   - MFE/MAE by tier.
   - C/D behavior versus A+/A/B behavior.
   - Whether live-like results support, weaken, or contradict historical tier separation.

4. **Promotion/filtering review** — not before at least 30 calendar days and a meaningful closed-trade sample.
   - No exact sample threshold is approved in this stage.
   - Any tier-based filtering or sizing requires a new explicit approval play.

## Tier summary report fields

`pivot-paper-quality-tier-summary.csv` should be regenerated during daily/weekly review with one row per tier and one `ALL` row.

Required fields:

```text
review_generated_at_utc
run_id
review_start_utc
review_end_utc
quality_tier
trade_count
open_trade_count
closed_trade_count
win_count
loss_count
win_rate
profit_abs_sum
profit_pct_sum
profit_pct_mean
profit_factor_proxy
avg_mfe_pct
avg_mae_pct
max_drawdown_proxy_pct
avg_trade_duration_minutes
missing_manual_context_count
missing_proxy_join_count
local_proxy_danger_count
notes
```

Use `profit_factor_proxy` for log-derived summaries unless directly matching a Freqtrade-native report. Do not present it as a full Freqtrade-native PF unless it is sourced from Freqtrade reports.

## Manual review markdown outline

Each `pivot-paper-review-YYYY-MM-DD.md` should use this outline:

```text
# PivotBreakout paper review — YYYY-MM-DD

## Safety checks
- dry_run confirmed:
- live trading absent:
- approved pairlist only:
- active config untouched:
- secrets absent from artifacts:

## New signals
- by pair:
- by tier:
- missing tier/context rows:

## Paper trades
- open:
- closed:
- notable exits:

## Tier readout
- A+/A/B:
- C:
- D:

## TradingView/manual context
- observations added:
- stale/missing context:
- chart notes:

## Kill-switch watch
- performance:
- behavior:
- data integrity:
- configuration:
- operational:
- scope:

## Current direction

## Recommended next move
```

This matches Yuji's preference for management updates that state pros, current direction, and recommended next move.

## Data joins and IDs

Use deterministic join keys where possible:

```text
pair + timeframe + candle_open_time_utc + strategy_class
```

Recommended IDs:

```text
run_id = pivot-paper-YYYYMMDD-HHMMSS-utc
signal_id = sha256(run_id + pair + timeframe + candle_open_time_utc + entry_tag)
manual_observation_id = sha256(operator + observed_at_utc + pair + timeframe + candle_open_time_utc)
```

Trade joins should prefer Freqtrade trade IDs when available, but the signal/tier join should remain based on pair/timeframe/candle/strategy so manual review can recover from trade ID differences.

## Missing data rules

Fail visibly, not silently:

- Missing state labels → assign `C` unless state block/danger is known; add `state_missing` caveat.
- Missing local proxy join → assign `C` unless state block is known; add `proxy_join_missing` caveat.
- Local proxy danger present → assign `D` even if confirmation is also present.
- Unknown boolean text → parse as false for formulas and add `field_parse_unknown:<field>`.
- Missing manual TradingView context → keep paper row valid and set `manual_context_available=false`.

## Kill-switch watch fields in logs

The logs should include enough information for Stage 4 runbook kill-switch checks:

```text
kill_switch_performance_warning
kill_switch_behavior_warning
kill_switch_data_integrity_warning
kill_switch_configuration_warning
kill_switch_operational_warning
kill_switch_scope_warning
kill_switch_reason_codes
```

These are warning labels only in this stage. Exact stop commands and thresholds belong to Stage 4.

## Acceptance mapping

- Defines files: yes — signal, trade, tier summary, manual JSONL, review markdown, runtime/database candidates.
- Defines fields: yes — signal, trade, manual observation, tier summary, safety, and kill-switch watch fields.
- Defines review cadence: yes — startup, daily, weekly, later promotion/filtering review boundary.
- Integrates quality tiers: yes — uses the Stage 1 quality-tier contract and non-blocking tier mapping.
- Integrates TradingView/manual observation template: yes — uses `pivot-live-observation-template.json` and preserves its fields.
- No execution/no paper/live launch: yes.

## Stage 3 verdict

Stage 3 is complete as a design artifact.

Paper launch is **not approved**.
Live launch is **not approved**.

Recommended next move, only if requested: proceed to Stage 4 to write the operator runbook with explicit dry-run start/stop/status/rollback commands and kill-switch thresholds.
