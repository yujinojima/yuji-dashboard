# One-Terminal Ops System — Design

**Date:** 2026-12-04
**Status:** Awaiting approval
**Author:** Claude (brainstormed with Yuji)

---

## Intent and why

Yuji runs many projects at once (parallax-studios, aera-clan, AERA Shopify, ALLOK8R,
millionaire, and others in `ai-core/configs/projects.json`). Today, working across them
means opening separate sessions, re-establishing context in each, and losing the
reasoning behind decisions when a session ends.

The goal is **one durable terminal on the Linux box** that he can attach to from his
phone (Termius over Tailscale) or his Mac, which never dies when a connection drops,
where a single secretary agent (Tron) is the only thing he has to talk to, and where the
project agents are visible as panes he can glance at rather than terminals he has to
type into.

The stated priority is **frictionless on the operator's end**. Every design choice below
is resolved in favour of "fewer keystrokes for Yuji", even when that costs more
machinery on the implementation side.

The second goal is **decision durability**: the reasoning behind choices should survive
in a readable form outside any context window, so reopening a project doesn't mean
re-deriving why it is shaped the way it is.

---

## Goals

1. One long-lived tmux session on `yuji-linux` that survives SSH drops, client
   disconnects, and reboots.
2. Attach from phone and see **only** the Tron pane; attach from Mac or Linux desktop
   and see the full grid. Neither client's layout disturbs the other's.
3. Yuji talks to Tron in natural language. Tron starts, briefs, and reports on project
   agents. Yuji never types into a project pane unless he wants to.
4. Tron answers "what's the state of everything" cheaply — by reading state files on
   disk, not by replaying transcripts or scraping pane output.
5. Decisions land automatically in an Obsidian vault as readable, linked notes.
6. An Apple Calendar agent that can read and write Yuji's iCloud calendar.

## Non-goals

- A web dashboard. `yujidashboard` already exists and is out of scope.
- Replacing `conductor` or `goal-orchestrator`. This system *launches* them; their
  internal operating models are unchanged.
- Running agents on the MacBook. The Mac is a viewing client only. (It is offline most
  of the time — see Constraints.)
- Replacing claude-mem. It stays as the canonical ledger; Obsidian is a readable mirror.
- Mobile *editing* of code. The phone is for triage, direction, and status.

## Anti-goals

These would make the project a failure even if it technically worked:

- **Tron's context filling with relay chatter.** If Tron proxies live conversation
  between Yuji and project agents, its window fills with text it doesn't need and the
  secretary degrades over a day. Status must come from files.
- **Phone attach squashing the desktop layout.** A naive `tmux attach` from the phone
  resizes every client to the smallest one. If attaching from the couch wrecks the
  desktop grid, the system is worse than no system.
- **A system that needs maintenance to stay alive.** If Yuji has to remember to restart
  something after a reboot, it will rot.
- **More typing than today.** If dispatching work takes more keystrokes than just
  opening a terminal and running `claude`, the project has failed its own premise.

---

## Constraints (verified 2026-12-04)

| Fact | Value | Implication |
|---|---|---|
| tmux | 3.4 | Grouped sessions, hooks, `display-popup` available. **Probed:** clients on different windows keep independent view and size; `window_zoomed_flag` is window-level, shared across clients. |
| Tron launcher | `tron()` shell function, `~/.bashrc:157` | Already appends `tron/build/tron-linux.md` and mounts the Mac. Reuse it; extract to a real executable. |
| sshd | **inactive** | Cannot SSH in as-is. Resolved below. |
| Tailscale | up; `yuji-linux` 100.101.176.47, iPhone online, Mac offline (last seen 4m) | Tailnet is the transport. Mac is intermittent. |
| claude CLI | 2.1.336 at `~/.local/bin/claude` | Supports interactive and `-p` non-interactive modes. |
| claude-mem | SQLite `~/.claude-mem/claude-mem.db`, `observations` table, 17,097 rows, 724 of `type='decision'` | Mirror is a read-only query. No new capture plumbing. |
| Obsidian vault | `obsidian_trade_journals/`, git repo, remote `github.com/yujinojima/obsidian-trades`, currently contains only `Branding/` | Already syncable. Despite the name it is no longer trade-journal-only. |
| Project registry | `ai-core/configs/projects.json` | Single source of truth for paths and Ralph status. Dispatch reads it. |
| Conductor state | `product/conductor.json`, `features/*/state.json` per repo | Already the durable state Tron should read for status. |

