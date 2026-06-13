#!/usr/bin/env bash
# Launch Yuji Dashboard

DIR="$(cd "$(dirname "$0")" && pwd)"
echo "Starting Yuji Dashboard..."
node "$DIR/server.mjs"
