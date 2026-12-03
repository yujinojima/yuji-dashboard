# One-Terminal Ops System Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A durable tmux session on the Linux box where Tron is the only thing the operator talks to, project agents run as visible panes, and decisions mirror automatically into an Obsidian vault.

**Architecture:** One tmux session `yuji` with two windows — `tron` (window 0, Tron alone, the phone's view) and `floor` (window 1, one pane per project agent, the desktop's view). Devices attach via grouped sessions so each keeps an independent view. A set of `tron-*` executables in `ai-core/bin/` let Tron create floor panes, brief the agents in them, and read status from state files on disk rather than from pane output or transcripts.

**Tech Stack:** bash (3.2-compatible, matching `ai-core/harness`), tmux 3.4, jq, python3 (stdlib `sqlite3` for the claude-mem query, `caldav` for Apple Calendar), systemd user units, Tailscale SSH.

**Spec:** [ai-core/docs/specs/2026-12-04-one-terminal-ops-design.md](ai-core/docs/specs/2026-12-04-one-terminal-ops-design.md)

## Global Constraints

- bash 3.2 compatible. No associative arrays, no `${var^^}`, no `mapfile`. Matches `ai-core/harness/lib.sh`.
- Every path quoted. The workspace root has historically contained a space (`Yuji Project`), and `ai-core/harness/tests/run.sh` deliberately fixtures a path with a space. Keep that property.
- `ai-core/configs/projects.json` is the only source of project paths. Never hardcode a project path.
- Operator-facing executables live in `ai-core/bin/`, symlinked into `~/.local/bin`. Agent-invoked helpers stay in `ai-core/scripts/`.
- Tests run against a dedicated tmux socket via `YUJI_TMUX_SOCKET`, never the default socket. A test run must never touch the operator's live `yuji` session.
- No secret is ever written into the repo. iCloud credentials live at `~/.config/yuji/icloud.env`, mode `600`.
- Ralph-enabled projects (per the registry: `allok8r`, `the_life_experiment`, `yujinojimasite`, `parallax_studios`) must not receive a `goal-orchestrator` dispatch without an explicit override flag. See `ai-core/tron/router.md` rule 3.
- Conventional Commits. No attribution trailer (disabled globally in `~/.claude/settings.json`).

## Review Focus

Five failure modes the spec implies but doesn't spell out. Each gets a test in the task that owns the code.

1. **`send-keys` into a pane whose Claude has exited.** The pane falls back to a shell, and a brief containing `;` or backticks would execute as shell commands. Dispatch must verify the pane's foreground process is Claude before sending, and refuse otherwise. — Task 4.
2. **Paths containing spaces.** Project paths, worktree paths, and the vault path all flow through shell variables and `tmux send-keys`. Unquoted expansion silently targets the wrong directory. — Tasks 1 and 4.
3. **A worktree recorded in `state.json` that no longer exists on disk.** `parallax-studios/product/conductor.json` currently points at a `/Users/yujinojima/...` macOS path that does not exist on this machine. Resolution must fail with a clear message, never `cd` to the workspace root and run there. — Task 1.
4. **The claude-mem SQLite database being written while the mirror reads it.** A worker process holds it with WAL active (`claude-mem.db-wal` is present). The mirror must open read-only and must not block the writer or error out. — Task 6.
5. **Two decisions on the same day whose titles slugify identically, and titles containing `/` or unicode.** Naive slugging either overwrites a note or writes outside the intended folder. — Task 6.

---

## File Structure

| File | Responsibility |
|---|---|
| `ai-core/bin/lib.sh` | Shared helpers: project/worktree resolution, registry reads, tmux wrapper |
| `ai-core/bin/tron` | Tron launcher, extracted from the `.bashrc` function |
| `ai-core/bin/yuji-session` | Create/ensure the `yuji` session and its two windows |
| `ai-core/bin/yuji-attach` | Attach a device's grouped session (`desk` / `phone`) |
| `ai-core/bin/yuji-up` | The one command: ensure the session, pick the view by terminal width, attach |
| `tron-up` (root) | Thin delegator to `yuji-up`, matching `start.sh`'s pattern |
| `ai-core/bin/tron-dispatch` | Find-or-create a floor pane, brief the agent in it, log the dispatch |
| `ai-core/bin/tron-status` | Render cross-project status from state files |
| `ai-core/bin/tron-mirror-decisions` | Wrapper: run the mirror, commit and push the vault |
| `ai-core/bin/mirror-decisions.py` | Query claude-mem, write Obsidian notes + indexes |
| `ai-core/bin/tron-decide` | Write a manual decision note in the same shape |
| `ai-core/bin/icloud-cal.py` | CalDAV client for iCloud calendars |
| `ai-core/bin/install.sh` | Symlink executables, install the systemd unit |
| `ai-core/bin/tests/run.sh` | Test runner, mirroring `ai-core/harness/tests/run.sh` |
| `ai-core/configs/tmux/yuji.conf` | tmux options for the session |
| `ai-core/tron/core.md` | Add the three new verbs + the status rule |