---

## Approaches considered

**A — Panes as plain terminals (operator drives).**
Tron reports what needs doing; Yuji switches windows and types the instruction himself.
No machinery; works today with just a tmux config.
*Rejected:* every dispatch costs typing on a phone keyboard, which is precisely the
friction the project exists to remove.

**B — Tron as pane conductor. ← chosen**
A small set of shell scripts lets Tron create or reuse a window per project, launch
Claude inside it, and push a brief in. Tron reads state files for status. Yuji talks only
to Tron; project panes are something he watches, not something he types into.
*Trade-off:* a few hundred lines of shell to write and maintain, and dispatch is
fire-and-forget rather than conversational.
*Chosen because* it is the only option where "frictionless" is literally true, and
because the workspace is already shaped for it — conductor and goal-orchestrator
already persist their state to disk for exactly this kind of cheap reading.

**C — No panes; background tasks inside one session.**
One Claude session fans out internally using its own background task machinery.
*Rejected:* everything lands in one context window (which is the problem being solved),
there is no per-project isolation, and it discards the visible-agents view Yuji
explicitly asked for.

**Decision:** Option B, confirmed by Yuji 2026-12-04.

---

## The design

### 1. Transport — Tailscale SSH

**My call:** enable Tailscale SSH rather than `openssh-server`.

```
tailscale set --ssh
```

Auth comes from tailnet identity, so there are no keys to generate, copy to the phone,
or rotate. Nothing listens outside the tailnet. Termius connects to `yuji-linux` (or
`100.101.176.47`) with no credential stored on the device.

*Rejected alternative:* enabling sshd. It works, but it means key management on the
phone and a listening service, for no benefit on a tailnet that already authenticates.

### 2. Session topology — two windows, per-device views

#### The constraint that drives this

A tmux pane displays only in the window it belongs to. So Tron beside the agents means
one shared window; Tron alone on the phone means Tron in its own window. Both cannot
hold at once.

The obvious escape hatch — keep everything in one window and zoom Tron's pane on the
phone — **does not work.** Probed on this machine (tmux 3.4): zoom is a *window-level*
flag, shared by every client viewing that window. Zooming on the phone would zoom the
desktop too.

What does work, same probe: two clients on **different windows** keep fully independent
current-window and geometry.

#### The topology

One session named `yuji`, two windows that matter:

```
yuji:0  tron      ← Tron alone. The front door. Phone's home.
yuji:1  floor     ← project agents, tiled as panes. Desktop's home.
                    pane 0 parallax | pane 1 aera | pane 2 calendar | ...
```

Devices attach through **grouped sessions** — same window list, independent views:

```
tmux new-session -A -t yuji -s desk    # Mac / Linux desktop → opens on floor
tmux new-session -A -t yuji -s phone   # iPhone → opens on tron, unsplit
```

- **Phone** sits on `yuji:0` and sees one pane: Tron. The floor still runs; it is simply
  not displayed. `prefix+1` reaches it if ever wanted.
- **Desktop** sits on `yuji:1` to watch the agents, `prefix+0` to talk to Tron.
- **Both at once on the desktop:** open two terminal tabs or splits, each attaching its
  own grouped session (`desk`, `desk2`), one pinned to `tron` and one to `floor`. The
  terminal emulator does the splitting, which has none of tmux's shared-window
  constraints.

Set on the session:

```
set -g window-size latest       # whichever client is active drives the size
set -g aggressive-resize on
```

With `latest`, if both clients do land on the same window, the one actively being used
wins the geometry — so the phone can't leave the desktop layout squashed.

