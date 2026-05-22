# Bot Lab task — Integrate Pivot status JSON into dashboard flow

id: 20260522T104320Z-integrate-pivot-status-json-into-dashboard-flow
created_at_utc: 2026-05-22T10:43:20Z
status: review
owner: Mika
reviewer: Vega

## Why now

status.json should become the shared source of truth for blocker and next-action state

## Acceptance

status-board regenerates status.json, dashboard shows JSON status/blockers/next action, smoke tests pass

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/millionaire/agents/bot-lab/bin/render-status-html.py; ai-core/millionaire/state/bot-lab/status.json

## Commands allowed

local status rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
