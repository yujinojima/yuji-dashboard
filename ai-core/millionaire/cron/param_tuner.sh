#!/usr/bin/env bash
# Cron job: nightly parameter tuner.
# Cadence: 04:30 UTC daily. No Claude.
#
# Day-1 behaviour: writes audit log entries marked status='collecting' for
# every (strategy × regime × tag) bucket until each has 30+ trades. Once a
# bucket clears the threshold, the tuner can propose param deltas. This run
# does NOT apply params unless --apply is passed.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/_lib.sh"

JOB="param_tuner"
preflight || exit 2
acquire_lock "$JOB" || exit 0

cd "$WORKSPACE"
# --apply enabled: tuner writes params.<strategy>.json files when buckets are active
run_job "$JOB" python3 "$WORKSPACE/ai-core/millionaire/tools/param_tuner.py" --apply
