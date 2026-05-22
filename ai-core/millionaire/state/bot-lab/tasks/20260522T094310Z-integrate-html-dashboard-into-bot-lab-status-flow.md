# Bot Lab task — Integrate HTML dashboard into Bot Lab status flow

id: 20260522T094310Z-integrate-html-dashboard-into-bot-lab-status-flow
created_at_utc: 2026-05-22T09:43:10Z
status: review
owner: Iris
reviewer: Vega

## Why now

The dashboard is more useful if status-board can regenerate it and doctor verifies it exists

## Acceptance

status-board renders dashboard by default, doctor checks dashboard generator/output, smoke tests pass, no network/trading

## Boundary

No paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/millionaire/agents/bot-lab/bin/doctor.sh; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local rendering and inspection only

## Commands forbidden

trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
