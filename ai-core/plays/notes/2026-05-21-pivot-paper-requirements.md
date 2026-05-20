# PivotBreakout paper setup requirements and approval checklist — 2026-05-21

- Play: `ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md`
- Stage: 1 — Paper setup requirements and approval checklist
- Status: requirements defined; preparation only; no paper/live process launched.

## Scope of this stage

This stage defines the approval boundary for a future dry-run/paper-trading launch of `YujiPivotBreakoutStrategy` with quality-tier observation logging.

This stage does **not** approve, start, configure, or operate any bot.

Explicitly not done in this stage:

- no paper/dry-run launch
- no live trading launch
- no Freqtrade container start, stop, or restart
- no active config swap
- no exchange/API key use
- no network backfill or data download
- no remote push

## Recommended first paper posture

The recommended first paper posture is:

```text
Baseline PivotBreakout 4h dry-run observation
+ BTC/USDT, ETH/USDT, SOL/USDT
+ label every signal/trade with A+/A/B/C/D quality tier
+ observe all baseline entries first
+ do not filter, block, or size trades by tier during the first paper phase
```

Reasoning:

- The hard state/orderflow gate did not beat baseline in Freqtrade-native testing, so hard blocking is not paper-ready.
- The quality-tier replay showed strong separation: A+/A/B were positive, C was flat/noisy, and D was poor.
- The safest forward test is to preserve the baseline signal path while measuring whether the tier separation persists in live-like paper conditions.

## Strategy, timeframe, and pairs

Proposed future paper candidate:

- Strategy: `YujiPivotBreakoutStrategy`
- Timeframe: `4h`
- Pairlist: `BTC/USDT`, `ETH/USDT`, `SOL/USDT`
- Mode: Freqtrade dry-run/paper only, after explicit Yuji approval
- Initial tier behavior: observation-only labels, not execution filters
- Quality tiers: A+, A, B, C, D from the pivot quality-tier tooling / equivalent paper logging integration

## Observation-only tiering posture

Quality tiers are evidence labels for the first paper phase.

Allowed in paper prep:

- Define tier fields to log.
- Define how tier labels will be attached to signals/trades.
- Summarize paper performance by tier.
- Use tiers for review and later decision-making.

Not allowed without a later explicit approval:

- Auto-blocking C/D trades.
- Boosting A+/A sizing.
- Reducing C/D sizing.
- Replacing the baseline strategy with a tier-gated wrapper.
- Treating historical A+/A/B strength as live-trading approval.

## What Yuji must approve before any launch

Yuji must explicitly approve all of the following before any dry-run/paper process starts:

1. **Strategy and timeframe**
   - `YujiPivotBreakoutStrategy`
   - `4h`

2. **Pairs**
   - `BTC/USDT`
   - `ETH/USDT`
   - `SOL/USDT`

3. **Execution mode**
   - Freqtrade dry-run/paper only.
   - No live trading.
   - No real orders.
   - No exchange/API key use unless separately reviewed and explicitly required for a non-trading dry-run setup.

4. **Config file and diff**
   - Exact proposed non-active dry-run config path.
   - Exact diff or full config copy.
   - Confirmation that `dry_run` is true.
   - Confirmation that no active production config is overwritten.
   - Confirmation that secrets are absent or redacted.

5. **Stake and wallet assumptions**
   - Dry-run wallet size.
   - Stake amount or stake percentage.
   - Max open trades.
   - Position sizing assumptions.
   - Any exchange fee assumptions.

6. **Quality-tier logging plan**
   - Exact log/output files.
   - Fields captured for each signal/trade.
   - How A+/A/B/C/D labels are computed.
   - Review format for tier-level outcomes.

7. **Kill-switches**
   - Drawdown thresholds.
   - Consecutive-loss threshold.
   - Abnormal trade-frequency threshold.
   - Data/staleness threshold.
   - Bot/config/logging failure threshold.
   - Manual override process.

8. **Review cadence**
   - First review checkpoint.
   - Ongoing daily/weekly review rhythm.
   - Minimum evidence period before any tier-based filtering/sizing change.

9. **Start/stop/status/rollback commands**
   - Exact start command.
   - Exact stop command.
   - Exact status/log inspection commands.
   - Exact rollback/cleanup procedure.
   - Confirmation that commands start dry-run only.

10. **Operator boundary**
    - Who is allowed to start it.
    - What approval phrase or decision is required.
    - What actions remain prohibited even after paper approval.

## Safety boundaries

The future paper packet must preserve these boundaries:

- Paper launch requires explicit Yuji approval after reviewing the full packet.
- Live trading remains prohibited.
- Any command that could affect a live bot, live config, exchange account, or remote environment requires separate approval.
- Historical quality-tier results are promising but not sufficient for live deployment.
- Freqtrade/walk-forward evidence remains the validator; TradingView/manual context is scouting and observation support.
- `data/primitive_scores.csv` must not be replaced.
- The locked `final_score` formula must not be reinvented or changed as part of this paper-prep play.

## Kill-switch categories required in later runbook

The future paper runbook must define exact thresholds for these kill-switch categories:

1. **Performance kill-switch**
   - Paper drawdown exceeds the approved threshold.
   - Paper loss exceeds the approved daily/weekly threshold.
   - Consecutive losing trades exceed the approved threshold.

2. **Behavior kill-switch**
   - Trade frequency materially exceeds expectation for a 4h strategy.
   - Max open trades exceeds the approved cap.
   - Strategy opens trades outside the approved pairlist/timeframe.

3. **Data integrity kill-switch**
   - OHLCV data is stale or missing.
   - Tier logging cannot compute required state/proxy fields.
   - Timestamps, pair names, or trade IDs fail to align across logs.

4. **Configuration kill-switch**
   - `dry_run` is not true.
   - Active config is modified unexpectedly.
   - Secrets/API keys appear in a draft artifact.
   - The bot points at an unapproved exchange, pairlist, strategy, or database.

5. **Operational kill-switch**
   - Container/process restarts unexpectedly.
   - Logs are not being written.
   - Monitoring/status command fails.
   - Operator cannot confirm the process is dry-run only.

6. **Scope kill-switch**
   - Any request arises to live trade, change sizing by tier, add pairs, change timeframe, or use API keys before the approved review checkpoint.

## Prohibited actions during this play

Until a later explicit approval, the following remain prohibited:

- Starting paper/dry-run trading.
- Starting live trading.
- Running a live or paper Freqtrade container.
- Restarting an existing live/paper container.
- Swapping or overwriting active configs.
- Using exchange/API keys.
- Downloading/backfilling data from the network.
- Adding paid data subscriptions.
- Pushing commits to a remote.
- Modifying `data/primitive_scores.csv`.
- Changing the locked `final_score` formula.
- Converting quality tiers into automatic trade filters or sizing rules.

## Requirements for Stage 2

Stage 2 should inspect existing Freqtrade config and draft a safe paper/dry-run config plan or non-active config copy only.

Stage 2 must not:

- touch active config in-place
- include secrets
- start a bot
- run network backfills
- push remotely

Minimum Stage 2 output should include:

- proposed dry-run config filename
- exact safety-relevant settings
- dry-run wallet/stake assumptions
- approved pairlist/timeframe/strategy mapping
- list of differences from any referenced existing config
- explicit confirmation that it is a draft only

## Stage 1 verdict

Paper preparation may continue to Stage 2.

Paper launch is **not approved**.
Live launch is **not approved**.

Recommended next move: draft the non-active dry-run config plan, keeping the first paper posture as baseline PivotBreakout 4h with observation-only quality tier labels.
