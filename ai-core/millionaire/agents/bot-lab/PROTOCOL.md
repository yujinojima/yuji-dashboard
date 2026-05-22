# Pivot Bot Lab protocol

Purpose: give Kairo, Mika, Rook, Vega, and Iris a simple local handoff system for building the trading bot safely.

## Core idea

Every piece of work is a **task packet**:

```text
Kairo creates task → owner works → reviewer checks → OpenClaw/Yuji accepts/rejects
```

Packets live under:

```text
ai-core/millionaire/state/bot-lab/tasks/
```

## Task states

```text
queued      created but not started
active      owner is working
review      owner says ready for review
accepted    accepted by reviewer/OpenClaw
rejected    needs rework or unsafe
archived    historical/done
```

## Roles

| Role | When used |
|---|---|
| Kairo | define task, scope, acceptance, handoff |
| Mika | code/tooling/strategy implementation |
| Rook | offline evidence/backtest/report validation |
| Vega | risk/config/approval-boundary review |
| Iris | paper/manual observation logging and reports |

## Packet fields

Required:

```text
id
created_at_utc
title
owner
reviewer
status
why_now
acceptance
boundary
files_expected
commands_allowed
commands_forbidden
notes
```

## Safety defaults

Forbidden unless Yuji explicitly approves:

- live trading
- paper launch
- exchange/API keys
- starting/stopping/restarting Freqtrade containers
- active config swaps
- network backfills/downloads
- paid data
- remote push

## Good task example

```text
Title: Add observation report trend section
Owner: Iris
Reviewer: Vega
Why now: makes forward paper evidence easier to interpret
Acceptance: report includes tier counts, pair counts, stale/no-signal rows, and boundary statement
Boundary: no paper launch; no network; no active configs
```

## Bad task example

```text
Title: Launch bot and see what happens
```

Rejected because it lacks scope, approval boundary, rollback, and explicit Yuji approval.

## CLI

Use:

```bash
./ai-core/millionaire/agents/bot-lab/bin/task.sh help
```

Examples:

```bash
./ai-core/millionaire/agents/bot-lab/bin/task.sh new \
  --title "Improve observation report freshness warnings" \
  --owner Iris \
  --reviewer Vega \
  --why "Freshness warnings reduce stale-context mistakes" \
  --acceptance "Report flags missing/old observed_at_utc rows" \
  --boundary "No launch, no keys, no active configs"

./ai-core/millionaire/agents/bot-lab/bin/task.sh list
./ai-core/millionaire/agents/bot-lab/bin/task.sh show <task-id>
./ai-core/millionaire/agents/bot-lab/bin/task.sh status <task-id> review
```
