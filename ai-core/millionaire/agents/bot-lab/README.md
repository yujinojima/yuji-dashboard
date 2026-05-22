# Pivot Bot Lab — local interactive agent team

A local, tmux-based multi-agent workspace for improving the existing trading bot inside `YujiProject`.

This is designed for **research, coding, backtesting, paper-prep, and review**. It is not allowed to start live trading or mutate active runtime configs without Yuji approval.

## Agent cast

See `AGENT_CAST.md` for the full operating model.

- **Kairo / conductor** — calm product-owner brain; picks the highest-upside safe next task.
- **Mika / strategy-engineer** — sharp builder; implements small deterministic tooling/strategy improvements.
- **Rook / backtest-scientist** — skeptical evidence lead; validates robustness and guards against overfit.
- **Vega / risk-guardian** — firm safety reviewer; blocks live/paper/config/key mistakes.
- **Iris / paper-observer** — meticulous journal-keeper; maintains observation logs and tier reports.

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

Start-of-session briefing:

```bash
./ai-core/millionaire/agents/bot-lab/bin/briefing.sh
```

Command index:

```bash
./ai-core/millionaire/agents/bot-lab/bin/commands.sh
```

Stop:

```bash
./ai-core/millionaire/agents/bot-lab/bin/stop-tmux.sh
```

## Workflow

See `PROTOCOL.md` for the task-packet handoff system.

1. Kairo creates one task packet.
2. Mika/Iris/Rook works the packet.
3. Vega reviews anything operational, config-like, or safety-sensitive.
4. Human/OpenClaw accepts/rejects and commits.

Task helper:

```bash
./ai-core/millionaire/agents/bot-lab/bin/task.sh help
```

Agents should prefer Conventional Commits and concise evidence summaries.
