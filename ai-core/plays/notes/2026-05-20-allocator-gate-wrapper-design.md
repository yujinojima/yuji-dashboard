# Allocator gate wrapper design — Stage 4

Play: `ai-core/plays/2026-05-20-state-aware-allocator-prototype.md`  
Stage: 4 — Backtest gate wrapper design  
Status: design-only; no live code integration; no trading action; no container change; no network.

## Purpose

Design a conservative path for using the research-only state-aware allocator as a gate around future backtests, dry-runs, or eventual Freqtrade entry logic.

The allocator should remain a decision/reporting brain first:

```text
market-state labels
+ strategy/prim mapping
+ prim-state evidence
+ primitive score layer
→ allow / boost / down-weight / block recommendation
→ append explainable decision log
→ no trade unless separately approved
```

## Current evidence posture

Stage 3 generated current/latest Binance `4h` and `1h` recommendations:

- boost: 0
- allow: 0
- down-weight: 2
- block: 2
- hold: 2

Every decision was low-confidence and `UNSCORED/TEST`, so the correct posture is conservative: use the allocator for observability and backtest analysis before any entry suppression affects live or paper execution.

## Non-negotiable safety boundary

This design does **not** approve:

- live trading
- paper/dry-run trading
- container starts/restarts
- Freqtrade config swaps
- exchange interaction
- API/network calls
- strategy-code entry blocking in a running bot
- promotion of any strategy or primitive

The allocator output remains `none_research_only` until Yuji explicitly approves a later mode.

## Recommended conservative integration ladder

### Option A — Offline pre-backtest report gate (recommended next)

**What it does**

Before running a backtest, call:

```bash
python3 ai-core/tradepractice/tools/state_aware_allocator.py \
  --json-out ai-core/plays/outputs/allocator/state-aware-allocator-decisions.json \
  --markdown-out ai-core/plays/notes/2026-05-20-state-aware-allocator-report.md \
  --stdout-format none
```

Then a human or wrapper script reads the decision file and decides whether a candidate backtest should be run, skipped, or tagged as hostile-state research.

**Pros**

- Completely outside Freqtrade execution.
- No strategy-code mutation.
- Easy to audit: one JSON + one markdown artifact.
- Works with current Stage 2/3 tool.
- Lowest operational risk.

**Limits**

- Does not gate individual historical entries inside a backtest.
- Only reflects latest/current state labels unless extended to historical replay.

**Recommendation**

Use this as the first wrapper. It is enough for Stage 5 review and avoids creating false confidence from untested live gating.

### Option B — Post-backtest attribution wrapper

**What it does**

Run a normal Freqtrade backtest unchanged, export trades, then join each trade's open timestamp to historical market-state labels and allocator rules. Produce columns like:

- `allocator_replay_decision`
- `allocator_replay_confidence`
- `state_key_at_entry`
- `boost_match_count`
- `filter_match_count`
- `would_have_blocked`
- `would_have_down_weighted`
- `actual_trade_profit_pct`

**Pros**

- Still inert: does not change entries or exits.
- Measures counterfactual value before gating affects results.
- Can answer: “Would the allocator have reduced bad trades or filtered winners too?”
- Best bridge from current evidence to actual gate design.

**Limits**

- Requires historical replay logic, not just current/latest labels.
- Needs careful timestamp alignment by pair and timeframe.
- May expose low-n overfitting if evaluated too narrowly.

**Recommendation**

Build this before any real entry blocking. A good acceptance gate would be: allocator replay improves drawdown or profit factor across multiple windows without deleting most winners.

### Option C — Backtest-only strategy wrapper / inert mixin

**What it does**

Add a Freqtrade strategy mixin or wrapper that can run only in an explicitly backtest-tagged research mode. It would annotate entry signals with allocator state and optionally mask entries **only when** a config flag says research backtest gating is enabled.

Required hard guards:

```python
ALLOCATOR_GATE_MODE = "off"  # allowed: off, annotate_only, backtest_gate_only
ALLOCATOR_REQUIRE_RESEARCH_ENV = True
ALLOCATOR_ALLOW_LIVE = False
ALLOCATOR_ALLOW_DRY_RUN = False  # keep false until explicit approval
```

**Pros**

