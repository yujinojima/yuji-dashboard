# Validator Reality Check

Date: 2026-04-24. Auditor: Validator-Auditor agent.

## What's actually running for Step 6?

**Script:** `/home/yuji/Desktop/Yuji Project/ai-core/millionaire/agents/steps/validate.sh`
**Prompt:** `/home/yuji/Desktop/Yuji Project/ai-core/millionaire/prompts/validator.md`
**Agent:** `call_claude` wrapper in `lib/step-lib.sh` (lines 111-174) — plain LLM call, `--tools ""` explicitly disabled.
**Tool nominally available:** `tools/walk_forward.sh` (real docker+freqtrade backtester, 122 lines, fully functional).

### What it actually does (in 3-5 sentences)

`validate.sh` (lines 22-28) loops over `state/inbox/validator/pending/*.json`, reads each handoff payload, and hands the whole thing to an LLM via `call_claude(prompts/validator.md, payload, $MODEL_VALIDATOR)`. The LLM is told in `step-lib.sh` line 150 — *"You have no tools available. You CANNOT read or write files"* — and told to return a raw JSON verdict. It is not given backtest results, price history, orderbook snapshots, or any numeric inputs — just the prim's markdown text and metadata. `validate.sh` line 41 then extracts `.verdict` from whatever JSON the LLM returned and files it under `conductor/approved/` (pass) or `conductor/rejected/` (fail). The real backtest tool `tools/walk_forward.sh` is **never invoked anywhere in the step pipeline** — a grep for `walk_forward` across `agents/steps/` returns zero hits.

### Why it emits zeros (literal code reference)

`prompts/validator.md` lines 50-54 explicitly instruct the LLM to *skip* real validation:

> "In v0.1, you will NOT have real backtest tooling wired. For this version, run a **heuristic pre-check**: `approved` iff the prim has: non-empty Falsification section, ≥2 Signals with thresholds, ≥1 Data Source, regime_match ≥ 3. … Note the heuristic status clearly in `failure_mode` (use `\"v0.1-heuristic\"` if approved without real backtest)."

So the LLM honestly stamps `failure_mode: "v0.1-heuristic"` and fills the metric fields from `prompts/validator.md` lines 42-45's zero-initialised schema template. Zeros (and occasional nulls / -1s) are the model's way of saying *"I had nothing to compute this from"*. Downstream `deploy.sh` (lines 21-35) copies the verdict straight into `millionaire-decisions.jsonl` without inspecting metric fields — so "approved + heuristic" becomes a real decision. Over 13 decisions, every single one is `"failure_mode":"v0.1-heuristic"`, `walk_forward_sharpe` ∈ {0, -1, null}.

## Minimum patch to make it real

### Tier 1 — Heuristic but defensible (1-2 days)

Two separate real validators, one per vertical, invoked by `validate.sh` *before* the LLM call. The LLM only stitches a verdict around the numbers — no longer makes them up.

**Crypto prims → freqtrade backtest via existing `tools/walk_forward.sh`:**

Handoff payload must include `implementation.strategy_file` (the `.py` class name in `freqtrade/user_data/strategies/`). For a real prim, this field is absent today (handoff is `v0.1-passthrough` per `agents/steps/implement.sh` line 8) — so Tier 1 requires `implement.sh` to either pick a mapped strategy file or refuse handoff. Then:

```bash
# Inside validate.sh, before call_claude:
if [ "$vertical" = "crypto" ] && [ -n "$strategy_class" ]; then
  STRATEGIES="$strategy_class" TEST_DAYS=90 STEP_DAYS=30 \
    bash "$MILLIONAIRE_DIR/tools/walk_forward.sh" >/dev/null 2>&1 || true
  metrics_csv="$MILLIONAIRE_DIR/tools/walk_forward_results.csv"
  # Aggregate last rows for this strategy:
  sharpe_mu=$(awk -F',' -v s="\"$strategy_class\"" '$1==s && $11=="\"OK\"" {n++;s+=$6} END{if(n)print s/n; else print 0}' "$metrics_csv")
  trades_mu=$(awk -F',' -v s="\"$strategy_class\"" '$1==s && $11=="\"OK\"" {n++;s+=$9} END{if(n)print int(s/n); else print 0}' "$metrics_csv")
  dd_mu=$(awk -F',' -v s="\"$strategy_class\"" '$1==s && $11=="\"OK\"" {n++;s+=$8} END{if(n)print s/n; else print 0}' "$metrics_csv")
fi
```

