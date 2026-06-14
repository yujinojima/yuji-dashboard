# Bot Lab task — Make Pivot smoke tolerate resolved Git warning

id: 20260614T155758Z-make-pivot-smoke-tolerate-resolved-git-warning
created_at_utc: 2026-06-14T15:57:58Z
status: review
owner: Vega
reviewer: Kairo

## Why now

Git health now passes, so smoke should not require git_maintenance_warn when warnings are none

## Acceptance

smoke passes whether git health is pass/no warnings or warn/git_maintenance_warn; no trading/network/git cleanup

## Boundary

No --execute, no paper/live launch, no keys, no containers, no network, no git prune/gc/push

## Files expected

ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local test assertion update only

## Commands forbidden

trading; keys; container operations; network backfills; git prune; git gc; git push

## Work notes

TBD

## Review

TBD
