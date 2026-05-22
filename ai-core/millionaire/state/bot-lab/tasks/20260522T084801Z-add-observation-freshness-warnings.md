# Bot Lab task — Add observation freshness warnings

id: 20260522T084801Z-add-observation-freshness-warnings
created_at_utc: 2026-05-22T08:48:01Z
status: review
owner: Iris
reviewer: Vega

## Why now

Freshness checks reduce stale-context mistakes before paper decisions

## Acceptance

Logger fills missing timestamps; report flags missing or stale observations; smoke tests pass

## Boundary

No paper/live launch, no keys, no active configs, no network

## Files expected

ai-core/tradepractice/tools/pivot_paper_observation_log.py; ai-core/tradepractice/tools/pivot_paper_observation_report.py

## Commands allowed

local code edits and temp-file smoke tests

## Commands forbidden

trading; keys; container operations; network backfills; active configs

## Work notes

TBD

## Review

TBD
