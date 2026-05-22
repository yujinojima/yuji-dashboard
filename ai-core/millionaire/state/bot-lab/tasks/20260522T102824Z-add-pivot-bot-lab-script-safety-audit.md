# Bot Lab task — Add Pivot Bot Lab script safety audit

id: 20260522T102824Z-add-pivot-bot-lab-script-safety-audit
created_at_utc: 2026-05-22T10:28:24Z
status: review
owner: Vega
reviewer: Kairo

## Why now

As Bot Lab gains helpers, we need a quick local audit for risky commands before agents rely on them

## Acceptance

Audit scans Bot Lab/tradepractice Pivot scripts for risky tokens, classifies expected approval-gated scripts, and exits nonzero on unexpected risk

## Boundary

No paper/live launch, no keys, no active configs, no containers, no network

## Files expected

ai-core/millionaire/agents/bot-lab/bin/audit-scripts.sh; ai-core/millionaire/state/bot-lab/tasks/*.md

## Commands allowed

local grep/static inspection only

## Commands forbidden

trading; keys; container operations; network backfills; active config edits

## Work notes

TBD

## Review

TBD
