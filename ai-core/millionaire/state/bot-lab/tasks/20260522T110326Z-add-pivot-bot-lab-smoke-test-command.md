# Bot Lab task — Add Pivot Bot Lab smoke test command

id: 20260522T110326Z-add-pivot-bot-lab-smoke-test-command
created_at_utc: 2026-05-22T11:03:26Z
status: review
owner: Rook
reviewer: Vega

## Why now

A single smoke command should verify briefing, status JSON, audit, dashboard, approval packet, and readiness gate after future changes

## Acceptance

smoke command runs local-only checks, verifies expected stale-data blocker, exits nonzero on unexpected failures, and is listed in commands/status

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/smoke.sh; ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/bin/status-board.sh

## Commands allowed

local verification only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
