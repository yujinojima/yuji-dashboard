# Bot Lab task — Add Pivot paper readiness gate

id: 20260522T092308Z-add-pivot-paper-readiness-gate
created_at_utc: 2026-05-22T09:23:08Z
status: review
owner: Vega
reviewer: Kairo

## Why now

The team needs a deterministic gate that says whether data/report/config are ready before asking for paper launch

## Acceptance

Gate checks doctor, confluence stale flags, draft config safety, observation profile, and exits nonzero when blocked; no trading launched

## Boundary

No paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local inspection commands only

## Commands forbidden

trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