---

## Task 1: Shared library and project resolution

**Files:**
- Create: `ai-core/bin/lib.sh`
- Create: `ai-core/bin/tests/run.sh`

**Interfaces:**
- Consumes: `ai-core/configs/projects.json`
- Produces:
  - `yuji_root() -> path on stdout` — workspace root, from `$YUJI_WORKSPACE` or by walking up from `lib.sh`
  - `resolve_project <name[@worktree]> -> abs path on stdout`; exit 1 with a message listing valid names on unknown project; exit 1 if the `@worktree` has no match in `git worktree list`; exit 1 if the resolved path is not a directory
  - `project_field <name> <field> -> value on stdout` (empty if absent)
  - `is_ralph <name> -> exit 0 if ralph_enabled is true, else 1`
  - `yt <tmux args...>` — runs tmux, inserting `-L "$YUJI_TMUX_SOCKET"` when that variable is set

- [ ] **Step 1: Write the test runner skeleton and the first failing tests**

Create `ai-core/bin/tests/run.sh` copying the helper block from `ai-core/harness/tests/run.sh:1-60` verbatim — `PASSED`/`FAILED`/`FILTER`, `flag`, `assert_eq`, `assert_contains`, `run_test`, and the trailing summary. Add one new fixture helper and these tests:

```bash
mk_registry() { # root, writes a projects.json fixture with a space in one path
  mkdir -p "$1/ai-core/configs"
  cat > "$1/ai-core/configs/projects.json" <<'JSON'
{"projects":{
  "alpha":{"path":"PLACEHOLDER/alpha","ralph_enabled":false},
  "spacey":{"path":"PLACEHOLDER/a space/beta","ralph_enabled":true}
}}
JSON
  sed -i.bak "s|PLACEHOLDER|$1|g" "$1/ai-core/configs/projects.json"
  mkdir -p "$1/alpha" "$1/a space/beta"
}

test_resolve_project_returns_registry_path()        # resolve_project alpha == "$root/alpha"
test_resolve_project_handles_path_with_space()      # resolve_project spacey == "$root/a space/beta"  [Review Focus 2]
test_resolve_project_unknown_exits_nonzero()        # rc != 0 and output contains "alpha" and "spacey"
test_resolve_project_missing_dir_exits_nonzero()    # registry path deleted -> rc != 0, output contains "not a directory"  [Review Focus 3]
test_resolve_project_worktree_suffix()              # alpha@feat-x resolves to the worktree path from `git worktree list`
test_resolve_project_unknown_worktree_exits()       # alpha@nope -> rc != 0, output contains "no worktree"  [Review Focus 3]
test_is_ralph_true_for_registry_flag()              # is_ralph spacey -> 0 ; is_ralph alpha -> 1
test_project_field_absent_is_empty()                # project_field alpha branch == ""
```

- [ ] **Step 2: Run the tests to verify they fail**

Run: `bash ai-core/bin/tests/run.sh`
Expected: every test FAILs — `lib.sh` does not exist.

- [ ] **Step 3: Implement `ai-core/bin/lib.sh`**

Use `jq -r` for registry reads. For the worktree suffix, split on the last `@`, then match the suffix against both the branch name and the basename of each `git worktree list --porcelain` entry. Resolve with `cd … && pwd` so the returned path is absolute and symlink-stable.

- [ ] **Step 4: Run the tests to verify they pass**

Run: `bash ai-core/bin/tests/run.sh`
Expected: 8 PASS, 0 FAIL.

- [ ] **Step 5: Commit**

```bash
git add ai-core/bin/lib.sh ai-core/bin/tests/run.sh
git commit -m "feat(bin): project resolution library and test runner"
```

---

## Task 2: Extract the Tron launcher into a real executable

The launcher is currently a shell *function* at `~/.bashrc:157`, so neither systemd nor `tron-dispatch` can call it.

**Files:**
- Create: `ai-core/bin/tron`
- Modify: `~/.bashrc:154-162` (replace the function body with a passthrough)
- Modify: `ai-core/bin/tests/run.sh`

**Interfaces:**
- Consumes: `yuji_root` from Task 1; `ai-core/tron/build/tron-linux.md`; the `mac-mount` function/command
- Produces: executable `ai-core/bin/tron [args...]` — execs `claude --append-system-prompt-file <root>/ai-core/tron/build/tron-linux.md "$@"`, appending `--add-dir "$MAC_MOUNT"` last when the Mac mount succeeds. With `TRON_DRY_RUN=1` it prints the command it would run, one argument per line, and exits 0.