**Decision:** Option (a), two windows, chosen by Yuji 2026-12-04.
*Rejected:* one shared grid window with Tron and agents together. It delivers the
single glanceable view with no toggling, but the phone would then render the full grid on
a 6-inch screen, and active-client resizing would make the desktop layout jump whenever
the phone attached.

#### What the floor looks like

Desktop, on `yuji:1`:

```
┌─ parallax ─────────────┬─ aera-clan ────────────┐
│ goal-orchestrator      │ conductor              │
│ Sprint 11 · checkout   │ M1 briefs → 11 reqs    │
│ ⠋ writing tests...     │ gate 0 ✓               │
├─ calendar ─────────────┴────────────────────────┤
│ 3 events unsynced                               │
└─────────────────────────────────────────────────┘
```

`prefix+0`, or the phone:

```
┌─ tron ──────────────────┐
│ > status                │
│ parallax  S11 billing   │
│ aera      M1 gate 0 ✓   │
│ calendar  3 unsynced    │
│                         │
│ > push aera to M1       │
│ → floor pane 1          │
└─────────────────────────┘
```

### 3. Attach — one command

A single root entry point brings the whole thing up:

```
./tron-up            # from the workspace root
tron-up              # from anywhere (symlinked into ~/.local/bin)
tron-up phone        # force the phone view
```

Following the existing `start.sh` convention, root `tron-up` is a thin delegator to
`ai-core/bin/yuji-up`, which:

1. runs `yuji-session ensure` (idempotent — creates the session only if absent),
2. picks the view: an explicit argument wins; otherwise a terminal narrower than 100
   columns gets `phone` and anything wider gets `desk`, so Termius lands on Tron with no
   argument and the desktop lands on the floor,
3. attaches via `yuji-attach`, or `switch-client` when already inside tmux — attaching a
   session inside itself is an error, and this is the common case when running it from a
   pane.

The underlying attach is `tmux new-session -A -t yuji -s <desk|phone>`. `-A` attaches if
the grouped session exists and creates it if not, so one command is correct on first
connect and every reconnect — no branching, no "is it already running" check.

Termius stores it as the host's startup command:

```
ssh yuji-linux -t '$HOME/.local/bin/tron-up'
```

### 4. Survivability — systemd user service

A `systemd --user` unit starts the `yuji` session at boot — creating window 0 with
`ai-core/bin/tron` running in it, and an empty `floor` window — so the session exists
before anyone attaches:

```
~/.config/systemd/user/yuji-tmux.service   (Type=forking; creates yuji:0 tron + yuji:1 floor)
loginctl enable-linger yuji                 (so it runs without an active login)
```

This addresses the "needs maintenance to stay alive" anti-goal. After a reboot, Yuji
attaches and it's there.

### 5. Dispatch — `tron-dispatch`

New scripts live in `ai-core/bin/` — a new directory for **operator-facing executables**,
symlinked into `~/.local/bin` (already on `PATH`). The existing `ai-core/scripts/` stays
what it is: helpers agents invoke by path (`activate-patterns.mjs`, `ralph.sh`, the
openclaw loops). Keeping the two separate means `tron-*` commands are discoverable by
tab-completion without putting twenty openclaw loop scripts on `PATH`.

#### Prerequisite: a real `tron` executable

A `tron` launcher already exists — the shell function at `~/.bashrc:157`, which runs
`claude --append-system-prompt-file ai-core/tron/build/tron-linux.md` after attempting
the MacBook sshfs mount. The design reuses it rather than inventing a second launcher.

One change is required: it is a shell *function*, so neither systemd nor `tron-dispatch`
can call it. Extract the body into `ai-core/bin/tron` as a real executable and reduce the
`.bashrc` entry to a one-line passthrough, so interactive use, boot-time startup, and
scripted dispatch all go through the same code path.

The Mac-mount step stays as-is: it already degrades gracefully when the MacBook is
offline (prints a warning, continues without `--add-dir`), which is the normal case at
boot.

```
tron-dispatch <project>[@<worktree>] "<brief>"  [--skill conductor|goal-orchestrator] [--fresh]
```

Behaviour:

