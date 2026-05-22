# Bot Lab task — Add Pivot Bot Lab handoff command

id: 20260522T110827Z-add-pivot-bot-lab-handoff-command
created_at_utc: 2026-05-22T11:08:27Z
status: review
owner: Kairo
reviewer: Vega

## Why now

Future agents need a concise copy/paste handoff with current blocker, next action, safe commands, approval packet, and hard boundaries

## Acceptance

handoff command renders status-json-backed handoff, writes markdown artifact, is listed in commands/status, and smoke test passes

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/handoff.sh; ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/plays/outputs/status/pivot-bot-lab-handoff.md

## Commands allowed

local rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