- [ ] **Step 1: Write the failing tests**

```bash
test_tron_dry_run_prints_claude_with_prompt_file()  # TRON_DRY_RUN=1 output contains "--append-system-prompt-file" and "tron-linux.md"
test_tron_dry_run_passes_through_argv()             # TRON_DRY_RUN=1 tron "what is blocked" -> output contains the literal brief as one line
test_tron_dry_run_without_mac_omits_add_dir()       # MAC_MOUNT unset / mount fails -> output has no "--add-dir"
test_tron_add_dir_is_last_argument()                # with a stub mac-mount that succeeds, "--add-dir" appears after the prompt file
```

- [ ] **Step 2: Run to verify they fail**

Run: `bash ai-core/bin/tests/run.sh tron_dry`
Expected: FAIL — `ai-core/bin/tron` does not exist.

- [ ] **Step 3: Implement `ai-core/bin/tron`**

Port the body of the `.bashrc` function. Keep its existing behaviour exactly: attempt `mac-mount`, print `tron: starting without MacBook access` to stderr on failure and continue, and keep `--add-dir` last because it is variadic. `chmod +x`.

- [ ] **Step 4: Run to verify they pass**

Run: `bash ai-core/bin/tests/run.sh tron_dry`
Expected: 4 PASS.

- [ ] **Step 5: Replace the `.bashrc` function with a passthrough**

Reduce `~/.bashrc:154-162` to a comment plus `tron() { "$YUJI_WORKSPACE/ai-core/bin/tron" "$@"; }`, preserving the existing `YUJI_WORKSPACE` default.

- [ ] **Step 6: Verify interactive use still works**

Run: `bash -ic 'TRON_DRY_RUN=1 tron hello'`
Expected: prints the claude command including `tron-linux.md` and `hello`.

- [ ] **Step 7: Commit**

```bash
git add ai-core/bin/tron ai-core/bin/tests/run.sh
git commit -m "refactor(tron): extract launcher from bashrc into ai-core/bin/tron"
```

---

## Task 3: Session bootstrap — two windows, grouped attach

**Files:**
- Create: `ai-core/bin/yuji-session`
- Create: `ai-core/bin/yuji-attach`
- Create: `ai-core/bin/yuji-up`
- Create: `tron-up` (workspace root)
- Create: `ai-core/configs/tmux/yuji.conf`
- Modify: `ai-core/bin/tests/run.sh`

**Interfaces:**
- Consumes: `yt`, `yuji_root` from Task 1; `ai-core/bin/tron` from Task 2
- Produces:
  - `yuji-session ensure` — idempotent; creates session `yuji` with window 0 `tron` (running `ai-core/bin/tron`) and window 1 `floor` (a shell), sources `yuji.conf`, exits 0 if already present
  - `yuji-session kill` — kills the session (test and recovery use)
  - `yuji-attach <desk|phone>` — `tmux new-session -A -t yuji -s <name>`, selecting window `floor` for `desk` and `tron` for `phone`
  - `yuji-up [desk|phone]` — the one command: `yuji-session ensure`, then pick the view (explicit argument wins; otherwise `tput cols` under 100 → `phone`, else `desk`) and attach. Inside tmux it uses `switch-client` instead of attaching, since attaching a session within itself is an error. With `YUJI_UP_DRY_RUN=1` it prints `ensure <view>` and exits 0.
  - `tron-up` at the workspace root — a thin `exec "$DIR/ai-core/bin/yuji-up" "$@"` delegator, matching the existing `start.sh` pattern

`yuji.conf` sets `window-size latest`, `aggressive-resize on`, `pane-border-status top`, and `pane-border-format " #{pane_title} "` so floor panes are labelled.

- [ ] **Step 1: Write the failing tests**

All run with `YUJI_TMUX_SOCKET=yujitest` and a stub `claude` on `PATH`, and kill the test server in a trap.

```bash
test_session_ensure_creates_tron_and_floor()     # list-windows -F '#{window_name}' == "tron\nfloor"
test_session_ensure_is_idempotent()              # run twice -> still exactly 2 windows, same session id
test_session_sets_window_size_latest()           # show-options -g window-size contains "latest"
test_attach_desk_selects_floor()                 # grouped session "desk" current window == floor
test_attach_phone_selects_tron()                 # grouped session "phone" current window == tron
test_grouped_sessions_keep_independent_windows() # desk on floor AND phone on tron simultaneously  [the design's load-bearing claim]
test_session_ensure_errors_clearly_without_server() # YUJI_TMUX_SOCKET pointing at a killed server still succeeds by starting one
test_up_narrow_terminal_picks_phone()            # COLUMNS=50, dry run -> "ensure phone"
test_up_wide_terminal_picks_desk()               # COLUMNS=200, dry run -> "ensure desk"
test_up_explicit_arg_overrides_width()           # COLUMNS=200 with arg phone -> "ensure phone"
test_up_inside_tmux_uses_switch_client()         # TMUX set, dry run -> output contains "switch-client", not "attach"
test_up_creates_session_if_absent()              # no session -> after run, has-session succeeds
test_root_tron_up_delegates()                    # root tron-up dry run output == yuji-up dry run output
```

