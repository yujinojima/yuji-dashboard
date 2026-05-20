# TradingView Desktop launch fix (Linux) — 2026-05-20

The AI-driven side of the TradingView live-practice loop (live indicator reads via the `mcp__tradingview__*` tools) needs TradingView Desktop running with Chrome DevTools Protocol on port 9222. On this Linux box that path is currently blocked.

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

## Root cause (most likely)

`/opt/TradingView/chrome-sandbox` is `perm=755 uid=0 gid=0`. The standard Chromium setuid sandbox requires it to be `perm=4755` (setuid bit set, owned by root). Without that, Electron's sandbox helper refuses to start, and because TradingView's launcher rejects `--no-sandbox`, there is no flag-level workaround.

This is a well-known requirement for Chromium-derived Electron apps on Linux when not running under a sandbox-aware packaging system (snap, flatpak, AppImage with `--appimage-extract-and-run`, etc.).

## The fix (one-time, requires sudo)

Run this in a terminal:

```bash
sudo chmod 4755 /opt/TradingView/chrome-sandbox
```

Then verify:

```bash
stat -c '%a %U %G' /opt/TradingView/chrome-sandbox
# Expected: 4755 root root
```

After that, the AI can call `mcp__tradingview__tv_launch` and CDP on port 9222 will come up.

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
