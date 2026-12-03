#!/usr/bin/env bash
# Check the local Freqtrade runtime and TradingView MCP wiring before optimization.

set -u

ROOT="${ROOT:-/home/yuji/Desktop/YujiProject}"
FREQTRADE_DIR="${FREQTRADE_DIR:-$ROOT/freqtrade}"
USER_DATA="$FREQTRADE_DIR/user_data"
MCP_CONFIG="${MCP_CONFIG:-/home/yuji/.claude/.mcp.json}"
TV_MCP_DIR="${TV_MCP_DIR:-/home/yuji/tradingview-mcp-jackson}"

status=0

check_file() {
  local path="$1"
  if [ -f "$path" ]; then
    printf "OK   %s\n" "$path"
  else
    printf "MISS %s\n" "$path"
    status=1
  fi
}

check_dir() {
  local path="$1"
  if [ -d "$path" ]; then
    printf "OK   %s\n" "$path"
  else
    printf "MISS %s\n" "$path"
    status=1
  fi
}

echo "== Freqtrade runtime =="
check_dir "$FREQTRADE_DIR"
check_dir "$USER_DATA"
check_file "$FREQTRADE_DIR/docker-compose.yml"
check_file "$USER_DATA/requirements.txt"
check_file "$USER_DATA/config.json"
check_file "$USER_DATA/config-usd-live.json"
check_file "$USER_DATA/config-champion.json"
check_file "$USER_DATA/config-challenger-a.json"
check_file "$USER_DATA/config-challenger-b.json"
check_dir "$USER_DATA/strategies"

if [ -d "$USER_DATA/strategies" ]; then
  strategy_count="$(find "$USER_DATA/strategies" -maxdepth 1 -name '*.py' | wc -l | tr -d ' ')"
  printf "INFO strategies=%s\n" "$strategy_count"
  [ "$strategy_count" -gt 0 ] || status=1
fi

echo
echo "== Docker containers =="
if command -v docker >/dev/null 2>&1; then
  for name in freqtrade-champion freqtrade-challenger-a freqtrade-challenger-b; do
    if docker inspect "$name" >/dev/null 2>&1; then
      state="$(docker inspect "$name" --format '{{.State.Status}} restart={{.RestartCount}} error={{.State.Error}}')"
      printf "INFO %s %s\n" "$name" "$state"
    else
      printf "MISS container %s\n" "$name"
      status=1
    fi
  done
else
  echo "MISS docker command"
  status=1
fi

echo
echo "== TradingView MCP =="
check_file "$MCP_CONFIG"
check_dir "$TV_MCP_DIR"
check_file "$TV_MCP_DIR/src/server.js"
check_file "$TV_MCP_DIR/rules.json"

if [ -f "$MCP_CONFIG" ] && grep -q "tradingview-mcp-jackson/src/server.js" "$MCP_CONFIG"; then
  echo "OK   MCP config contains tradingview-mcp-jackson"
else
  echo "MISS MCP config tradingview entry"
  status=1
fi

exit "$status"
