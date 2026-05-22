# Bot Lab task — Prepare stale data refresh approval path

id: 20260522T090815Z-prepare-stale-data-refresh-approval-path
created_at_utc: 2026-05-22T09:08:15Z
status: review
owner: Vega
reviewer: Kairo

## Why now

Confluence checks are useful, but stale OHLCV means we need an explicit safe path before any network backfill

## Acceptance

Runbook documents exact refresh scope, approval text, preflight checks, commands to review, and rollback boundaries; no network backfill is executed

## Boundary

No network backfill yet, no paper/live launch, no keys, no active configs, no container operations

## Files expected

ai-core/plays/notes/*data-refresh*; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local inspection and documentation

## Commands forbidden

network backfills; trading; keys; container operations; active config edits

## Work notes

TBD

## Review

TBD
