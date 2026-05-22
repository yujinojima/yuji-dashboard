# Bot Lab task — Add Pivot refresh approval packet

id: 20260522T105322Z-add-pivot-refresh-approval-packet
created_at_utc: 2026-05-22T10:53:22Z
status: review
owner: Kairo
reviewer: Vega

## Why now

The next gated action needs a concise packet with current blocker, scope, safety boundary, and exact approval text

## Acceptance

approval-packet command prints status.json-backed blocker/next action and exact scoped refresh approval text; no execution; smoke tests pass

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh; ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/bin/briefing.sh

## Commands allowed

local status/preflight rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
