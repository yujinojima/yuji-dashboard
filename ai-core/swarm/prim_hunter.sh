#!/bin/bash
# Self-autonomous prim hunter — runs ONE analyst+implementer cycle on a rotating
# domain. Designed to be called repeatedly (every N minutes via cron), so each
# invocation advances the library by at most one prim, safely + idempotent.
set -u
# Cron has a minimal PATH — ensure claude CLI is reachable.
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
BASE="/home/yuji/Desktop/Yuji Project"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG="$BASE/ai-core/state/prim_hunter.log"
mkdir -p "$(dirname "$LOG")"

# Standing order (2026-04-24): prim_hunter runs continuously alongside
# interactive Claude and existing tmux sessions. User directive: "no more
# limiting yourself" + "have more than one running at all given times".
# No SKIP gates — fire every cron tick.

# Pick a domain in rotation based on epoch-min-6 to cycle roughly every 10m*6=hour
MIN=$(( $(date -u +%s) / 600 ))
DOMAINS=(tradepractice-freqtrade tradepractice-polymarket millionaire-crypto millionaire-equities millionaire-polymarket)
DOMAIN="${DOMAINS[$((MIN % ${#DOMAINS[@]}))]}"
echo "[$(date -u +%FT%TZ)] LAUNCH domain=$DOMAIN" >> "$LOG"

STAMP=$(date -u +%Y%m%dT%H%M%SZ)
case "$DOMAIN" in
  tradepractice-*)
    SESSION_NAME_OVERRIDE="tp-hunter-$STAMP" \
      MAX_CYCLES=1 MODEL_ANALYST=sonnet MODEL_IMPLEMENTER=sonnet \
      bash "$BASE/ai-core/tradepractice/launch.sh" >> "$LOG" 2>&1 &
    ;;
  millionaire-*)
    bash "$BASE/ai-core/millionaire/launch.sh" >> "$LOG" 2>&1 &
    ;;
esac
disown
