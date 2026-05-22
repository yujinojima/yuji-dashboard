# Bot Lab task — Integrate refresh preflight into status flow

id: 20260522T100816Z-integrate-refresh-preflight-into-status-flow
created_at_utc: 2026-05-22T10:08:16Z
status: review
owner: Kairo
reviewer: Vega

## Why now

The team should surface the verified approval preflight as the default next decision path

## Acceptance

Status board and dashboard mention refresh-approval-preflight; doctor verifies it exists/parses; smoke tests pass; no network/trading

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/status-board.sh; ai-core/millionaire/agents/bot-lab/bin/doctor.sh; ai-core/millionaire/agents/bot-lab/bin/render-status-html.py; ai-core/plays/outputs/status/*

## Commands allowed

local rendering and dry-run/preflight inspection only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
