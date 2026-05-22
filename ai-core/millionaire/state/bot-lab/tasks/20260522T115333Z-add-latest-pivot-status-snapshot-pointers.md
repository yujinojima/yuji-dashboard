# Bot Lab task — Add latest Pivot status snapshot pointers

id: 20260522T115333Z-add-latest-pivot-status-snapshot-pointers
created_at_utc: 2026-05-22T11:53:33Z
status: review
owner: Iris
reviewer: Vega

## Why now

Timestamped snapshots are useful, but future agents need stable latest JSON/Markdown pointers for quick inspection

## Acceptance

snapshot command updates latest JSON and Markdown pointers; smoke validates latest files; no refresh/trading/network/git cleanup

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network, no git cleanup

## Files expected

ai-core/millionaire/agents/bot-lab/bin/snapshot-status.sh; ai-core/millionaire/agents/bot-lab/bin/smoke.sh; ai-core/plays/outputs/status/snapshots/latest.json; ai-core/plays/outputs/status/snapshots/latest.md

## Commands allowed

local status rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; git prune; git gc; git push

## Work notes

TBD

## Review

TBD