1. Resolve `<project>` against `ai-core/configs/projects.json`. Unknown project → exit
   non-zero with the list of valid names. Never guess a path.
   With an `@<worktree>` suffix, resolve via `git -C <path> worktree list` and fail if no
   worktree matches — Yuji works in per-feature worktrees heavily (the parallax M3
   branches are the current example), so dispatch must target them directly.
2. Find or create the project's **pane on `yuji:1` (floor)**, titled `<project>` (or
   `<project>@<worktree>`). If the pane exists and holds a live Claude process, reuse it.
   Otherwise `split-window` on the floor, re-tile, `cd` to the resolved path, and launch
   Claude there.
3. Wait for the pane to be ready — poll `capture-pane` for Claude's prompt, with a
   timeout and a clear error — then push the brief in via `tmux send-keys`, formatted
   with Tron's existing Task Brief template (`ai-core/prompts/tron-task-template.md`)
   including the Linux profile's revenue tag and time-to-revenue lines.
4. Append one line to `ai-core/logs/dispatches.jsonl`:
   `{ts, project, window, skill, brief_hash, revenue_tag}`.
5. Print the floor pane index so Tron can tell Yuji where to look ("→ floor pane 1").

**Ralph guard:** the Ralph-enabled projects (per the registry: ALLOK8R,
The-Life-Experiment, yujinojimasite, parallax-studios) must not receive a
`--skill goal-orchestrator` dispatch unless Yuji names it explicitly. This mirrors rule
3 in `ai-core/tron/router.md` — starting goal-orchestrator on a Ralph project forks its
`prd.json`/`progress.txt` state. The script enforces it rather than trusting the caller:
it refuses and explains, requiring `--force-orchestrator` to override.

**My call:** `send-keys` into an interactive Claude rather than `claude -p`. Non-
interactive would be cleaner to script, but Yuji wants to *see* the agent working and be
able to take over a pane by typing into it. Interactive preserves both.

### 6. Status — `tron-status`

```
tron-status [project]
```

Reads, per active project, without touching any transcript:

- `git -C <path> status --short` and current branch
- `product/conductor.json` and `features/*/state.json` where present
- `prd.json` / `progress.txt` for Ralph projects
- tmux window liveness (does the pane still hold a running Claude?)
- the tail of `ai-core/logs/dispatches.jsonl`

Emits a compact table — the thing Tron renders in its pane and reads aloud on request.
This is the mechanism that keeps the "no relay chatter" anti-goal satisfied: Tron's
status knowledge costs one script's output, not a conversation.

### 7. Decision log → Obsidian

**My call:** a new `Decisions/` folder inside the existing `obsidian_trade_journals`
vault, rather than a new vault. It is already a git repo with a GitHub remote, so phone
and Mac sync comes free, and Obsidian mobile can open it today. (The vault's name is now
a misnomer — it holds only `Branding/`. Renaming it is a separate, larger change
touching the registry and the remote; out of scope here.)

```
tron-mirror-decisions [--since <date>] [--all]
```

Queries `~/.claude-mem/claude-mem.db`:

```sql
SELECT id, project, title, subtitle, facts, narrative, created_at
FROM observations WHERE type = 'decision' ...
```

and writes one note per decision:

```
Decisions/<project>/YYYY-MM-DD-<slug>.md
```

with frontmatter (`project`, `date`, `mem_id`, `tags`) and the facts rendered as a list.
`mem_id` makes the mirror idempotent — re-running never duplicates a note.

Also maintains `Decisions/<project>/Index.md` with reverse-chronological links, giving
the "decision tree" shape: a project index linking dated decisions, each note linking to
the project's other decisions via Obsidian `[[wikilinks]]`.

A manual escape hatch for things worth keeping that claude-mem didn't catch:

```
tron-decide "<title>" "<the reasoning>"
```

writes a note in the same shape, tagged `manual`.

**Trigger:** run on a timer (hourly via the same systemd user scope) plus on demand.
**My call:** not on a git hook. Hooks fire per commit, and decisions aren't
commit-shaped — several land in one session with no commit, and some commits carry none.

