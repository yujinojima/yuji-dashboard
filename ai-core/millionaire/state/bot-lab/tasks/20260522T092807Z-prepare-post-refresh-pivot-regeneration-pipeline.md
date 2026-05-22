# Bot Lab task — Prepare post-refresh Pivot regeneration pipeline

id: 20260522T092807Z-prepare-post-refresh-pivot-regeneration-pipeline
created_at_utc: 2026-05-22T09:28:07Z
status: review
owner: Mika
reviewer: Vega

## Why now

After an approved data refresh, agents need a deterministic sequence to regenerate freshness, local proxy, confluence, doctor, and readiness outputs

## Acceptance

Pipeline defaults to dry-run, prints or runs only local post-refresh analysis commands, does not download data or launch trading

## Boundary

No network refresh, no paper/live launch, no keys, no active configs, no containers

## Files expected

ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local help inspection and dry-run script tests

## Commands forbidden

network backfills; trading; keys; container operations; active config edits

## Work notes

TBD

## Review

TBD
