# Bot Lab task — Add local Git maintenance check

id: 20260522T111834Z-add-local-git-maintenance-check
created_at_utc: 2026-05-22T11:18:34Z
status: review
owner: Vega
reviewer: Kairo

## Why now

Git auto-gc warnings are recurring during Bot Lab commits and should be visible as a non-destructive maintenance item

## Acceptance

git-health command detects gc.log/unreachable-object warning without modifying repo; commands/status/smoke include it; smoke passes with warning allowed

## Boundary

No git prune/gc cleanup, no remote push, no destructive file removal, no trading/network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/git-health.sh; ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local read-only git inspection only

## Commands forbidden

git prune; git gc; rm .git/gc.log; git push; trading; network backfills

## Work notes

TBD

## Review

TBD
