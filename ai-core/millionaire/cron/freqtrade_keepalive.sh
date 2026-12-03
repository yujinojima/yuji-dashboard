#!/usr/bin/env bash
# Cron job: ensure the three freqtrade book processes stay running.
# Checks for each book's --config flag in `pgrep -fa freqtrade`. If a book is
# missing, reads the launch hint from freqtrade/launch.sh (or relaunches via
# the same docker-compose service used at boot).
# Cadence: every 5 minutes. Pure shell, no Claude.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/_lib.sh"

JOB="freqtrade_keepalive"
preflight || exit 2
acquire_lock "$JOB" || exit 0

COMPOSE_DIR="$WORKSPACE/freqtrade"
STATUS_DIR="$WORKSPACE/ai-core/millionaire/state/learning"
mkdir -p "$STATUS_DIR"
STATUS="$STATUS_DIR/freqtrade_keepalive.json"
KEEPALIVE_LOG="$COMPOSE_DIR/keepalive.log"

ts() { date -u +"%Y-%m-%dT%H:%M:%SZ"; }

# Map book → docker-compose service name
declare -A book_to_service=(
  [champion]="freqtrade-champion"
  [challenger-a]="freqtrade-challenger-a"
  [challenger-b]="freqtrade-challenger-b"
)

declare -A book_status=()
missing=()
for book in champion challenger-a challenger-b; do
  if pgrep -fa "config-${book}.json" >/dev/null 2>&1; then
    book_status[$book]="running"
  else
    book_status[$book]="missing"
    missing+=("$book")
  fi
done

action="none"
if [[ ${#missing[@]} -gt 0 ]]; then
  if command -v docker >/dev/null 2>&1 && [[ -f "$COMPOSE_DIR/docker-compose.yml" ]]; then
    action="relaunched"
    {
      echo "[$(ts)] keepalive relaunching missing books: ${missing[*]}"
      for b in "${missing[@]}"; do
        svc="${book_to_service[$b]}"
        (cd "$COMPOSE_DIR" && docker compose up -d "$svc")
      done
    } >>"$KEEPALIVE_LOG" 2>&1 &
  else
    action="missing_docker_or_compose"
  fi
fi

# Atomic status write so the dashboard can render the keepalive view safely.
tmp="$(mktemp "$STATUS.XXXXXX")"
{
  echo "{"
  echo "  \"ts\": \"$(ts)\","
  echo "  \"action\": \"$action\","
  if [[ ${#missing[@]} -gt 0 ]]; then
    echo "  \"missing\": [$(printf '"%s",' "${missing[@]}" | sed 's/,$//')],"
  else
    echo "  \"missing\": [],"
  fi
  echo "  \"books\": {"
  first=1
  for b in champion challenger-a challenger-b; do
    if [[ $first -eq 1 ]]; then first=0; else echo ","; fi
    printf "    \"%s\": \"%s\"" "$b" "${book_status[$b]}"
  done
  echo ""
  echo "  }"
  echo "}"
} > "$tmp"
mv "$tmp" "$STATUS"
