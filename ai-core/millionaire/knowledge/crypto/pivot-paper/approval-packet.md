# PivotBreakout paper approval packet — 2026-05-21

- Play: `ai-core/plays/2026-05-21-pivot-breakout-paper-prep.md`
- Stage: 5 — Claude/OpenClaw approval packet checkpoint
- Status: paper preparation complete; recommendation is to ask Yuji for explicit dry-run approval, not to self-launch.

## What was prepared

### Stage 1 — requirements and approval checklist

Created:

- `ai-core/plays/notes/2026-05-21-pivot-paper-requirements.md`

Defined the approval boundary, prohibited actions, kill-switch categories, and the recommended first paper posture:

```text
Baseline PivotBreakout 4h dry-run observation
+ BTC/USDT, ETH/USDT, SOL/USDT
+ label every signal/trade A+/A/B/C/D
+ observe all baseline entries first
+ no tier-based filtering/sizing initially
```

### Stage 2 — dry-run config draft

Created:

- `ai-core/plays/notes/2026-05-21-pivot-paper-config-plan.md`
- `freqtrade/user_data/config-pivot-paper-draft.json`

Draft config posture:

| Field | Value |
|---|---|
| Strategy | `YujiPivotBreakoutStrategy` |
| Timeframe | `4h` |
| Mode | `dry_run: true` |
| Exchange | Binance spot |
| Pairs | BTC/USDT, ETH/USDT, SOL/USDT |
| Dry-run wallet | `1000 USDT` |
| Stake amount | `50 USDT` |
| Tradable balance ratio | `0.5` |
| Max open trades | `3` |
| Initial state | `stopped` in committed draft |
| Telegram | disabled |
| API server | disabled |
| Exchange key/secret | empty strings only |

Active configs were not touched. No secrets were copied.

### Stage 3 — quality-tier logging plan

Created:

- `ai-core/plays/notes/2026-05-21-pivot-paper-observation-logging.md`

Defined future paper logs:

- `ai-core/plays/outputs/paper/pivot-paper-signals.csv`
- `ai-core/plays/outputs/paper/pivot-paper-trades.csv`
- `ai-core/plays/outputs/paper/pivot-paper-quality-tier-summary.csv`
- `ai-core/plays/outputs/paper/pivot-paper-manual-observations.jsonl`
- `ai-core/plays/outputs/paper/pivot-paper-review-YYYY-MM-DD.md`

### Stage 4 — operator runbook and rollback

Created:

- `ai-core/plays/notes/2026-05-21-pivot-paper-runbook.md`

Includes:

- preflight checks
- runtime-local config generation
- dry-run-only start command
- immediate status/log checks
- stop/rollback commands
- kill-switch rules
- approval separation

No commands were executed from the runbook.

## Evidence summary supporting paper preparation

Historical quality-tier separation:

| Tier | Trades | Profit % sum | Profit USDT | PF proxy | Win rate |
|---|---:|---:|---:|---:|---:|
| A+ | 22 | 60.61% | 30.242 | 7.19 | 90.91% |
| A | 32 | 36.46% | 18.199 | 2.45 | 75.00% |
| B | 25 | 24.31% | 12.159 | 2.10 | 80.00% |
| C | 59 | -0.69% | -0.299 | 0.99 | 66.10% |
| D | 30 | -37.06% | -18.502 | 0.52 | 50.00% |

This supports forward paper observation, not live trading.

## Recommendation

**Recommend asking Yuji for explicit approval to start dry-run/paper observation.**

Recommended first phase:

```text
Duration: initial 2–4 weeks or minimum 10–20 paper signals/trades, whichever takes longer
Mode: dry-run only
Strategy: YujiPivotBreakoutStrategy
Timeframe: 4h
Pairs: BTC/USDT, ETH/USDT, SOL/USDT
Tier behavior: observe/log only; no filtering or sizing by tier
Review: daily light check + weekly tier summary
```

## Exact approval request Yuji should review

If Yuji wants to launch, approval should explicitly say something like:

```text
I approve starting PivotBreakout paper dry-run only using YujiPivotBreakoutStrategy, 4h, BTC/USDT, ETH/USDT, SOL/USDT, config-pivot-paper-approved.local.json generated from config-pivot-paper-draft.json, 1000 USDT dry-run wallet, 50 USDT stake, max 3 open trades, quality-tier observation logging, no live trading, API server disabled, Telegram disabled.
```

Without that explicit approval, do not start the bot.

## Pros of launching paper after approval

- Tests the A+/A/B/C/D separation forward in live-like conditions.
- Uses no real capital.
- Keeps baseline strategy behavior intact.
- Gives practical evidence for whether tiers should later influence sizing/filtering.
- Uses a separate database and draft config.
- Has explicit stop/rollback and kill-switch rules.

## Current direction

Move from historical research to controlled dry-run observation, but only after approval.

## Recommended next move

Pause here and ask Yuji whether to approve the paper dry-run launch exactly as specified.

If approved, follow `ai-core/plays/notes/2026-05-21-pivot-paper-runbook.md` exactly.

If not approved, continue research with more backtests or TradingView/manual observation only.

## Approval boundary

Still not approved until Yuji explicitly says so:

- starting paper/dry-run process
- live trading
- active bot config swaps
- live container starts/restarts
- exchange/API key use
- network backfills
- paid data subscriptions
- remote push

Paper preparation is complete. Paper launch is a separate operator decision.
