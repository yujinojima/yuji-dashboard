#!/usr/bin/env bash
# Cron job: refresh state/learning/trust_scores.json from trades.jsonl.
# Cadence: every 15 minutes. No Claude.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/_lib.sh"

JOB="trust_scorer"
preflight || exit 2
acquire_lock "$JOB" || exit 0

cd "$WORKSPACE"
run_job "$JOB" python3 "$WORKSPACE/ai-core/millionaire/tools/trust_scorer.py"
