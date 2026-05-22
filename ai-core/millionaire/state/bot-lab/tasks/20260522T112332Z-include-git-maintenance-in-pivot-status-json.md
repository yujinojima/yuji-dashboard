# Bot Lab task — Include Git maintenance in Pivot status JSON

id: 20260522T112332Z-include-git-maintenance-in-pivot-status-json
created_at_utc: 2026-05-22T11:23:32Z
status: review
owner: Vega
reviewer: Kairo

## Why now

The shared status JSON should capture non-blocking repo maintenance warnings such as gc.log/unreachable loose objects

## Acceptance

status.json includes git_health with ok/warn/returncode/stdout tail; handoff/changelog mention git maintenance; smoke passes with warning allowed

## Boundary

No git prune/gc cleanup, no remote push, no destructive file removal, no trading/network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/write-status-json.py; ai-core/millionaire/agents/bot-lab/bin/handoff.sh; ai-core/millionaire/agents/bot-lab/bin/changelog.sh; ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local read-only status rendering only

## Commands forbidden

git prune; git gc; rm .git/gc.log; git push; trading; network backfills

## Work notes

TBD

## Review

TBD
