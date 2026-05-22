# Bot Lab task — Surface Pivot approval packet in status flows

id: 20260522T105823Z-surface-pivot-approval-packet-in-status-flows
created_at_utc: 2026-05-22T10:58:23Z
status: review
owner: Iris
reviewer: Vega

## Why now

The exact refresh approval packet should be visible from status board and dashboard so agents do not improvise scope text

## Acceptance

status board and dashboard list approval-packet.sh; smoke tests pass; no refresh/trading/network

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/millionaire/agents/bot-lab/bin/render-status-html.py; ai-core/plays/outputs/status/pivot-bot-lab-status.html

## Commands allowed

local status rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
