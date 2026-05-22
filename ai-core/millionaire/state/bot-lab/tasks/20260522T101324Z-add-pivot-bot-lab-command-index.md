# Bot Lab task — Add Pivot Bot Lab command index

id: 20260522T101324Z-add-pivot-bot-lab-command-index
created_at_utc: 2026-05-22T10:13:24Z
status: review
owner: Kairo
reviewer: Vega

## Why now

A command index reduces operator mistakes by separating safe commands from approval-gated commands

## Acceptance

Command index lists status, dashboard, preflight, refresh dry-run, post-refresh dry-run, and approval-gated execute commands; smoke test passes

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/README.md; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local docs/helper only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
