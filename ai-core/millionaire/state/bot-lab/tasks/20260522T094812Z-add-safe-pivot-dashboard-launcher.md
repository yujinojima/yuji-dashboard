# Bot Lab task — Add safe Pivot dashboard launcher

id: 20260522T094812Z-add-safe-pivot-dashboard-launcher
created_at_utc: 2026-05-22T09:48:12Z
status: review
owner: Iris
reviewer: Vega

## Why now

Yuji should be able to render and open/locate the local dashboard with one safe command

## Acceptance

Helper renders dashboard, prints file path, optionally opens via xdg-open only when requested, and does not run network/trading

## Boundary

No paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/open-dashboard.sh; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local render and optional local browser open

## Commands forbidden

trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
