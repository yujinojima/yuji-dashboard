# Bot Lab task — Add Pivot Bot Lab next-action command

id: 20260522T114332Z-add-pivot-bot-lab-next-action-command
created_at_utc: 2026-05-22T11:43:32Z
status: review
owner: Kairo
reviewer: Vega

## Why now

Agents often need just the current blocker/warnings and one next move without rendering the full dashboard

## Acceptance

next-action command reads/regenerates status.json, prints concise status/blockers/warnings/next action, is listed in commands/status, smoke validates output

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network, no git cleanup

## Files expected

ai-core/millionaire/agents/bot-lab/bin/next-action.sh; ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local status rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; git prune; git gc; git push

## Work notes

TBD

## Review

TBD
