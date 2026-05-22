# Bot Lab task — Add Pivot Bot Lab status snapshot command

id: 20260522T114838Z-add-pivot-bot-lab-status-snapshot-command
created_at_utc: 2026-05-22T11:48:38Z
status: review
owner: Iris
reviewer: Vega

## Why now

Before/after refresh decisions should have timestamped local status snapshots for auditability

## Acceptance

snapshot command writes timestamped JSON and markdown artifacts from status.json; commands/status/smoke include it; smoke validates output

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network, no git cleanup

## Files expected

ai-core/millionaire/agents/bot-lab/bin/snapshot-status.sh; ai-core/plays/outputs/status/snapshots/*; ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local status rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; git prune; git gc; git push

## Work notes

TBD

## Review

TBD