- [ ] **Step 2: Run to verify they fail**

Run: `bash ai-core/bin/tests/run.sh session; bash ai-core/bin/tests/run.sh _up_`
Expected: FAIL — `yuji-session` and `yuji-up` do not exist.

- [ ] **Step 3: Implement `yuji-session`, `yuji-attach`, and `yuji.conf`**

Create the session detached with `new-session -d -s yuji -n tron`, then `new-window -n floor`. Guard `ensure` with `has-session -t yuji`. For the grouped sessions use `new-session -A -t yuji -s "$1"` followed by `select-window`; `-A` makes create and attach the same command on first connect and every reconnect.

- [ ] **Step 4: Implement `yuji-up` and the root `tron-up` delegator**

Width comes from `${COLUMNS:-$(tput cols 2>/dev/null || echo 80)}`. Detect nesting with `[ -n "$TMUX" ]`. Root `tron-up` is three lines, copying `start.sh`'s shape: resolve `DIR`, then `exec`. `chmod +x` both.

- [ ] **Step 5: Run to verify they pass**

Run: `bash ai-core/bin/tests/run.sh session; bash ai-core/bin/tests/run.sh _up_`
Expected: 7 PASS and 6 PASS. Then `tmux ls` on the default socket to confirm the operator's sessions were untouched.

- [ ] **Step 6: Verify the real entry point**

Run: `./tron-up` from the workspace root in a wide terminal.
Expected: lands on the tiled `floor` window of a live `yuji` session. `prefix+0` reaches Tron. Detach with `prefix+d` and re-run `./tron-up` — same session, no duplicate.

- [ ] **Step 7: Commit**

```bash
git add ai-core/bin/yuji-session ai-core/bin/yuji-attach ai-core/bin/yuji-up tron-up ai-core/configs/tmux/yuji.conf ai-core/bin/tests/run.sh
git commit -m "feat(bin): tmux session bootstrap and tron-up entry point"
```

---

## Task 4: `tron-dispatch`

**Files:**
- Create: `ai-core/bin/tron-dispatch`
- Modify: `ai-core/bin/tests/run.sh`

**Interfaces:**
- Consumes: `resolve_project`, `is_ralph`, `yt` (Task 1); the `floor` window (Task 3)
- Produces: `tron-dispatch <project>[@<worktree>] "<brief>" [--skill conductor|goal-orchestrator] [--fresh] [--force-orchestrator]`
  - Exit 0 on success, printing `→ floor pane <index>` on stdout
  - Exit 1 on unknown project, missing worktree, Ralph guard refusal, or a reuse target that is not running Claude
  - Appends one line to `ai-core/logs/dispatches.jsonl`: `{"ts","project","worktree","pane","skill","revenue_tag","brief_hash"}`

Pane titles are `<project>` or `<project>@<worktree>`, set with `select-pane -T`.

**New pane vs reuse.** For a new pane (or `--fresh`), the brief is passed to Claude as an argv argument — `claude "<brief>"` — so there is nothing to wait for and nothing to type. Only the reuse path uses `send-keys`. This replaces the spec's capture-pane readiness poll, which existed only to make `send-keys` safe on a cold pane; passing argv removes the need. The spec's intent (fire-and-forget, operator never types) is unchanged.

- [ ] **Step 1: Write the failing tests**

With `YUJI_TMUX_SOCKET=yujitest`, a fixture registry, and a stub `claude` that writes its argv to a file and then sleeps.

```bash
test_dispatch_creates_titled_floor_pane()        # pane_title == "alpha"; pane count on floor == 2 (shell + alpha)
test_dispatch_passes_brief_as_argv()             # stub's argv file contains the brief verbatim
test_dispatch_reuses_existing_pane()             # second dispatch to alpha -> pane count unchanged
test_dispatch_refuses_send_to_dead_claude()      # stub exits immediately; dispatch rc != 0, message "not running claude", and nothing is sent  [Review Focus 1]
test_dispatch_brief_with_shell_metachars()       # brief ';rm -rf /;`id`' arrives verbatim in argv and creates no side effects  [Review Focus 1]
test_dispatch_project_path_with_space()          # dispatch spacey -> pane cwd == "$root/a space/beta"  [Review Focus 2]
test_dispatch_unknown_project_exits_nonzero()    # rc != 0, lists valid names
test_dispatch_ralph_guard_blocks_orchestrator()  # --skill goal-orchestrator on spacey -> rc != 0, message names --force-orchestrator
test_dispatch_force_overrides_ralph_guard()      # --force-orchestrator -> rc 0
test_dispatch_ralph_guard_allows_conductor()     # --skill conductor on spacey -> rc 0
test_dispatch_skill_prefixes_brief()             # --skill conductor -> argv begins "/conductor "
test_dispatch_appends_jsonl_line()               # last line of dispatches.jsonl parses as JSON and has .project == "alpha"
test_dispatch_without_session_exits_clearly()    # no yuji session -> rc != 0, message says to run yuji-session ensure
```