- Can test true entry suppression in Freqtrade backtests.
- Keeps annotation mode separate from gate mode.
- Can preserve original signals for A/B comparison.

**Limits / risks**

- Touches strategy code, so accidental activation risk rises.
- Needs strong runtime guards to prevent dry-run/live usage.
- Should not be merged into active bot configs until Stage 5+ approval.

**Recommendation**

Do **not** implement yet. Only consider after Option B proves the allocator would have helped historically.

### Option D — Dry-run/paper gate

**What it does**

Allocator decisions influence a Freqtrade dry-run/paper bot before entries are placed.

**Recommendation**

Not approved. This requires a separate operator approval with exact strategy, config, wallet/stake, kill-switches, logging destination, and rollback process.

### Option E — Live gate

**Recommendation**

Explicitly out of scope. Do not design implementation details beyond approval requirements and kill-switches. Live integration should only happen after repeated backtest replay, dry-run stability, and operator sign-off.

## Proposed wrapper contract

Any wrapper should produce an append-only decision object per evaluated strategy/pair/timeframe:

```json
{
  "schema_version": "allocator_gate_event.v1",
  "event_ts_utc": "2026-05-20T00:00:00Z",
  "mode": "pre_backtest_report|post_backtest_replay|annotate_only|backtest_gate_only",
  "research_only": true,
  "strategy_class": "YujiPivotBreakoutStrategy",
  "prim_proxy": "structural-pivot-breakout",
  "pair": "BTC/USDT",
  "timeframe": "4h",
  "label_timestamp": "2026-04-08 16:00:00+00:00",
  "state_key": "range|expansion|underperform|none|none",
  "current_state": {
    "trend_vs_range": "range",
    "volatility_compression_expansion": "expansion",
    "relative_strength_vs_btc_eth": "underperform",
    "reclaim_breakdown": "none",
    "liquidity_sweep_fakeout_proxy": "none"
  },
  "score_bucket": "UNSCORED",
  "mode_from_score_layer": "TEST",
  "final_score": null,
  "allocator_decision": "down_weight_research_candidate",
  "execution_decision": "research_only_no_trade",
  "would_block_entry": false,
  "would_down_weight_entry": true,
  "confidence": "low",
  "boost_match_count": 0,
  "filter_match_count": 3,
  "low_n_flags": ["volatility_compression_expansion=expansion"],
  "reason": "At least one current label matches a candidate filter/weight-down state.",
  "approval_boundary": "none_research_only"
}
```

## Logging requirements

### Required files

Use local append-only artifacts under allocator outputs, never `.env`, secrets, or exchange files:

- `ai-core/plays/outputs/allocator/state-aware-allocator-decisions.json`
- `ai-core/plays/outputs/allocator/allocator-gate-events.jsonl`
- `ai-core/plays/notes/YYYY-MM-DD-state-aware-allocator-report.md`

### Required fields per event

Every gate/replay event must include:

- `schema_version`
- `event_ts_utc`
- `mode`
- `research_only`
- `strategy_class`
- `prim_proxy`
- `pair`
- `timeframe`
- `label_timestamp`
- `state_key`
- all five state dimensions
- `score_bucket`
- `score_mode`
- `final_score` or `null`
- `final_score_available`
- `allocator_decision`
- `execution_decision`
- `would_allow_research_gate`
- `would_block_entry`
- `would_down_weight_entry`
- `confidence`
- `boost_matches`
- `filter_or_weight_down_matches`
- `low_n_caveats`
- `diagnostics_caveats`
- `decision_reason`
- `promotion_decision`
- `paper_or_live_trading_approved=false`
- `places_trades=false`
- `changes_containers=false`
- source paths and git commit hash if available

### Audit rules

- Log the original strategy signal separately from allocator outcome.
- Never overwrite historical JSONL events; append only.
- Include enough detail to reproduce the decision from local files.
- Keep score-layer and state-fit-layer fields separate; do not blend state fit into `final_score`.
- Preserve low-n, incomplete diagnostics, and stale-label warnings.
- If a row is missing from `primitive_scores.csv`, log `score_bucket=UNSCORED`, `score_mode=TEST`, `final_score=null`.

## Kill-switch fields

