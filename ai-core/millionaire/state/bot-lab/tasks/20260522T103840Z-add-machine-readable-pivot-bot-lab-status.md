# Bot Lab task — Add machine-readable Pivot Bot Lab status

id: 20260522T103840Z-add-machine-readable-pivot-bot-lab-status
created_at_utc: 2026-05-22T10:38:40Z
status: review
owner: Mika
reviewer: Vega

## Why now

A JSON status file lets scripts and future agents share one source of truth for blocker, readiness, and next action

## Acceptance

Generator writes status JSON with doctor/audit/readiness/confluence/blocker fields; dashboard/status can reference it; smoke tests pass

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/write-status-json.py; ai-core/millionaire/state/bot-lab/status.json; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local inspection and JSON write only

## Commands forbidden

trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
