# Bot Lab task — Add Pivot Bot Lab snapshot index

id: 20260522T115835Z-add-pivot-bot-lab-snapshot-index
created_at_utc: 2026-05-22T11:58:35Z
status: review
owner: Iris
reviewer: Vega

## Why now

Timestamped snapshots need a readable local index so agents can inspect recent state history without scanning files manually

## Acceptance

snapshot-index command reads snapshot JSON files, writes an index markdown artifact, commands/status/smoke include it, smoke validates output

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network, no git cleanup

## Files expected

ai-core/millionaire/agents/bot-lab/bin/snapshot-index.sh; ai-core/plays/outputs/status/snapshots/index.md; ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local snapshot rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; git prune; git gc; git push

## Work notes

TBD

## Review

TBD
