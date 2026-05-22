# Bot Lab task — Add scoped refresh approval preflight

id: 20260522T095815Z-add-scoped-refresh-approval-preflight
created_at_utc: 2026-05-22T09:58:15Z
status: review
owner: Vega
reviewer: Kairo

## Why now

Before any network refresh, Yuji should see one exact approval scope plus verified dry-run command

## Acceptance

Preflight runs local checks, prints approval text, shows dry-run command, and never executes network/trading

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local dry-run and status checks only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
