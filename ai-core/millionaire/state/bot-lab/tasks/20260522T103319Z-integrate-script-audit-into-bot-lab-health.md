# Bot Lab task — Integrate script audit into Bot Lab health

id: 20260522T103319Z-integrate-script-audit-into-bot-lab-health
created_at_utc: 2026-05-22T10:33:19Z
status: review
owner: Vega
reviewer: Kairo

## Why now

The safety audit should be part of routine health checks so risky helper changes are caught immediately

## Acceptance

Doctor runs audit, status board/dashboard/commands mention audit, smoke tests pass, no network/trading

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/doctor.sh; ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/millionaire/agents/bot-lab/bin/render-status-html.py; ai-core/millionaire/agents/bot-lab/bin/commands.sh

## Commands allowed

local static audit/rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
