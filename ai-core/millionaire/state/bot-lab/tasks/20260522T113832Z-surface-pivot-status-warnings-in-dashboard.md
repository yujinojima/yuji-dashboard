# Bot Lab task — Surface Pivot status warnings in dashboard

id: 20260522T113832Z-surface-pivot-status-warnings-in-dashboard
created_at_utc: 2026-05-22T11:38:32Z
status: review
owner: Iris
reviewer: Vega

## Why now

status.json now tracks warnings such as git_maintenance_warn, and the main status surfaces should show them clearly

## Acceptance

status board and dashboard show status warnings; smoke validates warning visibility; no cleanup/trading/network

## Boundary

No git prune/gc cleanup, no remote push, no destructive file removal, no trading/network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/millionaire/agents/bot-lab/bin/render-status-html.py; ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local rendering only

## Commands forbidden

git prune; git gc; rm .git/gc.log; git push; trading; network backfills

## Work notes

TBD

## Review

TBD
