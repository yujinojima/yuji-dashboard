#!/usr/bin/env bash
# Render and locate/open the local Pivot Bot Lab HTML dashboard.
# Safe local helper: no trading, no keys, no network, no containers.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../../.." && pwd)"
RENDERER="$ROOT/ai-core/millionaire/agents/bot-lab/bin/render-status-html.py"
DASHBOARD="$ROOT/ai-core/plays/outputs/status/pivot-bot-lab-status.html"
OPEN=0

usage() {
  cat <<'EOF'
Usage: ai-core/millionaire/agents/bot-lab/bin/open-dashboard.sh [--print|--open|--help]

Renders the local Pivot Bot Lab dashboard and prints its file path.

Options:
  --print   Render and print the file path only. Default.
  --open    Render and open with xdg-open if available.
  --help    Show help.

Safety: local render/open only; no trading, no keys, no network, no containers.
EOF
}

while (($#)); do
  case "$1" in
    --print) OPEN=0 ;;
    --open) OPEN=1 ;;
    --help|-h) usage; exit 0 ;;
    *) printf 'ERROR: unknown argument: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

python3 "$RENDERER" --output "$DASHBOARD" >/tmp/pivot-dashboard-render.log

printf 'Dashboard rendered:\n%s\n' "$DASHBOARD"
printf 'File URL:\nfile://%s\n' "$DASHBOARD"
printf 'Boundary: local dashboard only; no trading/network/keys/containers.\n'

if [ "$OPEN" -eq 1 ]; then
  if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$DASHBOARD" >/tmp/pivot-dashboard-open.log 2>&1 &
    printf 'Opening with xdg-open...\n'
  else
    printf 'xdg-open not available; open the file path above manually.\n'
  fi
fi
