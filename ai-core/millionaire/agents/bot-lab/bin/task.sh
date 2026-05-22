#!/usr/bin/env bash
# Pivot Bot Lab task packet helper.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
STATE_DIR="$ROOT/ai-core/millionaire/state/bot-lab/tasks"
mkdir -p "$STATE_DIR"

usage() {
  cat <<'EOF'
Usage:
  task.sh help
  task.sh new --title T --owner ROLE --reviewer ROLE --why WHY --acceptance A --boundary B [--files F] [--allowed C] [--forbidden C]
  task.sh list
  task.sh show TASK_ID
  task.sh status TASK_ID queued|active|review|accepted|rejected|archived

Creates local Markdown task packets for the Pivot Bot Lab agent cast.
No trading commands are run by this helper.
EOF
}

utc_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }
slugify() {
  tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-|-$//g; s/-+/-/g' | cut -c1-60
}

get_field() {
  local key="$1"; shift
  local default="${1:-}"
  local value="$default"
  while [ "$#" -gt 0 ]; do
    case "$1" in
      "$key") shift; value="${1:-}" ;;
    esac
    shift || true
  done
  printf '%s' "$value"
}

cmd_new() {
  local title owner reviewer why acceptance boundary files allowed forbidden
  title="$(get_field --title "" "$@")"
  owner="$(get_field --owner "" "$@")"
  reviewer="$(get_field --reviewer "" "$@")"
  why="$(get_field --why "" "$@")"
  acceptance="$(get_field --acceptance "" "$@")"
  boundary="$(get_field --boundary "" "$@")"
  files="$(get_field --files "TBD" "$@")"
  allowed="$(get_field --allowed "offline/local inspection, docs, tests" "$@")"
  forbidden="$(get_field --forbidden "live trading; paper launch; keys; active configs; container restarts; network backfills; remote push" "$@")"

  for pair in title "$title" owner "$owner" reviewer "$reviewer" why "$why" acceptance "$acceptance" boundary "$boundary"; do :; done
  if [ -z "$title" ] || [ -z "$owner" ] || [ -z "$reviewer" ] || [ -z "$why" ] || [ -z "$acceptance" ] || [ -z "$boundary" ]; then
    echo "ERROR: missing required field" >&2
    usage >&2
    exit 2
  fi

  local stamp slug id path
  stamp="$(date -u +%Y%m%dT%H%M%SZ)"
  slug="$(printf '%s' "$title" | slugify)"
  id="$stamp-$slug"
  path="$STATE_DIR/$id.md"

  cat > "$path" <<EOF
# Bot Lab task — $title

id: $id
created_at_utc: $(utc_now)
status: queued
owner: $owner
reviewer: $reviewer

## Why now

$why

## Acceptance

$acceptance

## Boundary

$boundary

## Files expected

$files

## Commands allowed

$allowed

## Commands forbidden

$forbidden

## Work notes

TBD

## Review

TBD
EOF
  echo "$path"
}

cmd_list() {
  if ! find "$STATE_DIR" -maxdepth 1 -name '*.md' -type f | grep -q .; then
    echo "No Bot Lab tasks yet."
    return 0
  fi
  for f in "$STATE_DIR"/*.md; do
    [ -f "$f" ] || continue
    local id status owner reviewer title
    id="$(basename "$f" .md)"
    status="$(grep -m1 '^status:' "$f" | cut -d: -f2- | xargs || true)"
    owner="$(grep -m1 '^owner:' "$f" | cut -d: -f2- | xargs || true)"
    reviewer="$(grep -m1 '^reviewer:' "$f" | cut -d: -f2- | xargs || true)"
    title="$(head -1 "$f" | sed 's/^# Bot Lab task — //')"
    printf '%-72s  %-8s owner=%-8s reviewer=%-8s %s\n' "$id" "$status" "$owner" "$reviewer" "$title"
  done | sort
}

cmd_show() {
  local id="${1:-}"
  [ -n "$id" ] || { echo "ERROR: show requires TASK_ID" >&2; exit 2; }
  local path="$STATE_DIR/$id.md"
  [ -f "$path" ] || { echo "ERROR: task not found: $id" >&2; exit 2; }
  cat "$path"
}

cmd_status() {
  local id="${1:-}" status="${2:-}"
  [ -n "$id" ] && [ -n "$status" ] || { echo "ERROR: status requires TASK_ID STATUS" >&2; exit 2; }
  case "$status" in queued|active|review|accepted|rejected|archived) ;; *) echo "ERROR: invalid status: $status" >&2; exit 2 ;; esac
  local path="$STATE_DIR/$id.md"
  [ -f "$path" ] || { echo "ERROR: task not found: $id" >&2; exit 2; }
  python3 - "$path" "$status" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
status = sys.argv[2]
text = p.read_text()
lines = text.splitlines()
for i, line in enumerate(lines):
    if line.startswith('status:'):
        lines[i] = f'status: {status}'
        break
else:
    lines.insert(1, f'status: {status}')
p.write_text('\n'.join(lines) + '\n')
PY
  echo "updated $id -> $status"
}

case "${1:-help}" in
  help|-h|--help) usage ;;
  new) shift; cmd_new "$@" ;;
  list) shift; cmd_list "$@" ;;
  show) shift; cmd_show "$@" ;;
  status) shift; cmd_status "$@" ;;
  *) echo "ERROR: unknown command: $1" >&2; usage >&2; exit 2 ;;
esac
