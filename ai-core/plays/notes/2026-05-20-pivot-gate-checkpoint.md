# Pivot state/orderflow backtest gate checkpoint — 2026-05-20

- Play: `ai-core/plays/2026-05-20-pivot-breakout-state-orderflow-backtest-gate.md`
- Stage: 5 — Claude/OpenClaw checkpoint
- Status: play complete after Stage 4 fix/rerun; hard-block gate is not ready for paper/live, but the evidence is valuable for the next improvement.

## What happened

Stage 4 initially produced exact baseline parity, which exposed a real no-op bug. That was rejected and fixed.

Fix commit:

```text
57fcdb57 fix(backtest): activate pivot state-orderflow gate
```

Root causes checked:

1. Environment variables were not reaching the Docker/Freqtrade container unless passed with `docker compose run -e`.
2. The wrapper was defensively patched so artifact merge/default column precedence cannot silently mask joined gate columns.

Smoke proof after fix:

```text
baseline 20220630-20221227: 11 trades
state_block_only smoke: 10 trades
```

So the gate is now active and no longer a no-op.

## Final Freqtrade-native comparison

Eight split windows, PivotBreakout 4h, BTC/USDT + ETH/USDT + SOL/USDT.

| Variant | Trades | Win % | Profit USDT | PF | Max window DD % |
|---|---:|---:|---:|---:|---:|
| baseline | 168 | 70.24 | 41.800 | 1.381 | 0.960 |
| annotation_only | 168 | 70.24 | 41.800 | 1.381 | 0.960 |
| state_block_only | 145 | 69.66 | 30.673 | 1.318 | 0.842 |
| state_block_plus_proxy_danger | 144 | 70.14 | 33.515 | 1.358 | 0.747 |

## Interpretation

The hard gates improved drawdown slightly, but reduced total profit and profit factor.

Important read:

```text
Hard blocking is too blunt right now.
```

The state + proxy danger gate was better than state-only, but still below baseline:

```text
baseline profit: 41.800 USDT
state+proxy profit: 33.515 USDT
```

So this is not a paper/live-ready hard filter.

## Why this is still useful

This result teaches us something valuable:

- Replay attribution looked extremely strong.
- True Freqtrade-native gating was more complex.
- The gate removed too many winners relative to losers.
- The orderflow/proxy layer still improved quality in replay, but hard suppression is not the right first use.

Best interpretation:

```text
state/orderflow should become a quality tier, confidence modifier, or sizing/tagging layer before it becomes a hard gate.
```

## Best-case upside still intact

The optimistic thesis remains strong, but the mechanism should change.

Instead of:

```text
bad state → hard block
```

use:

```text
state/proxy quality → rank, tag, size, observe, and only hard-block the most catastrophic patterns after stronger evidence
```

The most promising ladder remains:

```text
PivotBreakout signal
→ state fit score
→ proxy confirmation/danger score
→ confidence tier
→ paper observation / size modulation later
```

## Pros of decisions made

- We caught and fixed a real no-op bug instead of trusting fake results.
- Annotation parity was preserved after the fix.
- The active gate was proven to suppress entries.
- Freqtrade-native results prevented us from overfitting to replay attribution.
- We avoided premature paper/live deployment.

## Current direction

Move from hard-block gating to **quality-tier scoring and live/paper observation preparation**.

The next improvement should not be another broad hard gate. It should build a decision/ranking layer that records:

- baseline signal quality
- state decision
- proxy confirmation count
- proxy danger count
- confidence tier
- expected action:
  - `A+ observe/paper candidate`
  - `B normal candidate`
  - `C caution/down-weight`
  - `D avoid/manual review`

## Recommended next play

Open:

```text
pivot-breakout-quality-tier-observation
```

Suggested stages:

1. Define quality-tier rules from state + proxy fields without blocking entries.
2. Backtest annotation/export quality tiers across PivotBreakout trades.
3. Compare A/B/C/D tiers for profit, PF, drawdown, and trade frequency.
4. Build TradingView/live observation report for current BTC/ETH/SOL 4h state.
5. Prepare paper-trade checklist if A/B tiers are consistently strong.

## Paper/live verdict

Not approved yet.

The hard gate did not beat baseline. However, the project is closer to paper because we now know what not to do:

```text
do not launch a hard-block state gate yet
```

A safer paper path is:

```text
run baseline PivotBreakout in observation/dry-run planning mode
+ record state/orderflow quality tiers
+ only later decide whether tiers affect sizing or filtering
```

## Approval boundary

Still not approved:

- paper trading
- live trading
- active bot config swaps
- live container starts/restarts
- exchange/API use
- network backfills
- paid data subscriptions
- remote push

Paper can be prepared next, but launch requires explicit Yuji approval for exact strategy, config, stake/wallet, kill-switches, logging, notifications, and rollback.
