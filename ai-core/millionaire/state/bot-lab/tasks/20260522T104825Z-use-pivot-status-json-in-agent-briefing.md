# Bot Lab task — Use Pivot status JSON in agent briefing

id: 20260522T104825Z-use-pivot-status-json-in-agent-briefing
created_at_utc: 2026-05-22T10:48:25Z
status: review
owner: Kairo
reviewer: Vega

## Why now

The start-of-session briefing should reflect the same machine-readable blocker and next-action state as status board and dashboard

## Acceptance

briefing regenerates/reads status.json, prints status/blockers/next action, smoke tests pass

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/briefing.sh; ai-core/millionaire/state/bot-lab/status.json; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local status rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