Any future wrapper config must expose explicit kill-switches, defaulting to safe/off:

```yaml
allocator_gate:
  enabled: false
  mode: "off"                  # off | pre_backtest_report | post_backtest_replay | annotate_only | backtest_gate_only
  research_only: true
  allow_live: false
  allow_dry_run: false
  allow_container_changes: false
  require_operator_approval: true
  require_clean_git_commit: true
  fail_closed_on_missing_labels: true
  fail_closed_on_missing_score_row: true
  fail_closed_on_unknown_state: true
  fail_closed_on_stale_labels: true
  max_label_age_hours:
    "1h": 6
    "4h": 24
  min_confidence_to_allow: "medium"
  min_state_bucket_trades: 10
  require_score_bucket_not_unscored: true
  require_final_score_available: true
  block_on_force_exit_refine: true
  block_on_low_n: false          # false for research replay; true may be tested later
  emergency_disable_file: "ai-core/plays/outputs/allocator/ALLOCATOR_GATE_DISABLED"
  decision_log_jsonl: "ai-core/plays/outputs/allocator/allocator-gate-events.jsonl"
```

### Emergency behavior

The gate must immediately return to pass-through/annotate-only or stop research gating if any of these are true:

- `enabled=false`
- `mode=off`
- emergency disable file exists
- labels are missing/stale/unknown and `fail_closed_on_*` is true
- score row is missing while `require_score_bucket_not_unscored=true`
- `allow_live=false` and runtime reports live mode
- `allow_dry_run=false` and runtime reports dry-run mode
- output/log path cannot be written
- allocator tool errors or emits invalid JSON

For live/paper contexts, the safe default is **do not enter new trades** unless separately approved. For research backtests, the safe default is **annotate only** unless the run is explicitly marked `backtest_gate_only`.

## Approval boundaries before paper/live

Before paper/dry-run or live use, Yuji must explicitly approve all of the following in writing:

1. **Mode:** dry-run/paper or live.
2. **Strategy class(es):** exact names, e.g. `YujiPivotBreakoutStrategy`, `YujiSwarmStrategy`.
3. **Config file(s):** exact Freqtrade config paths.
4. **Pairs and timeframes:** exact universe and label sources.
5. **Stake/wallet limits:** stake amount, max open trades, daily loss cap, max drawdown cap.
6. **Kill-switch policy:** emergency disable file path, max stale-label age, failure behavior.
7. **Allocator threshold policy:** minimum confidence, handling of `UNSCORED/TEST`, low-n buckets, unknown labels.
8. **Logging destination:** JSONL/markdown paths and retention policy.
9. **Operational authority:** whether containers may be started/restarted and by whom.
10. **Rollback plan:** exact steps to return to strategy-only pass-through mode.
11. **Notification policy:** where alerts/errors should be sent.
12. **Review cadence:** when to inspect decision logs and performance deltas.

Without all approvals, allocator decisions remain research-only annotations and reports.

## What not to do yet

- Do not inject allocator calls into active Freqtrade strategy `populate_entry_trend` paths.
- Do not start or restart Freqtrade containers.
- Do not use allocator output to place, cancel, or size real orders.
- Do not synthesize a final score for `UNSCORED/TEST` mappings.
- Do not turn current low-confidence labels into hard live rules.
- Do not compare allocator performance on one window and call it validated.

## Recommended next technical step after Stage 5 approval

Build Option B first: a post-backtest replay/attribution wrapper that joins exported historical trades to market-state labels and answers:

- How many historical trades would have been allowed, down-weighted, or blocked?
- Did blocked trades have worse PnL, drawdown, profit factor, or win rate?
- Did the gate accidentally block major winners?
- Are improvements consistent across pairs and windows?
- Are results still positive after low-n and `UNSCORED/TEST` penalties?

Only after that should a backtest-only entry mask be considered.

## Pros / current direction / recommended next move

- **Pros:** The ladder preserves the upside of a regime-aware allocator while keeping every risky step observable, reversible, and approval-gated.
- **Current direction:** Keep allocator integration external and inert first; use it to measure counterfactual value before it can affect entries.
- **Recommended next move:** Let Stage 5 review decide whether to build the post-backtest replay wrapper, collect more state evidence, or pause until score rows are repaired.
