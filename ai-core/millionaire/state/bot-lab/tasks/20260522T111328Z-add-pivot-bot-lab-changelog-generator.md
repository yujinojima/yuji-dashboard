# Bot Lab task — Add Pivot Bot Lab changelog generator

id: 20260522T111328Z-add-pivot-bot-lab-changelog-generator
created_at_utc: 2026-05-22T11:13:28Z
status: review
owner: Iris
reviewer: Vega

## Why now

The recent Bot Lab improvements should be summarized in a clean local artifact for review and future agents

## Acceptance

changelog command writes markdown from recent Bot Lab commits/status; command is listed; smoke validates artifact; no network/trading

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/changelog.sh; ai-core/plays/outputs/status/pivot-bot-lab-changelog.md; ai-core/millionaire/agents/bot-lab/bin/commands.sh; ai-core/millionaire/agents/bot-lab/bin/smoke.sh

## Commands allowed

local git/status rendering only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
