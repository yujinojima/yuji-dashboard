# Bot Lab task — Add Binance-only Pivot data refresh wrapper

id: 20260522T091314Z-add-binance-only-pivot-data-refresh-wrapper
created_at_utc: 2026-05-22T09:13:14Z
status: review
owner: Mika
reviewer: Vega

## Why now

The existing refresh tool includes Kraken too; a scoped wrapper prevents accidental over-execution when Yuji approves only Pivot BTC/ETH/SOL 4h

## Acceptance

Wrapper defaults to dry-run, prints exactly one Binance BTC/ETH/SOL 4h download command, requires --execute for network download, and documents safety boundaries

## Boundary

No execute run now, no paper/live launch, no keys, no active configs, no container operations

## Files expected

ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh; ai-core/plays/notes/2026-05-22-pivot-data-refresh-approval-runbook.md

## Commands allowed

local script creation, help/dry-run tests

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