- [ ] **Step 2: Run to verify they fail**

Run: `bash ai-core/bin/tests/run.sh dispatch`
Expected: FAIL — `tron-dispatch` does not exist.

- [ ] **Step 3: Implement `tron-dispatch`**

For the liveness check in the reuse path, compare `#{pane_current_command}` against `claude` (and `node`, since the CLI runs under node) — if it matches neither, refuse. Re-tile the floor with `select-layout tiled` after creating a pane. Derive `brief_hash` with `shasum -a 256`. Read the revenue tag from an optional `--revenue` flag, defaulting to `UNTAGGED`.

- [ ] **Step 4: Run to verify they pass**

Run: `bash ai-core/bin/tests/run.sh dispatch`
Expected: 13 PASS.

- [ ] **Step 5: Commit**

```bash
git add ai-core/bin/tron-dispatch ai-core/bin/tests/run.sh
git commit -m "feat(bin): tron-dispatch with ralph guard and worktree targeting"
```

---

## Task 5: `tron-status`

**Files:**
- Create: `ai-core/bin/tron-status`
- Modify: `ai-core/bin/tests/run.sh`

**Interfaces:**
- Consumes: `resolve_project`, `project_field`, `yt` (Task 1); floor panes (Task 4)
- Produces: `tron-status [project]` — a table on stdout, one row per project that either has a live floor pane or a `product/conductor.json`. Columns: `PROJECT`, `BRANCH`, `PANE`, `STATE`, `NOTE`.
  - `STATE` is `live` when a floor pane is running Claude, `idle` otherwise
  - `NOTE` is the conductor `milestone` + `phase` when `product/conductor.json` exists, else the count of `features/*/state.json` entries whose `status` is not `done`, else the dirty-file count
  - When `$COLUMNS` (or `tput cols`) is under 60, emit one line per project instead of a table
  - A trailing line names the attached grouped sessions and the window each is viewing (`attached: desk→floor, phone→tron`), so it is obvious which device is looking at what

Reads only: `git -C <path> rev-parse --abbrev-ref HEAD`, `git -C <path> status --porcelain`, `product/conductor.json`, `features/*/state.json`, tmux pane list, and the tail of `dispatches.jsonl`. It must never read a transcript or capture pane output.

- [ ] **Step 1: Write the failing tests**

```bash
test_status_lists_live_pane_with_branch()      # row for alpha contains the fixture branch name and "live"
test_status_marks_dead_pane_idle()             # stub exited -> "idle"
test_status_reads_conductor_milestone()        # conductor.json {milestone:"M1",phase:"executing"} -> NOTE contains "M1" and "executing"
test_status_counts_open_feature_states()       # two state.json, one done -> NOTE contains "1"
test_status_narrow_mode_one_line_per_project() # COLUMNS=50 -> no header row, one line per project
test_status_single_project_arg_filters()       # tron-status alpha -> only alpha
test_status_no_panes_prints_empty_message()    # output contains "no agents on floor"
test_status_reports_attached_clients()         # desk on floor + phone on tron -> trailing line contains "desk" and "phone"
test_status_skips_unreadable_worktree_path()   # conductor.json worktree pointing at a nonexistent macOS path -> row still renders, NOTE notes the missing path  [Review Focus 3]
```

- [ ] **Step 2: Run to verify they fail**

Run: `bash ai-core/bin/tests/run.sh status`
Expected: FAIL — `tron-status` does not exist.

- [ ] **Step 3: Implement `tron-status`**

Build rows into a single string, then format with `column -t` in wide mode. Treat every file read as optional — a missing or malformed JSON file degrades that cell, never the whole report.

- [ ] **Step 4: Run to verify they pass**

Run: `bash ai-core/bin/tests/run.sh status`
Expected: 9 PASS.

- [ ] **Step 5: Verify against the real workspace**

Run: `ai-core/bin/tron-status`
Expected: rows for `parallax_studios` (M1+M2+M3, executing) and `aera_clan` (M1, executing); no crash from parallax's macOS worktree path.

- [ ] **Step 6: Commit**

