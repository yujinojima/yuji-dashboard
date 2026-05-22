# Bot Lab task — Integrate scoped refresh wrapper into doctor

id: 20260522T091804Z-integrate-scoped-refresh-wrapper-into-doctor
created_at_utc: 2026-05-22T09:18:04Z
status: review
owner: Vega
reviewer: Kairo

## Why now

Doctor should confirm the refresh path is Binance-only and dry-run safe before agents request approval

## Acceptance

Doctor checks wrapper exists, parses, dry-run mentions BTC/ETH/SOL 4h Binance, and excludes Kraken; no execute/network run

## Boundary

No --execute, no paper/live launch, no keys, no active configs, no containers

## Files expected

ai-core/millionaire/agents/bot-lab/bin/doctor.sh; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local dry-run/help checks only

## Commands forbidden

--execute; trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
