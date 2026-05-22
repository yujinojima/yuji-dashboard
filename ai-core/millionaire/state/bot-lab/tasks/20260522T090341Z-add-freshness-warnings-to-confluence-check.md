# Bot Lab task — Add freshness warnings to confluence check

id: 20260522T090341Z-add-freshness-warnings-to-confluence-check
created_at_utc: 2026-05-22T09:03:41Z
status: review
owner: Rook
reviewer: Vega

## Why now

The confluence report is useful only if it clearly separates stale local data from current market evidence

## Acceptance

Report includes candle age days, stale flag, and warning when OHLCV is older than threshold; regenerated output shows warning; no trading launched

## Boundary

No paper/live launch, no keys, no active configs, no container operations, no network backfills

## Files expected

ai-core/tradepractice/tools/pivot_indicator_confluence_check.py; ai-core/plays/outputs/strategy-check/*

## Commands allowed

local file analysis and report regeneration

## Commands forbidden

trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