```bash
git add ai-core/bin/tron-status ai-core/bin/tests/run.sh
git commit -m "feat(bin): tron-status from state files"
```

---

## Task 6: Decision mirror into the Obsidian vault

**Files:**
- Create: `ai-core/bin/mirror-decisions.py`
- Create: `ai-core/bin/tron-mirror-decisions`
- Create: `ai-core/bin/tron-decide`
- Modify: `ai-core/bin/tests/run.sh`

**Interfaces:**
- Consumes: `~/.claude-mem/claude-mem.db` (table `observations`, columns `id, project, text, type, title, subtitle, facts, narrative, created_at`); vault at `obsidian_trade_journals/`
- Produces:
  - `mirror-decisions.py --db <path> --vault <path> [--since YYYY-MM-DD] [--all]` — writes `Decisions/<project>/YYYY-MM-DD-<slug>.md` per `type='decision'` row and a `Decisions/<project>/Index.md`; prints the count written; exit 0
  - `tron-mirror-decisions [--since …]` — runs the above against the real db and vault, then `git add/commit/push` the vault if anything changed
  - `tron-decide "<title>" "<reasoning>" [--project <name>]` — writes one note in the same shape tagged `manual`

Note frontmatter: `project`, `date`, `mem_id`, `tags`. `mem_id` is the idempotency key.

- [ ] **Step 1: Write the failing tests**

A python helper in the test file builds a fixture db with the real column set.

```bash
test_mirror_writes_one_note_per_decision()      # 2 decision rows + 1 discovery row -> exactly 2 .md files
test_mirror_note_has_mem_id_frontmatter()       # note contains "mem_id: <id>"
test_mirror_renders_facts_as_list()             # facts JSON array -> one "- " line per fact
test_mirror_is_idempotent()                     # second run writes 0, file mtimes unchanged  [no churn in vault git history]
test_mirror_index_is_newest_first()             # Index.md line order matches descending created_at
test_mirror_slug_collision_gets_suffix()        # two same-day same-title rows -> -2 suffix, both files exist  [Review Focus 5]
test_mirror_slug_strips_path_separators()       # title "a/b: c" -> no subdirectory created, filename has no "/"  [Review Focus 5]
test_mirror_slug_handles_unicode()              # title with kanji -> ascii-safe filename, title preserved in the note body  [Review Focus 5]
test_mirror_opens_db_readonly()                 # db file chmod 444 -> run still succeeds  [Review Focus 4]
test_mirror_tolerates_wal_writer()              # concurrent writer holding a transaction -> run completes, no "database is locked"  [Review Focus 4]
test_decide_writes_manual_tagged_note()         # tron-decide -> note contains "tags:" with "manual"
test_mirror_since_filters_by_date()             # --since tomorrow -> 0 written
```

- [ ] **Step 2: Run to verify they fail**

Run: `bash ai-core/bin/tests/run.sh mirror`
Expected: FAIL — `mirror-decisions.py` does not exist.

- [ ] **Step 3: Implement `mirror-decisions.py`**

Open the db read-only through a URI so a chmod-444 file and a live WAL writer both work:

```python
sqlite3.connect(f"file:{db}?mode=ro", uri=True)
```

Slug: NFKD-normalise, drop non-`[a-z0-9-]`, collapse runs of `-`, truncate to 60 chars, then append `-2`, `-3` … only when the target path exists with a *different* `mem_id`. Write via a temp file + `os.replace`, and skip the write entirely when the rendered content matches what is already on disk — that is what keeps the run idempotent and the vault's git history clean.

- [ ] **Step 4: Run to verify they pass**

Run: `bash ai-core/bin/tests/run.sh mirror`
Expected: 12 PASS.

- [ ] **Step 5: Mirror the real backlog**

Run: `ai-core/bin/tron-mirror-decisions --all`
Expected: ~724 notes written across project folders. Re-run and expect `0 written`. Open the vault in Obsidian and confirm `Decisions/YujiProject/Index.md` renders with working wikilinks.

- [ ] **Step 6: Commit**

```bash
git add ai-core/bin/mirror-decisions.py ai-core/bin/tron-mirror-decisions ai-core/bin/tron-decide ai-core/bin/tests/run.sh
git commit -m "feat(bin): mirror claude-mem decisions into the obsidian vault"
```

The vault is a separate repo; `tron-mirror-decisions` commits and pushes it itself.

---

## Task 7: Install — symlinks, systemd unit, hourly timer

**Files:**
- Create: `ai-core/bin/install.sh`
- Modify: `ai-core/bin/tests/run.sh`

