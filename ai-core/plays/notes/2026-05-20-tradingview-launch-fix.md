# TradingView Desktop launch fix (Linux) — 2026-05-20

> **Status (updated 2026-05-20 14:49 local):** Fixed. TradingView Desktop running on Linux with CDP on port 9222 via the recipe below. Root cause was inherited `ELECTRON_RUN_AS_NODE=1` in the Claude Code shell, **not** the sandbox or apparmor.

The AI-driven side of the TradingView live-practice loop (live indicator reads via the `mcp__tradingview__*` tools) needs TradingView Desktop running with Chrome DevTools Protocol on port 9222. On this Linux box that path was initially blocked.

## What I observed

- `mcp__tradingview__tv_launch` reports success but `cdp_ready: false`.
- The spawned `/opt/TradingView/tradingview` process exits cleanly (exit code 0) within ~1 second.
- `strace -f` shows only ~487 syscalls before exit_group(0) — way too few for an Electron app to finish initialising. No FATAL/abort/kill signals.
- The Linux binary's argument parser rejects standard Electron/Chromium flags as `bad option` and exits with code 9 if any unknown flag is passed:
  - `--remote-debugging-port=9222` → rejected.
  - `--no-sandbox` → rejected.
  - `--password-store=basic` → rejected.
- Stale `~/.config/TradingView/Singleton*` lock files from 2026-05-17 were removed, but launches still exit immediately.
- The TradingView app log directory (`~/.config/TradingView/logs/`) has no new entries from today, confirming the binary bails out before its own logger initialises.

## Actual root cause

`ELECTRON_RUN_AS_NODE=1` was set in the Claude Code shell environment (and inherited by the spawned MCP server processes that handle `mcp__tradingview__tv_launch`). Source: `node-gyp-build` inside `~/.claude/plugins/cache/thedotmack/claude-mem/.../node-gyp-build/node-gyp-build.js` — a transitive dep of the claude-mem plugin sets that variable on Electron processes, and the child env inherits it.

With `ELECTRON_RUN_AS_NODE=1` set, the `/opt/TradingView/tradingview` binary stops being an Electron GUI launcher and behaves like a vanilla Node.js interpreter:

- bare launch — silently exits because there is no script to run (no app entrypoint).
- `--remote-debugging-port=9222` — node's CLI parser rejects it as `bad option`, exit code 9.
- `tradingview://chart` — node tries to resolve it as a CJS module path and throws `Cannot find module`.
- `/opt/TradingView/resources/app.asar` — node loads `app.asar/index.js`, which immediately tries `require('electron')` and throws `MODULE_NOT_FOUND` (Electron's main process API is only available when the binary runs as Electron, not as node).

That is why every `mcp__tradingview__tv_launch` call reported `cdp_ready: false` and the process died in <1s with no log output and no Chromium init — the binary was never running as a browser in the first place.

The sandbox/apparmor work below was also necessary on Ubuntu 24.04 — they just weren't the primary blocker.

## Working launch recipe (Linux)

```bash
# 1. One-time setuid on the Chromium sandbox helper (Ubuntu 24.04 requirement).
sudo chmod 4755 /opt/TradingView/chrome-sandbox
# or via GUI prompt:
pkexec chmod 4755 /opt/TradingView/chrome-sandbox

# 2. Load the apparmor profile that ships with the .deb (needed for user namespaces
#    on Ubuntu 24.04 with kernel.apparmor_restrict_unprivileged_userns=1).
pkexec apparmor_parser -r /etc/apparmor.d/tradingview

# 3. Remove any stale Singleton lock files (only if the app was previously force-killed).
rm -f ~/.config/TradingView/Singleton*

# 4. Launch with a clean env that does NOT include ELECTRON_RUN_AS_NODE.
env -i HOME="$HOME" USER="$USER" DISPLAY=:0 \
    XAUTHORITY="$HOME/.Xauthority" \
    XDG_RUNTIME_DIR=/run/user/$(id -u) \
    DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus" \
    PATH=/usr/bin:/bin \
    /opt/TradingView/tradingview --remote-debugging-port=9222 &
```

Verify:

```bash
ss -ltn '( sport = :9222 )'        # expect a listener on 127.0.0.1:9222
cat ~/.config/TradingView/DevToolsActivePort   # expect today's timestamp and "9222"
curl -fsS http://127.0.0.1:9222/json/version   # expect a JSON response
```

Then `mcp__tradingview__tv_health_check` returns `success: true, cdp_connected: true` and the AI loop is unblocked.

## Caveat for `mcp__tradingview__tv_launch`

`tv_launch` will continue to fail in this Claude Code session because the MCP server processes spawned at session start already inherited `ELECTRON_RUN_AS_NODE=1` from the parent. The launcher recipe above bypasses the MCP and uses an `env -i` clean environment.

A more permanent fix is to either:

- restart Claude Code from a shell where `ELECTRON_RUN_AS_NODE` is unset (the simplest cure), or
- patch the claude-mem plugin / its `node-gyp-build` to not leak this env var into the parent shell.

Once the desktop is up with CDP, `tv_health_check`, `chart_*`, `data_*`, `ui_*`, and `capture_screenshot` all work normally — that's how the 2026-05-20 live read was captured.

## Earlier (and still relevant) Ubuntu 24.04 plumbing

## The chmod (still needed on Ubuntu 24.04)

```bash
sudo chmod 4755 /opt/TradingView/chrome-sandbox
stat -c '%a %U %G' /opt/TradingView/chrome-sandbox   # expect: 4755 root root
```

This is necessary but, on its own, **not sufficient** — see the `ELECTRON_RUN_AS_NODE` section above for the actual blocker that took the longest to find.

## Why I did not run this for you

`chmod 4755` requires `sudo`. Privilege escalation is outside the play's safety boundary (no live trades, no container changes, no privilege escalation without explicit approval). Once you've run the command (or chosen another path), ping me and I'll resume the AI-driven side.

## Alternative paths that don't need sudo

| Path | Pros | Cons |
|---|---|---|
| `sudo chmod 4755 /opt/TradingView/chrome-sandbox` | One-time fix; restores full AI ↔ Desktop loop | Needs sudo |
| Reinstall TradingView via Flatpak/Snap | Sandboxed; no setuid dance | Different install; you'd re-login |
| Use TradingView in your default browser | Works now; you read the chart manually | AI can't read live indicator values; only manual JSON input |
| Wait until paid plan + browser MCP integration | No sudo, no reinstall | More plumbing |

For today's session I'm taking the **browser path** so you still see live charts and can drive the practice logger by hand.

## Once CDP is up, the AI flow is

```text
mcp__tradingview__tv_health_check
→ chart_set_symbol BINANCE:BTCUSDT
→ chart_set_timeframe 240
→ chart_manage_indicator add (each item in the order-flow stack)
→ data_get_study_values                ← live indicator readings
→ (write into TradingView state input JSON)
→ tradingview_practice_logger.py --allocator-merge
→ tradingview_practice_report.py
```

Nothing in this flow places trades or restarts Freqtrade. Same safety boundary as the rest of the play.
