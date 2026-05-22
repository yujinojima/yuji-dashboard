#!/usr/bin/env bash
# Pivot Bot Lab command index. Prints commands only; executes nothing.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
cd "$ROOT"

cat <<'EOF'
# Pivot Bot Lab command index

Local project root:
  /home/yuji/Desktop/YujiProject

## Daily safe status commands

  ./ai-core/millionaire/agents/bot-lab/bin/briefing.sh
  ./ai-core/millionaire/agents/bot-lab/bin/next-action.sh
  ./ai-core/millionaire/agents/bot-lab/bin/snapshot-status.sh
  ./ai-core/millionaire/agents/bot-lab/bin/snapshot-index.sh
  ./ai-core/millionaire/agents/bot-lab/bin/doctor.sh
  ./ai-core/millionaire/agents/bot-lab/bin/audit-scripts.sh
  ./ai-core/millionaire/agents/bot-lab/bin/smoke.sh
  ./ai-core/millionaire/agents/bot-lab/bin/handoff.sh
  ./ai-core/millionaire/agents/bot-lab/bin/changelog.sh
  ./ai-core/millionaire/agents/bot-lab/bin/git-health.sh
  ./ai-core/millionaire/agents/bot-lab/bin/status-board.sh
  ./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh
  ./ai-core/millionaire/agents/bot-lab/bin/open-dashboard.sh --print
  ./ai-core/millionaire/agents/bot-lab/bin/paper-readiness-gate.sh

## Dashboard

  ./ai-core/millionaire/agents/bot-lab/bin/open-dashboard.sh --print
  ./ai-core/millionaire/agents/bot-lab/bin/open-dashboard.sh --open
  python3 ./ai-core/millionaire/agents/bot-lab/bin/render-status-html.py

## Current recommended sequence

  ./ai-core/millionaire/agents/bot-lab/bin/briefing.sh
  ./ai-core/millionaire/agents/bot-lab/bin/next-action.sh
  ./ai-core/millionaire/agents/bot-lab/bin/approval-packet.sh
  ./ai-core/millionaire/agents/bot-lab/bin/handoff.sh
  ./ai-core/millionaire/agents/bot-lab/bin/refresh-approval-preflight.sh

Then, only if Yuji explicitly approves the scoped refresh:

  ./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute
  ./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute

## Safe dry-runs / previews

  ./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --dry-run
  ./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --dry-run
  ./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh status
  ./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh report

## Observation workflow

  ./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh template
  ./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh append path/to/observation.json
  ./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh report
  ./ai-core/tradepractice/tools/pivot_paper_observation_workflow.sh status

## Bot Lab tmux

  tmux attach -t pivot-bot-lab
  ./ai-core/millionaire/agents/bot-lab/bin/status.sh
  ./ai-core/millionaire/agents/bot-lab/bin/launch-tmux.sh

## Task packets

  ./ai-core/millionaire/agents/bot-lab/bin/task.sh help
  ./ai-core/millionaire/agents/bot-lab/bin/task.sh list
  ./ai-core/millionaire/agents/bot-lab/bin/task.sh show TASK_ID

## Approval-gated / do not run casually

Network data refresh — requires explicit Yuji approval:
  ./ai-core/tradepractice/tools/pivot_binance_4h_data_refresh.sh --execute

Post-refresh local pipeline — run after approved refresh completes:
  ./ai-core/tradepractice/tools/pivot_post_refresh_pipeline.sh --execute

Paper launch — not represented here; use the paper runbook and explicit Yuji approval.

## Hard boundaries

Do not run without explicit approval:
  - paper/live launch
  - exchange/API keys
  - active config swaps
  - container start/stop/restart
  - network backfills/downloads
  - remote push

Notes:
  - Quality tiers are observation labels, not execution proof.
  - Local orderflow proxy is OHLCV-derived, not true orderflow.
EOF
