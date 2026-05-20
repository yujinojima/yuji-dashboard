# PivotBreakout quality-tier observation checkpoint — 2026-05-21

- Play: `ai-core/plays/2026-05-21-pivot-breakout-quality-tier-observation.md`
- Stage: 5 — Claude/OpenClaw checkpoint
- Status: quality-tier observation layer complete; strong tier separation supports paper-trade preparation, but not paper launch yet.

## What was completed

### Stage 1 — tier contract

Created:

- `ai-core/plays/notes/2026-05-21-pivot-quality-tier-contract.md`

Defined deterministic non-blocking tiers:

| Tier | Meaning |
|---|---|
| A+ | allocator boost + proxy confirmed + no danger |
| A | strong state/proxy but not perfect |
| B | normal or down-weight rescued by proxy confirmation |
| C | mixed / incomplete / uncertain |
| D | state block or proxy danger |

Important: tiers are observation labels, not automated trade instructions.

### Stage 2 — tier assignment tool

Created:

- `ai-core/tradepractice/tools/pivot_quality_tiers.py`

The tool joins PivotBreakout allocator replay with local orderflow proxy replay and assigns A+/A/B/C/D tiers. It is offline-only and non-trading.

### Stage 3 — historical tier performance

Created:

- `ai-core/plays/outputs/observation/pivot-quality-tier-history.csv`
- `ai-core/plays/notes/2026-05-21-pivot-quality-tier-history.md`

Historical tier results:

| Tier | Trades | Profit % sum | Profit USDT | PF proxy | Win rate | Drawdown proxy |
|---|---:|---:|---:|---:|---:|---:|
| A+ | 22 | 60.61% | 30.242 | 7.19 | 90.91% | 5.69% |
| A | 32 | 36.46% | 18.199 | 2.45 | 75.00% | 5.69% |
| B | 25 | 24.31% | 12.159 | 2.10 | 80.00% | 10.18% |
| C | 59 | -0.69% | -0.299 | 0.99 | 66.10% | 25.58% |
| D | 30 | -37.06% | -18.502 | 0.52 | 50.00% | 47.27% |

This is a strong separation:

```text
A+/A/B = positive quality buckets
C = noisy/flat bucket
D = poor bucket
```

### Stage 4 — TradingView/live observation format

Created:

- `ai-core/plays/outputs/observation/pivot-live-observation-template.json`
- `ai-core/plays/notes/2026-05-21-pivot-live-observation-format.md`

This defines how to log live/manual TradingView observations for BTC/ETH/SOL 4h without paper/live execution.

## Best-case upside

This play recovered the core thesis after the hard-gate result:

```text
Do not bluntly block trades.
Rank them.
Observe which tier they fall into.
Use that to prepare paper intelligently.
```

The historical evidence is promising:

- A+ is very strong: `PF 7.19`, `90.91%` win rate.
- A and B are also positive.
- C is basically flat.
- D is clearly poor.

That means the system can separate trade quality without immediately suppressing winners.

## Readiness verdict

**Ready for a paper-trade preparation play.**

Not ready to launch paper trading yet.

The next step should define the exact dry-run/paper configuration and observation logging process, but still require Yuji approval before starting anything.

## Recommended next play

Open:

```text
pivot-breakout-paper-prep
```

Suggested stages:

1. Paper config design:
   - strategy: `YujiPivotBreakoutStrategy` or observation wrapper
   - timeframe: 4h
   - pairs: BTC/USDT, ETH/USDT, SOL/USDT
   - stake/wallet assumptions
   - dry-run only
   - no live capital
2. Observation logging integration:
   - every signal gets A+/A/B/C/D quality tier
   - log current state/proxy fields
   - log expected action: observe only / paper candidate / caution
3. Kill-switch and review cadence:
   - max daily/weekly drawdown threshold
   - max consecutive losses
   - max open trades
   - manual review checkpoints
4. Operator approval packet:
   - exact command/config
   - what starts/stops
   - what files/logs are written
   - rollback plan
5. Only after explicit Yuji approval: start dry-run/paper.

## Pros of decisions made

- We avoided overreacting to the hard-gate failure.
- We preserved profitable trades by moving from blocking to ranking.
- We produced a strong tier separation that aligns with the optimistic thesis.
- We created a TradingView/manual observation template for live context without execution risk.
- We kept the locked `final_score` boundary intact.

## Current direction

Move from historical quality-tier research to **paper-preparation design**.

The quality tiers should be used first as:

```text
paper observation labels
```

not as:

```text
automated filters or sizing rules
```

## Recommended next move

Start `pivot-breakout-paper-prep` and build the approval packet. Do not launch paper until Yuji approves exact config, stake/wallet, kill-switches, logging, notifications, and rollback.

## Approval boundary

Still not approved:

- paper trading launch
- live trading
- active bot config swaps
- live container starts/restarts
- exchange/API use
- network backfills
- paid data subscriptions
- remote push

Paper preparation is allowed as research/design. Paper launch requires explicit approval.