Produces: `tools/walk_forward_results.csv` (one row per OOS window), `tools/walk_forward.log`. Parse with `awk` (already proven in the script's SUMMARY block, lines 99-116). Inject `sharpe_mu`, `trades_mu`, `dd_mu` into the LLM payload as `computed_metrics: {...}`. Pass gate is already in `walk_forward.sh` line 115: `mean_sh>1.0 && mean_cg>0.05 && mean_tr>=30`.

**Polymarket prims → historical orderbook replay:**

`polymarket-bot/data/calibration/` is currently empty — there are no historical snapshots. Tier 1 for polymarket needs a 1-day job to snapshot `polymarket-bot`'s live orderbook feed for a week, then a trivial replay script (`tools/polymarket_replay.sh`) that iterates the prim's signal thresholds against the snapshots and emits hit-rate + expected edge per resolved market. Absent that data, Tier 1 for polymarket = reject verdict with `failure_mode: "no-historical-data"` rather than rubber-stamp.

### Tier 2 — Honest walk-forward + MC (1-2 weeks)

Python script: `tools/validator.py` (sketch only).

```
Inputs:  handoff JSON (prim spec + strategy artifacts)
Process:
  1. Load OHLCV / orderbook history for the prim's markets (duckdb over parquet).
  2. Run 70/30 expanding-window walk-forward: for each fold, compute PnL path,
     Sharpe, CAGR, max DD, trade count, slippage-adjusted returns.
  3. Monte Carlo: 500 iterations of trade-order shuffling with replacement;
     track fraction where Sharpe > 0 and terminal wealth > 1. That's mc_pass_rate.
  4. Regime-conditional breakdown: filter fold returns by regime label from
     knowledge/crypto/regime-context.md and recompute per-regime metrics.
  5. Emit schema-compliant JSON verdict + a full metrics.parquet alongside.
Output: JSON to stdout, parquet to state/validator-runs/<prim>-<ts>.parquet
```

Wrap in `validator.sh` shell wrapper. `validate.sh` invokes the Python (via `uv run`) and pipes the JSON straight to the LLM as `ground_truth` for verdict synthesis — or skips the LLM entirely and uses a rule-based pass/fail against the existing gate thresholds.

## Quick-win patch I recommend shipping TODAY

**File to create/modify:** `/home/yuji/Desktop/Yuji Project/ai-core/millionaire/agents/steps/validate.sh`

**Concrete change (add between current lines 26 and 28):**

```bash
# Pre-compute real metrics for crypto prims where we have a mapped strategy class.
vertical="$(echo "$payload" | jq -r '.vertical // ""')"
strategy_class="$(echo "$payload" | jq -r '.prim.strategy_class // .prim.implementation.strategy_class // ""')"
computed="{}"
if [ "$vertical" = "crypto" ] && [ -n "$strategy_class" ] && \
   [ -f "$FREQTRADE_DIR/user_data/strategies/${strategy_class}.py" ]; then
  step_log "$SCOPE" "info" "running walk_forward for $strategy_class"
  STRATEGIES="$strategy_class" TEST_DAYS=90 STEP_DAYS=90 START_DATE=20251001 END_DATE=20260401 \
    bash "$MILLIONAIRE_DIR/tools/walk_forward.sh" >/dev/null 2>>"$LOG_FILE" || true
  csv="$MILLIONAIRE_DIR/tools/walk_forward_results.csv"
  if [ -s "$csv" ]; then
    computed="$(awk -F',' -v s="\"$strategy_class\"" '
      $1==s && $11=="\"OK\"" { n++; sh+=$6; tr+=$9; dd+=$8 }
      END { if(n) printf "{\"walk_forward_sharpe\":%.3f,\"trades\":%d,\"max_dd\":%.4f,\"windows\":%d}",
                         sh/n, int(tr/n), dd/n, n; else print "{}" }' "$csv")"
  fi
fi
# Inject into payload so the LLM synthesizes its verdict around real numbers, not zeros.
payload="$(echo "$payload" | jq --argjson c "$computed" '. + {computed_metrics:$c}')"
```

And update `prompts/validator.md` line 50 from *"you will NOT have real backtest tooling wired"* to *"if `computed_metrics` is non-empty in the payload, use those values verbatim for `walk_forward_sharpe`, `max_dd`, `trades`; set `failure_mode` to `overfit`/`regime-only`/`low-n`/`none` per rubric. Only use `v0.1-heuristic` when `computed_metrics` is empty."*

**Expected behaviour change:** the next validator run over a crypto prim with a mapped strategy class (e.g. `YujiFluidStrategy`) will write a `validated-*.json` whose `walk_forward_sharpe` is a real mean-of-OOS-windows number from freqtrade. Polymarket prims will still emit heuristic zeros (flagged honestly) until the orderbook replay tool exists. Decisions file will for the first time contain a Sharpe that can be compared to the 1.0 gate.

## Knock-on effects

Once the validator emits real numbers for crypto, expect ~1-2 of the existing ~9 past-approved crypto prims to actually pass walk-forward Sharpe ≥ 1.0 — the YujiFluidStrategy / YujiSmartMoneyStrategy family has been backtested before with mixed results, most recent windows have been under-1 Sharpe, and `freqtrade/user_data/backtest_results` already contains real zips confirming this. The other prims (academic sentiment, hyperliquid copy) don't even have a freqtrade strategy class, so they revert to honest heuristic until a real implementation exists — selection gate will need to demote `implementation_status: pending-human` prims to a separate queue rather than ship them as decisions. Polymarket prims will all fail to produce real metrics until orderbook capture starts. Realistic net: ~85% of past "approved" decisions are false positives.

## Bottom line

The pipeline is fundamentally sound — the 7-step inbox/lock/atomic-rename/reaper topology is clean, the ICE gate with moat multiplier works, the decisions file format is good. Step 5 and Step 6 are both deliberately stubbed: `implement.sh` says so in its own header comment (line 3: "v0.1 PASS-THROUGH. No auto-integration with target projects yet"), and `validator.md` lines 50-54 explicitly gate real validation behind a v0.2 flag. The rot is that Step 7 (`deploy.sh`) emits "decisions" from these admitted stubs without any guard — so a pipeline that *knows* it isn't validating still stamps "approved" on everything. The architecture is right; one stubbed link was treated as production by the downstream. The quick-win patch above closes the crypto half of that gap in a day. Polymarket needs a week of orderbook capture before it has anything to validate against.