**Interfaces:**
- Consumes: every executable from Tasks 1-6
- Produces: `install.sh [--prefix <dir>] [--systemd-dir <dir>]` — symlinks `tron`, `tron-dispatch`, `tron-status`, `tron-mirror-decisions`, `tron-decide`, `yuji-session`, `yuji-attach`, `yuji-up`, plus `yuji-up` again as `tron-up`, into the prefix (default `~/.local/bin`); writes `yuji-tmux.service` and `yuji-mirror.{service,timer}` into the systemd dir (default `~/.config/systemd/user`); idempotent

`yuji-tmux.service` is `Type=forking`, `ExecStart=<root>/ai-core/bin/yuji-session ensure`, `RemainAfterExit=yes`, `WantedBy=default.target`. `yuji-mirror.timer` is `OnCalendar=hourly`, `Persistent=true`.

- [ ] **Step 1: Write the failing tests**

```bash
test_install_symlinks_all_executables()   # 9 symlinks in the fake prefix, each pointing into ai-core/bin
test_install_links_tron_up_alias()        # prefix/tron-up resolves to ai-core/bin/yuji-up
test_install_is_idempotent()              # second run -> same tree checksum (reuse tree_sum from the harness runner)
test_install_writes_tmux_unit()           # unit contains "yuji-session ensure" and "Type=forking"
test_install_writes_mirror_timer()        # timer contains "OnCalendar=hourly" and "Persistent=true"
test_install_prefix_with_space()          # --prefix "$root/a space/bin" -> links created  [Review Focus 2]
test_install_does_not_clobber_foreign_file() # a real file named "tron-status" in the prefix -> rc != 0, file untouched
```

- [ ] **Step 2: Run to verify they fail**

Run: `bash ai-core/bin/tests/run.sh install`
Expected: FAIL.

- [ ] **Step 3: Implement `install.sh`**

Generate unit files from heredocs with the resolved root interpolated. Refuse to replace anything in the prefix that is not already a symlink into `ai-core/bin`.

- [ ] **Step 4: Run to verify they pass**

Run: `bash ai-core/bin/tests/run.sh install`
Expected: 7 PASS.

- [ ] **Step 5: Install for real and enable**

```bash
ai-core/bin/install.sh
loginctl enable-linger yuji
systemctl --user daemon-reload
systemctl --user enable --now yuji-tmux.service yuji-mirror.timer
```

- [ ] **Step 6: Verify it survives a reboot**

Reboot, then run `tmux ls`.
Expected: session `yuji` present with windows `tron` and `floor`, without anyone having attached.

- [ ] **Step 7: Commit**

```bash
git add ai-core/bin/install.sh ai-core/bin/tests/run.sh
git commit -m "feat(bin): installer for tron executables and systemd units"
```

---

## Task 8: Remote access — Tailscale SSH and the phone entry point

Config and verification, not code. No tests; the verification steps are the gate.

**Files:**
- Create: `ai-core/docs/one-terminal-access.md`

- [ ] **Step 1: Enable Tailscale SSH**

```bash
sudo tailscale set --ssh
```

- [ ] **Step 2: Verify from the tailnet**

Run: `tailscale status` and confirm `yuji-linux` advertises SSH; then from the iPhone's Termius, connect to `yuji-linux` as `yuji` with no stored key.
Expected: a shell, authenticated by tailnet identity.

- [ ] **Step 3: Verify the one-tap attach**

Termius host command:

```bash
ssh yuji-linux -t '$HOME/.local/bin/tron-up'
```

Expected: the Tron pane, unsplit, full phone width — `tron-up` picks `phone` on its own because Termius reports a narrow terminal. Detach, reconnect, and confirm the same session returns.

- [ ] **Step 4: Verify the two clients don't fight**

With the phone attached, run `./tron-up` from the Linux desktop.
Expected: desktop shows `floor` tiled; the phone still shows `tron` at its own width; neither resizes the other.

- [ ] **Step 5: Write `ai-core/docs/one-terminal-access.md`**

The Termius host config, `tron-up` and its explicit `desk`/`phone` forms, the `prefix+0`/`prefix+1` toggle, how to open a second desktop client for a side-by-side view, and the recovery path (`yuji-session ensure`, `systemctl --user restart yuji-tmux`).

- [ ] **Step 6: Commit**

```bash
git add ai-core/docs/one-terminal-access.md
git commit -m "docs(ops): tailscale ssh access and attach runbook"
```

---

## Task 9: Teach Tron the new verbs

**Files:**
- Modify: `ai-core/tron/core.md`
- Modify: `CLAUDE.md`

**Interfaces:**
- Consumes: the executables from Tasks 1-7
- Produces: a rebuilt `ai-core/tron/build/tron-linux.md` containing the new section

- [ ] **Step 1: Add the section to `ai-core/tron/core.md`**

A `## Floor Operations` section documenting `tron-dispatch`, `tron-status`, `tron-mirror-decisions`, `tron-decide`, with one rule stated plainly:

> Status questions are answered from `tron-status`. Never read another pane's output and never re-read a transcript to answer "what's the state of X".

Note the Ralph guard and that `tron-dispatch` enforces it, so Tron doesn't need to.

- [ ] **Step 2: Rebuild and validate the harness**

Run: `bash ai-core/harness/build-tron.sh && bash ai-core/harness/check.sh`
Expected: check passes; `tron/build/tron-linux.md` is not stale.

- [ ] **Step 3: Verify the new content landed in the build**

Run: `grep -c "tron-dispatch" ai-core/tron/build/tron-linux.md`
Expected: at least 1.

- [ ] **Step 4: Run the harness test suite**

Run: `bash ai-core/harness/tests/run.sh`
Expected: all PASS — no regression from the core.md edit.

- [ ] **Step 5: Install the harness and add the workspace doc section**

Run `bash ai-core/harness/install.sh linux`, then add a `## One-Terminal Ops` section to `CLAUDE.md` pointing at the spec, the access runbook, and the `ai-core/bin/` commands.

- [ ] **Step 6: Commit**

```bash
git add ai-core/tron/core.md ai-core/tron/build CLAUDE.md
git commit -m "feat(tron): teach tron the floor operations verbs"
```

---

## Task 10: Apple Calendar via CalDAV

Last and additive — the riskiest piece, and nothing above depends on it. If iCloud CalDAV proves unworkable, fall back to the already-connected Google Calendar MCP with iCloud subscribed to it.

**Files:**
- Create: `ai-core/bin/icloud-cal.py`
- Modify: `ai-core/bin/tests/run.sh`

**Interfaces:**
- Consumes: `~/.config/yuji/icloud.env` (`ICLOUD_USER`, `ICLOUD_APP_PASSWORD`)
- Produces: `icloud-cal.py {list|create|update|delete}` with `--from`/`--to` ISO dates for `list`, `--title`/`--start`/`--end` for `create`, `--uid` for `update`/`delete`; JSON on stdout; exit 2 with a one-line message when credentials are missing

- [ ] **Step 1: Install the dependency**

Run: `ai-core/.venv/bin/pip install caldav` (the workspace venv already exists).

- [ ] **Step 2: Write the failing tests**

Credential handling and argument parsing are testable without network; the CalDAV calls are not, so they are covered by the live check in Step 5.

```bash
test_cal_missing_credentials_exits_2()      # no env file -> rc 2, message names ~/.config/yuji/icloud.env
test_cal_refuses_world_readable_env_file()  # mode 644 -> rc 2, message says chmod 600
test_cal_list_requires_date_range()         # list with no --from -> rc != 0, usage printed
test_cal_never_prints_password()            # with a fixture env file, no invocation's output contains the password value
```

- [ ] **Step 3: Run to verify they fail**

Run: `bash ai-core/bin/tests/run.sh cal`
Expected: FAIL.

- [ ] **Step 4: Implement `icloud-cal.py`**

Discover the principal and calendars via `caldav.DAVClient("https://caldav.icloud.com").principal().calendars()`. Validate the env file's mode before reading it. Never echo the password, including in tracebacks — wrap the client construction and re-raise with a redacted message.

- [ ] **Step 5: Run the tests, then verify live**

Run: `bash ai-core/bin/tests/run.sh cal`
Expected: 4 PASS.

Then create `~/.config/yuji/icloud.env` (mode 600) with an app-specific password from appleid.apple.com and run:

```bash
ai-core/bin/icloud-cal.py list --from 2026-12-04 --to 2026-12-11
```

Expected: JSON events from the real calendar. If discovery fails, stop here and report — the fallback is a separate decision, not a workaround to improvise.

- [ ] **Step 6: Give the calendar agent a floor pane**

Run: `tron-dispatch calendar "sync this week's events"` after adding a `calendar` entry to `ai-core/configs/projects.json` pointing at `ai-core/calendar/` with a `CLAUDE.md` that documents the helper's interface.

- [ ] **Step 7: Commit**

```bash
git add ai-core/bin/icloud-cal.py ai-core/bin/tests/run.sh ai-core/configs/projects.json ai-core/calendar
git commit -m "feat(calendar): icloud caldav helper and calendar agent pane"
```

---

## Done when

- `tmux ls` shows `yuji` after a reboot with nobody attached.
- `./tron-up` from the workspace root, or one tap in Termius, lands on the right view for the device — floor on the desktop, Tron at full width on the phone — without either disturbing the other.
- Saying "push aera to M1" to Tron results in a briefed agent in a labelled floor pane, and `tron-status` reports it.
- `Decisions/` in the vault holds the backlog, updates hourly, and re-running the mirror writes nothing.
- `bash ai-core/bin/tests/run.sh` and `bash ai-core/harness/tests/run.sh` both pass.
