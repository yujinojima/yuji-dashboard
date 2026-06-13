#!/usr/bin/env bash
# Launch Yuji Dashboard.
#
# The real dashboard lives in yujidashboard/ (data, tokens, .env, and the
# current server.mjs all live there). This root script just delegates to its
# idempotent launcher so there is a single source of truth.
DIR="$(cd "$(dirname "$0")" && pwd)"
exec "$DIR/yujidashboard/launch-dashboard.sh" "$@"
