# One-Terminal Access Runbook

How to reach the durable tmux session on `yuji-linux` from the phone or the Mac.

Design: [specs/2026-12-04-one-terminal-ops-design.md](specs/2026-12-04-one-terminal-ops-design.md)

---

## The one command

```bash
./tron-up
```

From the workspace root, or `tron-up` from anywhere (it is symlinked into
`~/.local/bin`). It ensures the session exists and attaches the view that suits
the device:

| Terminal width | View | Window |
|---|---|---|
| under 100 columns | `phone` | `tron` — the front door, unsplit |
| 100 columns or more | `desk` | `floor` — project agents, tiled |

Force it either way with `tron-up phone` or `tron-up desk`.

Run it from inside tmux and it uses `switch-client` instead of attaching —
attaching a session from within itself is an error.

## Moving around

| Key | Does |
|---|---|
| `prefix` `0` | the `tron` window — talk to Tron |
| `prefix` `1` | the `floor` window — watch the agents |
| `prefix` `d` | detach; everything keeps running |
| `prefix` `z` | zoom one floor pane (window-level: affects every client on that window) |

**Both views at once on the desktop.** A tmux pane only renders in its own
window, so Tron cannot be on screen beside the agents in a single client. Open
two terminal tabs instead, each attaching its own grouped session:

```bash
tron-up desk     # tab 1 — floor
tron-up phone    # tab 2 — tron
```

Your terminal emulator does the splitting, which has none of tmux's
shared-window constraints.

## Phone setup (Termius)

Host configuration:

| Field | Value |
|---|---|
| Hostname | `yuji-linux` (or `100.101.176.47`) |
| Username | `yuji` |
| Startup command | `$HOME/.local/bin/tron-up` |

No argument needed: Termius reports a narrow terminal, so `tron-up` picks the
phone view by itself.

### Transport is not finished yet

**Current state (2026-12-04): you cannot SSH in yet.** `openssh-server` is
inactive, and Tailscale SSH is half-configured — the preference is on
(`RunSSH: true`) but the node is not serving: it advertises zero SSH host keys
and connections to port 22 are refused.

Pick one of these. Both need a privileged step that has to be run by hand.

**Option A — Tailscale SSH (recommended).** No keys on the phone, nothing
listening outside the tailnet, auth by tailnet identity.

```bash
sudo tailscale set --ssh
sudo systemctl restart tailscaled
```

Then confirm it is actually serving — the preference alone is not enough:

```bash
tailscale status --json | jq '.Self.sshHostKeys | length'   # must be > 0
ssh yuji-linux 'echo ok'
```

If host keys stay at 0, the tailnet ACL is missing an `ssh` rule. Add one in the
admin console (Access Controls) along these lines, then re-check:

```json
"ssh": [
  { "action": "accept", "src": ["autogroup:member"],
    "dst": ["autogroup:self"], "users": ["autogroup:nonroot", "yuji"] }
]
```

**Option B — OpenSSH.** Works without touching the tailnet policy, at the cost
of key management on the phone and a listening service.

```bash
sudo systemctl enable --now ssh
```

Keep it bound to the tailnet interface rather than exposed publicly.

## Survivability

`yuji-tmux.service` is a systemd **user** service, enabled, with linger on — so
the session is created at boot before anyone attaches.

```bash
systemctl --user status yuji-tmux.service
```

Verified: two consecutive `systemctl --user restart yuji-tmux.service` cycles
both produce `0 tron claude` and `1 floor bash`. A full reboot has not been
tested yet — worth doing once.

The `tron` window runs a shell that launches Tron, not Tron directly. If Claude
exits, the pane falls back to a prompt and the window stays; type `tron` to
bring it back. The window never disappears.

## Recovery

| Symptom | Fix |
|---|---|
| no `yuji` session | `yuji-session ensure` |
| session wedged | `systemctl --user restart yuji-tmux.service` |
| Tron pane at a shell prompt | type `tron` |
| floor pane dead | `tron-dispatch <project> "<brief>" --fresh` |
| panes untidy | `prefix` `:` then `select-layout tiled` |
| agent panes unlabelled | the label is a tmux user option; `tron-status` is authoritative |

## The decision mirror

```bash
tron-mirror-decisions          # since-last, commits and pushes the vault
tron-mirror-decisions --all    # rebuild everything
tron-decide "<title>" "<why>"  # record one by hand
```

`yuji-mirror.timer` is installed but **not enabled**, because enabling it makes
the machine push to `github.com/yujinojima/obsidian-trades` every hour. Turn it
on when you want that:

```bash
systemctl --user enable --now yuji-mirror.timer
```

The backlog (730 notes) is already mirrored and committed in the vault, but
**not pushed** — so the phone will not see it until you push:

```bash
git -C obsidian_trade_journals push
```
