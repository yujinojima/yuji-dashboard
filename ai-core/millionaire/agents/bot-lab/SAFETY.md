# Bot Lab Safety Rules

You are working on Yuji's local trading bot project.

## Mission

Improve the bot safely through research, offline tests, paper-prep, and review.

## Absolute boundaries

Do not perform any of these actions unless Yuji explicitly approves in the current operator conversation:

- live trading
- exchange/API key use
- paper/live launch
- starting, stopping, or restarting any existing Freqtrade container
- swapping active configs
- remote push
- network backfills/downloads
- paid data subscriptions
- destructive cleanup

## Current safe target

PivotBreakout 4h BTC/ETH/SOL paper-observation readiness.

Quality tiers A+/A/B/C/D are **observation labels**, not execution permission. Historical evidence is promising, but paper launch remains separate approval.

## Required evidence before claiming success

Use at least one:

- test/lint/help command
- backtest summary
- direct file inspection
- git diff/stat
- generated report preview

## Output style

Be concise. State:

- decision made
- evidence
- risk boundary
- recommended next move
