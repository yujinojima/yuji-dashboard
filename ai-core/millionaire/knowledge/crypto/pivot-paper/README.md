# PivotBreakout Paper Prep Bundle

Research-only bundle for the PivotBreakout 4h paper/dry-run candidate.

## What this is

A curated, GitHub-safe bundle copied from YujiProject research artifacts into Crypto Millionaire:

- PivotBreakout paper approval packet
- dry-run config draft
- operator runbook
- quality-tier contract/history
- local orderflow proxy summaries
- helper tools
- research-only gate strategy wrapper

## Current recommendation

Paper launch is prepared but **not automatically approved**.

Recommended first paper posture:

```text
YujiPivotBreakoutStrategy
4h
BTC/USDT, ETH/USDT, SOL/USDT
Freqtrade dry-run only
1000 USDT dry-run wallet
50 USDT stake
max 3 open trades
quality-tier observation logging
no tier-based filtering/sizing initially
```

## Key evidence

Historical quality tiers:

```text
A+ : 22 trades | +60.61% | PF 7.19 | win 90.91%
A  : 32 trades | +36.46% | PF 2.45 | win 75.00%
B  : 25 trades | +24.31% | PF 2.10 | win 80.00%
C  : 59 trades | -0.69%  | PF 0.99 | win 66.10%
D  : 30 trades | -37.06% | PF 0.52 | win 50.00%
```

## Important files

```text
approval-packet.md
runbook.md
config-plan.md
requirements.md
observation-logging.md
quality-tier-history.md
quality-tier-contract.md
live-observation-format.md
configs/config-pivot-paper-draft.json
tools/pivot_quality_tiers.py
tools/state_aware_allocator.py
tools/state_aware_allocator_replay.py
tools/local_orderflow_proxy_features.py
strategies/YujiPivotBacktestGateStrategy.py
outputs-summaries/
```

## GitHub safety

Do not commit:

- raw OHLCV data
- Freqtrade backtest zips
- SQLite DBs
- logs
- secrets
- approved local runtime configs
- huge generated feature CSVs

The original generated local proxy feature CSV was ~216MB and is intentionally excluded from this bundle.

## Windows / VS Code setup idea

1. Create a GitHub repo.
2. Commit this `pivot-paper/` bundle.
3. On Windows, clone repo and open in VS Code.
4. Use Docker Desktop + WSL for Freqtrade execution.
5. Copy/prepare Freqtrade `user_data` and local market data separately; do not store secrets in Git.
6. Follow `runbook.md` only after explicit paper-launch approval.

## Approval boundary

This bundle does **not** approve paper/live trading. Launch requires explicit operator approval matching `approval-packet.md`.
