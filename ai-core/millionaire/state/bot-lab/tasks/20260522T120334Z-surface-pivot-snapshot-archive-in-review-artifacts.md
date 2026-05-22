# Bot Lab task — Surface Pivot snapshot archive in review artifacts

id: 20260522T120334Z-surface-pivot-snapshot-archive-in-review-artifacts
created_at_utc: 2026-05-22T12:03:34Z
status: review
owner: Iris
reviewer: Vega

## Why now

Snapshot history should be discoverable from dashboard, handoff, and changelog review surfaces

## Acceptance

dashboard/handoff/changelog mention snapshot index/latest files; smoke validates visibility; no refresh/trading/network/git cleanup

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network, no git cleanup

## Files expected

ai-core/millionaire/agents/bot-lab/bin/render-status-html.py; ai-core/millionaire/agents/bot-lab/bin/handoff.sh; ai-core/millionaire/agents/bot-lab/bin/changelog.sh; ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; git prune; git gc; git push

## Work notes

TBD

## Review

TBD
