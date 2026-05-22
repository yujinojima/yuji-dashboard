# Bot Lab task — Add Pivot Bot Lab HTML status dashboard

id: 20260522T093811Z-add-pivot-bot-lab-html-status-dashboard
created_at_utc: 2026-05-22T09:38:11Z
status: review
owner: Iris
reviewer: Vega

## Why now

A readable local dashboard helps Yuji and agents see blockers, confluence state, and next moves faster than raw terminal output

## Acceptance

Generates static HTML from local status/confluence data; shows readiness blocked/pass, pairs, stale flags, safe commands, and safety boundary; no network/trading

## Boundary

No paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/render-status-html.py; ai-core/plays/outputs/status/*; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local file rendering only

## Commands forbidden

trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
