# Pivot Bot Lab — local interactive agent team

A local, tmux-based multi-agent workspace for improving the existing trading bot inside `YujiProject`.

This is designed for **research, coding, backtesting, paper-prep, and review**. It is not allowed to start live trading or mutate active runtime configs without Yuji approval.

## Roles

- **conductor** — picks the next safest/highest-upside task and coordinates the loop.
- **strategy-engineer** — edits strategy/tooling code, but must keep changes small and testable.
- **backtest-scientist** — runs offline tests/backtests and writes evidence summaries.
- **risk-guardian** — blocks unsafe changes, checks dry-run/live boundaries, reviews config risk.
- **paper-observer** — builds/maintains observation logs and paper-review reports.

## Safety contract

Hard prohibited unless Yuji explicitly approves in chat:

- live trading
- real exchange/API keys
- starting/stopping/restarting active live/champion/challenger containers
- active config swaps
- network backfills/downloads
- paid data
- remote push

Default allowed work:

- code edits under `ai-core/`, `freqtrade/user_data/strategies/` research strategy files
- docs/notes/runbooks
- offline analysis on existing local data
- dry-run config drafting only
- local tests/lint/help commands

## Launch

From repo root:

```bash
./ai-core/millionaire/agents/bot-lab/bin/launch-tmux.sh
```

Attach:

```bash
tmux attach -t pivot-bot-lab
```

Status:

```bash
./ai-core/millionaire/agents/bot-lab/bin/status.sh
```

Stop:

```bash
./ai-core/millionaire/agents/bot-lab/bin/stop-tmux.sh
```

## Workflow

1. Conductor proposes a task.
2. Strategy engineer/backtest scientist implement or test locally.
3. Risk guardian reviews before any operational step.
4. Human/OpenClaw accepts/rejects and commits.

Agents should prefer Conventional Commits and concise evidence summaries.
