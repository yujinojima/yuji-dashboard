# Bot Lab task — Expose PivotBreakout observation profile in reports

id: 20260522T085300Z-expose-pivotbreakout-observation-profile-in-reports
created_at_utc: 2026-05-22T08:53:00Z
status: review
owner: Mika
reviewer: Vega

## Why now

Reports should cite the exact strategy observation profile so paper-readiness evidence is less ambiguous

## Acceptance

Report reads OBSERVATION_PROFILE without importing Freqtrade; markdown includes profile id, pairs, timeframe, tier usage, approval flag; smoke tests pass

## Boundary

No paper/live launch, no keys, no active configs, no container operations, no network

## Files expected

ai-core/tradepractice/tools/pivot_paper_observation_report.py; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local Python AST parsing, temp-file smoke tests

## Commands forbidden

trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
