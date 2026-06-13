#!/usr/bin/env bash
# Yuji Dashboard launcher — idempotent start + browser open.

set -u
SCRIPT="$(readlink -f "$0")"
DIR="$(dirname "$SCRIPT")"
PORT="${DASHBOARD_PORT:-3777}"
PID_FILE="$DIR/dashboard.pid"
LOG_FILE="$DIR/dashboard.log"
URL="http://127.0.0.1:${PORT}/"

is_running() {
  [ -f "$PID_FILE" ] || return 1
  local pid
  pid="$(cat "$PID_FILE" 2>/dev/null || true)"
  [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null
}

if ! is_running; then
  cd "$DIR"
  nohup /usr/bin/env node "$DIR/server.mjs" >> "$LOG_FILE" 2>&1 &
  echo $! > "$PID_FILE"
  disown || true
  # Give the server a moment to bind the port before opening browser.
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    if (exec 3<>/dev/tcp/127.0.0.1/"$PORT") 2>/dev/null; then
      exec 3<&- 3>&- 2>/dev/null || true
      break
    fi
    sleep 0.3
  done
fi

# Open in default browser if a display is available (skip on headless autostart).
if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && command -v xdg-open >/dev/null 2>&1; then
  xdg-open "$URL" >/dev/null 2>&1 &
fi

exit 0