The vault is committed and pushed by the same script so the phone sees new notes without
Yuji doing anything.

### 8. Apple Calendar agent

**My call:** CalDAV against iCloud from the Linux box, with an app-specific password.

Yuji did not pick between this and a Mac-resident agent, and my stated lean was CalDAV;
the Mac being offline most of the time settles it — a Mac-resident calendar agent would
serve stale data most days.

- Credentials: app-specific password from appleid.apple.com, stored outside the repo
  (read from `~/.config/yuji/icloud.env`, mode `600`), never committed. Startup validates its presence
  and fails loudly if missing.
- Transport: CalDAV to `caldav.icloud.com` from a Python helper in `ai-core/bin/`.
- Capability: list events in a window, create, update, delete.
- Runs in the `calendar` tmux window as a normal Claude session with the helper
  available, so Tron briefs it like any other project agent.

**Risk, stated plainly:** this is the least certain piece. iCloud CalDAV requires
discovering the principal URL and calendar collection, and Apple has broken third-party
CalDAV behaviour before. It is isolated behind the helper script so that if it proves
unworkable, the rest of the system is unaffected. If it fails, the fallback is Google
Calendar (already connected as an MCP server) with iCloud subscribed to it.

### 9. Tron's role, restated

Tron's prompt (`ai-core/tron/core.md` + `profiles/linux.md`, built by
`harness/build-tron.sh`) gains a short section covering the three new verbs —
`tron-dispatch`, `tron-status`, `tron-mirror-decisions` — and one rule:

> Status questions are answered from `tron-status`, never by reading another pane's
> output or re-reading a transcript.

The existing router (`ai-core/tron/router.md`) is unchanged. Request classification
already decides *what* flow to run; the new scripts only change *where* it runs.

---

## What's left to the builder

- Exact tmux keybindings and the status-line format. Match the Tron aesthetic already in
  play; no strong opinion here.
- The floor's exact tiling proportions on the desktop client.
- Whether the floor re-tiles on every dispatch or only when pane count changes.
- Log rotation for `dispatches.jsonl` (match whatever `commits.jsonl` does).
- Whether the hourly mirror runs as a systemd timer or a tmux hook. Timer is suggested;
  either is fine.
- Shell language: bash, matching the rest of `ai-core`. Python only where it already
  earns its place (the SQLite query and the CalDAV helper).

## Build order

0. Extract `tron()` from `.bashrc` into `ai-core/bin/tron`. **Testable:** `tron` still
   works interactively, and `bash -c 'ai-core/bin/tron --version'` works too.
1. tmux session (`tron` + `floor` windows) + grouped sessions + systemd unit +
   Tailscale SSH. **Testable on its own:** attach from phone and Mac simultaneously,
   confirm neither resizes the other, reboot and confirm the session returns.
2. `tron-dispatch` + `tron-status`, with the Ralph guard and worktree resolution.
   **Testable:** dispatch a trivial brief to parallax from the Tron pane, see it land in
   its own floor pane.
3. `tron-mirror-decisions` + `tron-decide`. **Testable:** mirror the 724 existing
   decisions, confirm idempotency on a second run, confirm the notes render in Obsidian.
4. Tron prompt update + `harness/check.sh` + `install.sh linux`.
5. Calendar agent last, since it is the riskiest and nothing else depends on it.

Steps 0–4 deliver the working system. Step 5 is additive.

## Open risks

| Risk | Mitigation |
|---|---|
| iCloud CalDAV proves unworkable | Isolated behind a helper; Google Calendar fallback. Built last. |
| `send-keys` races a slow Claude startup | Dispatch waits for the prompt (poll `capture-pane`) before sending, with a timeout and a clear error. |
| Grouped sessions confuse `tmux ls` output | Name them `desk`/`phone` consistently; `tron-status` reports which clients are attached. |
| Phone pane too narrow for `tron-status` tables | Status output adapts to `$COLUMNS`; a narrow mode drops to one line per project. |
| Vault grows large enough to slow Obsidian mobile | 724 notes is nothing. Revisit past ~10k. |
