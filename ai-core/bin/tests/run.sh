#!/usr/bin/env bash
# Test runner for ai-core/bin. Bash 3.2 compatible.
# Usage: bash ai-core/bin/tests/run.sh [test_name_filter]
#
# Every tmux test runs against a dedicated socket (YUJI_TMUX_SOCKET) so a test
# run can never touch the operator's live `yuji` session.

HERE="$(cd "$(dirname "$0")" && pwd)"
B="$(cd "$HERE/.." && pwd)"   # ai-core/bin under test
PASSED=0
FAILED=0
FILTER="${1:-}"

# ---------- helpers ----------

new_root() {
  # Creates a fixture workspace root (with a space in its path) and echoes it.
  local tmp
  tmp="$(mktemp -d)"
  mkdir -p "$tmp/Yuji Root"
  printf '%s' "$tmp/Yuji Root"
}

mk_registry() { # root — writes a projects.json fixture with a space in one path
  mkdir -p "$1/ai-core/configs"
  cat > "$1/ai-core/configs/projects.json" <<'JSON'
{"projects":{
  "alpha":{"path":"PLACEHOLDER/alpha","ralph_enabled":false},
  "spacey":{"path":"PLACEHOLDER/a space/beta","ralph_enabled":true}
}}
JSON
  # PLACEHOLDER may contain spaces and slashes; | is a safe sed delimiter here.
  sed "s|PLACEHOLDER|$1|g" "$1/ai-core/configs/projects.json" > "$1/ai-core/configs/projects.json.tmp"
  mv "$1/ai-core/configs/projects.json.tmp" "$1/ai-core/configs/projects.json"
  mkdir -p "$1/alpha" "$1/a space/beta"
}

tree_sum() { # dir -> checksum of all paths, link targets and file contents
  ( cd "$1" 2>/dev/null || exit 0
    find . -print | LC_ALL=C sort | while IFS= read -r p; do
      if [ -L "$p" ]; then printf 'L %s %s\n' "$p" "$(readlink "$p")"
      elif [ -f "$p" ]; then printf 'F %s %s\n' "$p" "$(shasum -a 256 < "$p" | cut -d' ' -f1)"
      else printf 'D %s\n' "$p"; fi
    done ) | shasum -a 256 | cut -d' ' -f1
}

flag() { echo x >> "$FAILFLAG"; return 1; }
assert_eq() { [ "$1" = "$2" ] || { flag; echo "    expected: [$2]"; echo "    actual:   [$1]"; return 1; }; }
assert_ne() { [ "$1" != "$2" ] || { flag; echo "    expected something other than: [$2]"; return 1; }; }
assert_contains() { case "$1" in *"$2"*) return 0;; esac; flag; echo "    missing: [$2]"; echo "    in: [$1]"; return 1; }
assert_not_contains() { case "$1" in *"$2"*) flag; echo "    unexpectedly present: [$2]"; echo "    in: [$1]"; return 1;; esac; return 0; }
assert_link_to() { [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ] || { flag; echo "    $1 is not a link to $2 (got: $(readlink "$1" 2>/dev/null))"; return 1; }; }

run_test() {
  local name="$1"
  [ -n "$FILTER" ] && case "$name" in *"$FILTER"*) ;; *) return;; esac
  local out rc=0
  FAILFLAG="$(mktemp)"; export FAILFLAG
  out="$( ( "$name" ) 2>&1 )" || rc=$?
  if [ "$rc" -eq 0 ] && [ ! -s "$FAILFLAG" ]; then
    PASSED=$((PASSED + 1)); echo "PASS $name"
  else
    FAILED=$((FAILED + 1)); echo "FAIL $name"; [ -n "$out" ] && echo "$out" | sed 's/^/  /'
  fi
}

# Run a lib.sh function in a subshell with YUJI_WORKSPACE pointed at a fixture.
# Echoes stdout; the caller reads $? for the exit code.
lib() { # root function [args...]
  local root="$1"; shift
  ( YUJI_WORKSPACE="$root"; . "$B/lib.sh" && "$@" ) 2>&1
}

# ---------- Task 1: lib.sh — project resolution ----------

test_resolve_project_returns_registry_path() {
  local r; r="$(new_root)"; mk_registry "$r"
  assert_eq "$(lib "$r" resolve_project alpha)" "$r/alpha"
}

test_resolve_project_handles_path_with_space() {
  local r; r="$(new_root)"; mk_registry "$r"
  assert_eq "$(lib "$r" resolve_project spacey)" "$r/a space/beta"
}

test_resolve_project_unknown_exits_nonzero() {
  local r out rc=0; r="$(new_root)"; mk_registry "$r"
  out="$(lib "$r" resolve_project nope)" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "alpha"
  assert_contains "$out" "spacey"
}

test_resolve_project_missing_dir_exits_nonzero() {
  local r out rc=0; r="$(new_root)"; mk_registry "$r"
  rmdir "$r/alpha"
  out="$(lib "$r" resolve_project alpha)" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "not a directory"
}

test_resolve_project_worktree_suffix() {
  local r wt; r="$(new_root)"; mk_registry "$r"
  ( cd "$r/alpha" && git init -q . && git -c user.email=t@t -c user.name=t commit -q --allow-empty -m init ) >/dev/null 2>&1
  wt="$r/alpha-worktrees/feat-x"
  ( cd "$r/alpha" && git worktree add -q -b feat-x "$wt" ) >/dev/null 2>&1
  assert_eq "$(lib "$r" resolve_project alpha@feat-x)" "$wt"
}

test_resolve_project_unknown_worktree_exits() {
  local r out rc=0; r="$(new_root)"; mk_registry "$r"
  ( cd "$r/alpha" && git init -q . && git -c user.email=t@t -c user.name=t commit -q --allow-empty -m init ) >/dev/null 2>&1
  out="$(lib "$r" resolve_project alpha@nope)" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "no worktree"
}

test_is_ralph_true_for_registry_flag() {
  local r rc_spacey=0 rc_alpha=0; r="$(new_root)"; mk_registry "$r"
  lib "$r" is_ralph spacey >/dev/null || rc_spacey=$?
  lib "$r" is_ralph alpha  >/dev/null || rc_alpha=$?
  assert_eq "$rc_spacey" 0
  assert_ne "$rc_alpha" 0
}

test_project_field_absent_is_empty() {
  local r; r="$(new_root)"; mk_registry "$r"
  assert_eq "$(lib "$r" project_field alpha branch)" ""
}

# ---------- Task 2: the tron launcher ----------

# A bin dir holding real lib.sh + tron and a stub mac-mount, so mount discovery
# can be tested without touching the MacBook or the network.
mk_bindir() { # succeed|fail -> echoes the dir
  local d; d="$(mktemp -d)/a space/bin"; mkdir -p "$d"
  cp "$B/lib.sh" "$B/tron" "$d/" 2>/dev/null
  if [ "$1" = "succeed" ]; then
    printf '#!/usr/bin/env bash\nexit 0\n' > "$d/mac-mount"
  else
    printf '#!/usr/bin/env bash\nexit 1\n' > "$d/mac-mount"
  fi
  chmod +x "$d/mac-mount" "$d/tron" 2>/dev/null
  printf '%s' "$d"
}

test_tron_dry_run_prints_claude_with_prompt_file() {
  local out; out="$(TRON_DRY_RUN=1 "$B/tron" 2>&1)"
  assert_contains "$out" "--append-system-prompt-file"
  assert_contains "$out" "tron-linux.md"
}

test_tron_dry_run_passes_through_argv() {
  local out; out="$(TRON_DRY_RUN=1 "$B/tron" "what is blocked" 2>/dev/null)"
  assert_contains "$out" "what is blocked"
}

test_tron_dry_run_without_mac_omits_add_dir() {
  local d out; d="$(mk_bindir fail)"
  out="$(TRON_DRY_RUN=1 PATH="/usr/bin:/bin" "$d/tron" 2>/dev/null)"
  assert_contains "$out" "claude"          # the command was produced at all
  assert_not_contains "$out" "--add-dir"   # ...and carries no mount
}

test_tron_add_dir_is_last_argument() {
  local d out last; d="$(mk_bindir succeed)"
  out="$(TRON_DRY_RUN=1 MAC_MOUNT="/tmp/fakemount" PATH="$d:/usr/bin:/bin" "$d/tron" hello 2>/dev/null)"
  assert_contains "$out" "--add-dir"
  # --add-dir must follow the prompt file and the user's argv
  last="$(printf '%s' "$out" | tail -2 | head -1)"
  assert_eq "$last" "--add-dir"
}

test_tron_finds_sibling_mac_mount_when_not_on_path() {
  local d out; d="$(mk_bindir succeed)"
  out="$(TRON_DRY_RUN=1 MAC_MOUNT="/tmp/fakemount" PATH="/usr/bin:/bin" "$d/tron" 2>/dev/null)"
  assert_contains "$out" "--add-dir"
}

# ---------- Task 3: session bootstrap and tron-up ----------

new_sock() { printf 'yujitest-%s-%s' "$$" "${RANDOM}"; }

mk_stubs() { # -> dir holding a claude that stays alive and a mac-mount that declines
  local d; d="$(mktemp -d)"
  printf '#!/usr/bin/env bash\nsleep 300\n' > "$d/claude"
  printf '#!/usr/bin/env bash\nexit 1\n' > "$d/mac-mount"
  chmod +x "$d/claude" "$d/mac-mount"
  printf '%s' "$d"
}

test_session_ensure_creates_tron_and_floor() {
  local s d out; s="$(new_sock)"; d="$(mk_stubs)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1
  out="$(tmux -L "$s" list-windows -t yuji -F '#{window_name}' 2>/dev/null | tr '\n' ',')"
  assert_eq "$out" "tron,floor,"
}

test_session_ensure_survives_tron_exiting() {
  local s d out; s="$(new_sock)"; d="$(mktemp -d)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  # A claude that exits at once — what systemd's minimal PATH produced in
  # practice. The tron window must still be there, at index 0: if the window's
  # command IS the launcher, tmux closes the window and the front door is gone.
  printf '#!/usr/bin/env bash\nexit 1\n' > "$d/claude"
  printf '#!/usr/bin/env bash\nexit 1\n' > "$d/mac-mount"
  chmod +x "$d/claude" "$d/mac-mount"
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1
  sleep 1
  out="$(tmux -L "$s" list-windows -t yuji -F '#{window_index}:#{window_name}' 2>/dev/null | tr '\n' ',')"
  assert_eq "$out" "0:tron,1:floor,"
}

test_session_ensure_is_idempotent() {
  local s d id1 id2 n; s="$(new_sock)"; d="$(mk_stubs)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1
  id1="$(tmux -L "$s" display-message -p -t yuji '#{session_id}' 2>/dev/null)"
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1
  id2="$(tmux -L "$s" display-message -p -t yuji '#{session_id}' 2>/dev/null)"
  n="$(tmux -L "$s" list-windows -t yuji 2>/dev/null | wc -l | tr -d ' ')"
  assert_eq "$id1" "$id2"
  assert_eq "$n" "2"
}

test_session_sets_window_size_latest() {
  local s d out; s="$(new_sock)"; d="$(mk_stubs)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1
  out="$(tmux -L "$s" show-options -g window-size 2>/dev/null)"
  assert_contains "$out" "latest"
}

test_attach_desk_selects_floor() {
  local s d cur; s="$(new_sock)"; d="$(mk_stubs)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1
  YUJI_TMUX_SOCKET="$s" YUJI_ATTACH_DRY_RUN=1 "$B/yuji-attach" desk >/dev/null 2>&1
  cur="$(tmux -L "$s" display-message -p -t desk '#{window_name}' 2>/dev/null)"
  assert_eq "$cur" "floor"
}

test_attach_phone_selects_tron() {
  local s d cur; s="$(new_sock)"; d="$(mk_stubs)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1
  YUJI_TMUX_SOCKET="$s" YUJI_ATTACH_DRY_RUN=1 "$B/yuji-attach" phone >/dev/null 2>&1
  cur="$(tmux -L "$s" display-message -p -t phone '#{window_name}' 2>/dev/null)"
  assert_eq "$cur" "tron"
}

test_grouped_sessions_keep_independent_windows() {
  local s d desk phone; s="$(new_sock)"; d="$(mk_stubs)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1
  YUJI_TMUX_SOCKET="$s" YUJI_ATTACH_DRY_RUN=1 "$B/yuji-attach" desk  >/dev/null 2>&1
  YUJI_TMUX_SOCKET="$s" YUJI_ATTACH_DRY_RUN=1 "$B/yuji-attach" phone >/dev/null 2>&1
  desk="$(tmux  -L "$s" display-message -p -t desk  '#{window_name}' 2>/dev/null)"
  phone="$(tmux -L "$s" display-message -p -t phone '#{window_name}' 2>/dev/null)"
  assert_eq "$desk" "floor"
  assert_eq "$phone" "tron"
}

test_session_ensure_errors_clearly_without_server() {
  local s d rc=0; s="$(new_sock)"; d="$(mk_stubs)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  tmux -L "$s" kill-server 2>/dev/null
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" "$B/yuji-session" ensure >/dev/null 2>&1 || rc=$?
  assert_eq "$rc" 0
  tmux -L "$s" has-session -t yuji 2>/dev/null || { flag; echo "    session not created"; }
}

test_up_narrow_terminal_picks_phone() {
  local out; out="$(YUJI_UP_DRY_RUN=1 COLUMNS=50 "$B/yuji-up" 2>&1)"
  assert_contains "$out" "ensure phone"
}

test_up_wide_terminal_picks_desk() {
  local out; out="$(YUJI_UP_DRY_RUN=1 COLUMNS=200 "$B/yuji-up" 2>&1)"
  assert_contains "$out" "ensure desk"
}

test_up_explicit_arg_overrides_width() {
  local out; out="$(YUJI_UP_DRY_RUN=1 COLUMNS=200 "$B/yuji-up" phone 2>&1)"
  assert_contains "$out" "ensure phone"
}

test_up_inside_tmux_uses_switch_client() {
  local out; out="$(YUJI_UP_DRY_RUN=1 COLUMNS=200 TMUX="/tmp/fake,1,0" "$B/yuji-up" 2>&1)"
  assert_contains "$out" "switch-client"
  assert_not_contains "$out" "attach"
}

test_up_creates_session_if_absent() {
  local s d rc=0; s="$(new_sock)"; d="$(mk_stubs)"
  trap 'tmux -L "$s" kill-server 2>/dev/null' EXIT
  # TMUX= so the test is deterministic whether or not the runner is in tmux
  YUJI_TMUX_SOCKET="$s" PATH="$d:$PATH" YUJI_ATTACH_DRY_RUN=1 COLUMNS=200 TMUX= \
    "$B/yuji-up" >/dev/null 2>&1
  tmux -L "$s" has-session -t yuji 2>/dev/null || rc=$?
  assert_eq "$rc" 0
}

test_root_tron_up_delegates() {
  local a b; local root; root="$(cd "$B/../.." && pwd)"
  a="$(YUJI_UP_DRY_RUN=1 COLUMNS=200 "$B/yuji-up" 2>&1)"
  b="$(YUJI_UP_DRY_RUN=1 COLUMNS=200 "$root/tron-up" 2>&1)"
  assert_eq "$b" "$a"
}

# ---------- Task 4: tron-dispatch ----------

# A `claude` stub that records its argv and then becomes a process genuinely
# named "claude" — measured fact: tmux's pane_current_command reports the
# executable's name, so a plain shell script named `claude` reports "bash" and
# would not exercise the real liveness check.
mk_claude_stub() { # -> dir
  local d; d="$(mktemp -d)"; mkdir -p "$d/bin"
  cp /bin/sleep "$d/bin/claude"
  cat > "$d/claude" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$@" >> "$0.argv"
exec "$(dirname "$0")/bin/claude" 300
STUB
  printf '#!/usr/bin/env bash\nexit 1\n' > "$d/mac-mount"
  chmod +x "$d/claude" "$d/mac-mount"
  printf '%s' "$d"
}

# Sets ROOT / SOCK / STUB and ensures a session. Call from inside a test.
dispatch_env() {
  ROOT="$(new_root)"; mk_registry "$ROOT"
  SOCK="$(new_sock)"; STUB="$(mk_claude_stub)"
  YUJI_WORKSPACE="$ROOT" YUJI_TMUX_SOCKET="$SOCK" PATH="$STUB:$PATH" \
    "$B/yuji-session" ensure >/dev/null 2>&1
}
td() { YUJI_WORKSPACE="$ROOT" YUJI_TMUX_SOCKET="$SOCK" PATH="$STUB:$PATH" "$B/tron-dispatch" "$@" 2>&1; }
floor_panes() { tmux -L "$SOCK" list-panes -t yuji:floor -F "$1" 2>/dev/null; }

test_dispatch_creates_titled_floor_pane() {
  local n; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  td alpha "do the thing" >/dev/null
  sleep 1
  n="$(floor_panes '#{pane_index}' | wc -l | tr -d ' ')"
  assert_eq "$n" "2"
  assert_contains "$(floor_panes '#{pane_title}' | tr '\n' ',')" "alpha"
}

test_dispatch_passes_brief_as_argv() {
  dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  td alpha "ship the billing page" >/dev/null
  sleep 1
  assert_contains "$(cat "$STUB/claude.argv" 2>/dev/null)" "ship the billing page"
}

test_dispatch_reuses_existing_pane() {
  local n1 n2; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  td alpha "first" >/dev/null; sleep 1
  n1="$(floor_panes '#{pane_index}' | wc -l | tr -d ' ')"
  td alpha "second" >/dev/null; sleep 1
  n2="$(floor_panes '#{pane_index}' | wc -l | tr -d ' ')"
  assert_eq "$n1" "2"
  assert_eq "$n2" "2"
}

test_dispatch_reuse_delivers_brief_as_bracketed_paste() {
  local d out cap; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  # A pane whose process is genuinely named `claude` and which copies its stdin
  # to a file, so we can see exactly what the reuse path types into it.
  # It also enables bracketed-paste mode (DECSET 2004) the way a real TUI does:
  # tmux only brackets a paste when the receiving app has asked for it.
  d="$(mktemp -d)"; mkdir -p "$d/bin"; cp /bin/cat "$d/bin/claude"
  cat > "$d/tui" <<TUI
#!/usr/bin/env bash
printf '\033[?2004h'
exec "$d/bin/claude" > "$d/pane-input"
TUI
  chmod +x "$d/tui"
  tmux -L "$SOCK" split-window -t yuji:floor -d "exec $d/tui" 2>/dev/null
  tmux -L "$SOCK" set-option -p -t yuji:floor.1 @project alpha 2>/dev/null
  sleep 1
  td alpha "ship the billing page" >/dev/null
  sleep 1
  cap="$(cat "$d/pane-input" 2>/dev/null)"
  # The brief is multi-line. Delivered as bare keystrokes, each newline is an
  # Enter and the TUI submits the brief a line at a time. Bracketed paste
  # (ESC[200~ … ESC[201~) is what makes the newlines literal text.
  assert_contains "$cap" "$(printf '\033[200~')"
  assert_contains "$cap" "**Goal:** ship the billing page"
  assert_contains "$cap" "**Priority:**"
}

test_dispatch_refuses_send_to_dead_claude() {
  local out rc=0 cap; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  # A pane claimed by alpha that is now a bare shell — i.e. claude exited under
  # it. Carries @project, exactly as a dispatch-created pane would, so the
  # lookup finds it and the liveness guard is the thing under test.
  # send-keys here would run the brief as shell commands.
  tmux -L "$SOCK" split-window -t yuji:floor -d 2>/dev/null
  tmux -L "$SOCK" set-option -p -t yuji:floor.1 @project alpha 2>/dev/null
  tmux -L "$SOCK" select-pane -t yuji:floor.1 -T alpha 2>/dev/null
  out="$(td alpha "echo pwned")" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "not running claude"
  cap="$(tmux -L "$SOCK" capture-pane -p -t yuji:floor.1 2>/dev/null)"
  assert_not_contains "$cap" "echo pwned"
}

test_dispatch_brief_with_shell_metachars() {
  local brief; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  # Canary touches stand in for the plan's `rm -rf /`: a test whose failure mode
  # is deleting the filesystem is not acceptable. Same injection, safe blast radius.
  brief=";touch $ROOT/CANARY;\`touch $ROOT/CANARY2\`"
  td alpha "$brief" >/dev/null
  sleep 1
  assert_contains "$(cat "$STUB/claude.argv" 2>/dev/null)" "touch $ROOT/CANARY"
  [ -e "$ROOT/CANARY" ]  && { flag; echo "    CANARY created — brief was evaluated by a shell"; }
  [ -e "$ROOT/CANARY2" ] && { flag; echo "    CANARY2 created — backticks were evaluated"; }
  return 0
}

test_dispatch_project_path_with_space() {
  local p; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  td spacey "work here" >/dev/null
  sleep 1
  p="$(tmux -L "$SOCK" list-panes -t yuji:floor -F '#{pane_title} #{pane_current_path}' 2>/dev/null | grep '^spacey ' | sed 's/^spacey //')"
  assert_eq "$p" "$ROOT/a space/beta"
}

test_dispatch_unknown_project_exits_nonzero() {
  local out rc=0; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  out="$(td nope "x")" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "alpha"
}

test_dispatch_ralph_guard_blocks_orchestrator() {
  local out rc=0; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  out="$(td spacey "x" --skill goal-orchestrator)" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "--force-orchestrator"
}

test_dispatch_force_overrides_ralph_guard() {
  local rc=0; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  td spacey "x" --skill goal-orchestrator --force-orchestrator >/dev/null || rc=$?
  assert_eq "$rc" 0
}

test_dispatch_ralph_guard_allows_conductor() {
  local rc=0; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  td spacey "x" --skill conductor >/dev/null || rc=$?
  assert_eq "$rc" 0
}

test_dispatch_skill_prefixes_brief() {
  dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  td alpha "plan the roadmap" --skill conductor >/dev/null
  sleep 1
  assert_contains "$(cat "$STUB/claude.argv" 2>/dev/null)" "/conductor plan the roadmap"
}

test_dispatch_appends_jsonl_line() {
  local line; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  td alpha "log me" >/dev/null; sleep 1
  line="$(tail -1 "$ROOT/ai-core/logs/dispatches.jsonl" 2>/dev/null)"
  assert_eq "$(printf '%s' "$line" | jq -r '.project' 2>/dev/null)" "alpha"
  assert_ne "$(printf '%s' "$line" | jq -r '.brief_hash' 2>/dev/null)" ""
}

test_dispatch_without_session_exits_clearly() {
  local out rc=0
  ROOT="$(new_root)"; mk_registry "$ROOT"; SOCK="$(new_sock)"; STUB="$(mk_claude_stub)"
  trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  out="$(td alpha "x")" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "yuji-session ensure"
}

# ---------- Task 5: tron-status ----------

ts() { YUJI_WORKSPACE="$ROOT" YUJI_TMUX_SOCKET="$SOCK" PATH="$STUB:$PATH" "$B/tron-status" "$@" 2>&1; }

git_init_at() { # dir branch
  ( cd "$1" && git init -q -b "$2" . \
    && git -c user.email=t@t -c user.name=t commit -q --allow-empty -m init ) >/dev/null 2>&1
}

mk_conductor() { # dir json
  mkdir -p "$1/product"; printf '%s' "$2" > "$1/product/conductor.json"
}

test_status_lists_live_pane_with_branch() {
  local out; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  git_init_at "$ROOT/alpha" feat-billing
  td alpha "work" >/dev/null; sleep 1
  out="$(ts)"
  assert_contains "$out" "feat-billing"
  assert_contains "$out" "live"
}

test_status_marks_dead_pane_idle() {
  local out; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  git_init_at "$ROOT/alpha" main
  mk_conductor "$ROOT/alpha" '{"milestone":"M1","phase":"executing"}'
  td alpha "work" >/dev/null; sleep 1
  tmux -L "$SOCK" kill-pane -t "$(tmux -L "$SOCK" list-panes -t yuji:floor -F '#{pane_id} #{@project}' | grep ' alpha$' | cut -d' ' -f1)" 2>/dev/null
  sleep 1
  out="$(ts alpha)"
  assert_contains "$out" "idle"
}

test_status_reads_conductor_milestone() {
  local out; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  git_init_at "$ROOT/alpha" main
  mk_conductor "$ROOT/alpha" '{"milestone":"M1","phase":"executing"}'
  out="$(ts alpha)"
  assert_contains "$out" "M1"
  assert_contains "$out" "executing"
}

test_status_counts_open_feature_states() {
  local out; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  git_init_at "$ROOT/alpha" main
  mkdir -p "$ROOT/alpha/features/a" "$ROOT/alpha/features/b"
  printf '{"slug":"a","status":"done"}'     > "$ROOT/alpha/features/a/state.json"
  printf '{"slug":"b","status":"building"}' > "$ROOT/alpha/features/b/state.json"
  td alpha "work" >/dev/null; sleep 1
  out="$(ts alpha)"
  assert_contains "$out" "1 open"   # not bare "1": digits appear in error text too
}

test_status_narrow_mode_one_line_per_project() {
  local out; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  git_init_at "$ROOT/alpha" main
  mk_conductor "$ROOT/alpha" '{"milestone":"M1","phase":"executing"}'
  out="$(COLUMNS=50 ts alpha)"
  assert_not_contains "$out" "PROJECT"
  assert_contains "$out" "alpha"
}

test_status_single_project_arg_filters() {
  local out; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  git_init_at "$ROOT/alpha" main; git_init_at "$ROOT/a space/beta" main
  mk_conductor "$ROOT/alpha" '{"milestone":"M1","phase":"executing"}'
  mk_conductor "$ROOT/a space/beta" '{"milestone":"M9","phase":"planning"}'
  out="$(ts alpha)"
  assert_contains "$out" "alpha"
  assert_not_contains "$out" "M9"
}

test_status_no_panes_prints_empty_message() {
  local out; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  out="$(ts)"
  assert_contains "$out" "no agents on floor"
}

test_status_reports_attached_clients() {
  local out; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  YUJI_TMUX_SOCKET="$SOCK" YUJI_ATTACH_DRY_RUN=1 "$B/yuji-attach" desk  >/dev/null 2>&1
  YUJI_TMUX_SOCKET="$SOCK" YUJI_ATTACH_DRY_RUN=1 "$B/yuji-attach" phone >/dev/null 2>&1
  out="$(ts)"
  assert_contains "$out" "desk"
  assert_contains "$out" "phone"
}

test_status_skips_unreadable_worktree_path() {
  local out rc=0; dispatch_env; trap 'tmux -L "$SOCK" kill-server 2>/dev/null' EXIT
  git_init_at "$ROOT/alpha" main
  mk_conductor "$ROOT/alpha" \
    '{"milestone":"M3","phase":"executing","worktree":"/Users/yujinojima/Developer/nope"}'
  out="$(ts alpha)" || rc=$?
  assert_eq "$rc" 0
  assert_contains "$out" "alpha"
  assert_contains "$out" "M3"
  assert_contains "$out" "worktree missing"
}

# ---------- Task 6: decision mirror ----------

# Builds a fixture claude-mem db with the real column set. Rows are given as
# python literals on stdin: (project, type, title, subtitle, facts, created_at)
mk_memdb() { # dbpath  <<< rows
  python3 - "$1" <<'PY'
import sqlite3, sys
db = sys.argv[1]
c = sqlite3.connect(db)
c.execute("""CREATE TABLE observations (
  id INTEGER PRIMARY KEY AUTOINCREMENT, memory_session_id TEXT, project TEXT,
  text TEXT, type TEXT, title TEXT, subtitle TEXT, facts TEXT, narrative TEXT,
  concepts TEXT, files_read TEXT, files_modified TEXT, prompt_number INTEGER,
  discovery_tokens INTEGER, created_at TEXT, created_at_epoch INTEGER,
  content_hash TEXT, generated_by_model TEXT, relevance_count INTEGER)""")
rows = [
  ("YujiProject","decision","Chose Option B for panels",
   "Phone sees tron only","[\"Option B chosen.\",\"Phone: tron only.\"]","2026-12-03T22:21:25.495Z"),
  ("YujiProject","decision","Payout structure decided",
   "Flat referral fee","[\"Flat fee over tiers.\"]","2026-12-04T08:32:00.000Z"),
  ("YujiProject","discovery","Some discovery",
   "not a decision","[\"irrelevant\"]","2026-12-04T08:33:00.000Z"),
]
for p,t,ti,su,fa,ca in rows:
    c.execute("INSERT INTO observations (project,type,title,subtitle,facts,created_at)"
              " VALUES (?,?,?,?,?,?)", (p,t,ti,su,fa,ca))
c.commit(); c.close()
PY
}

mirror() { # db vault [args...]
  local db="$1" vault="$2"; shift 2
  python3 "$B/mirror-decisions.py" --db "$db" --vault "$vault" "$@" 2>&1
}

notes_in() { find "$1/Decisions" -name '*.md' ! -name 'Index.md' 2>/dev/null | wc -l | tr -d ' '; }

test_mirror_writes_one_note_per_decision() {
  local d db v; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/a space/vault"
  mkdir -p "$v"; mk_memdb "$db"
  mirror "$db" "$v" --all >/dev/null
  assert_eq "$(notes_in "$v")" "2"
}

test_mirror_note_has_mem_id_frontmatter() {
  local d db v f; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"; mk_memdb "$db"
  mirror "$db" "$v" --all >/dev/null
  f="$(find "$v/Decisions" -name '*.md' ! -name 'Index.md' | head -1)"
  assert_contains "$(cat "$f")" "mem_id:"
}

test_mirror_renders_facts_as_list() {
  local d db v body; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"; mk_memdb "$db"
  mirror "$db" "$v" --all >/dev/null
  body="$(cat "$v/Decisions/YujiProject/"*chose-option-b*.md)"
  assert_contains "$body" "- Option B chosen."
  assert_contains "$body" "- Phone: tron only."
}

test_mirror_is_idempotent() {
  local d db v out2 sum1 sum2; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"; mk_memdb "$db"
  mirror "$db" "$v" --all >/dev/null
  sum1="$(tree_sum "$v")"
  out2="$(mirror "$db" "$v" --all)"
  sum2="$(tree_sum "$v")"
  assert_contains "$out2" "0"
  assert_eq "$sum2" "$sum1"
}

test_mirror_index_is_newest_first() {
  local d db v first; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"; mk_memdb "$db"
  mirror "$db" "$v" --all >/dev/null
  first="$(grep -n 'payout\|option-b' "$v/Decisions/YujiProject/Index.md" | head -1)"
  assert_contains "$first" "payout"   # 2026-12-04 row precedes the 2026-12-03 row
}

test_mirror_slug_collision_gets_suffix() {
  local d db v n; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"
  python3 - "$db" <<'PY'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
c.execute("""CREATE TABLE observations (id INTEGER PRIMARY KEY AUTOINCREMENT,
  project TEXT, type TEXT, title TEXT, subtitle TEXT, facts TEXT, created_at TEXT)""")
for i in (1,2):
    c.execute("INSERT INTO observations (project,type,title,subtitle,facts,created_at)"
              " VALUES ('P','decision','Same Title','s','[\"f\"]','2026-12-04T0%d:00:00Z')" % i)
c.commit(); c.close()
PY
  mirror "$db" "$v" --all >/dev/null
  n="$(notes_in "$v")"
  assert_eq "$n" "2"
  [ -f "$v/Decisions/P/2026-12-04-same-title.md" ]   || { flag; echo "    base slug missing"; }
  [ -f "$v/Decisions/P/2026-12-04-same-title-2.md" ] || { flag; echo "    -2 suffix missing"; }
  return 0
}

test_mirror_slug_strips_path_separators() {
  local d db v; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"
  python3 - "$db" <<'PY'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
c.execute("""CREATE TABLE observations (id INTEGER PRIMARY KEY AUTOINCREMENT,
  project TEXT, type TEXT, title TEXT, subtitle TEXT, facts TEXT, created_at TEXT)""")
c.execute("INSERT INTO observations (project,type,title,subtitle,facts,created_at)"
          " VALUES ('P','decision','a/b: c','s','[\"f\"]','2026-12-04T01:00:00Z')")
c.commit(); c.close()
PY
  mirror "$db" "$v" --all >/dev/null
  assert_eq "$(notes_in "$v")" "1"
  [ -d "$v/Decisions/P/a" ] && { flag; echo "    slug created a subdirectory"; }
  return 0
}

test_mirror_slug_handles_unicode() {
  local d db v f; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"
  python3 - "$db" <<'PY'
import sqlite3, sys
c = sqlite3.connect(sys.argv[1])
c.execute("""CREATE TABLE observations (id INTEGER PRIMARY KEY AUTOINCREMENT,
  project TEXT, type TEXT, title TEXT, subtitle TEXT, facts TEXT, created_at TEXT)""")
c.execute("INSERT INTO observations (project,type,title,subtitle,facts,created_at)"
          " VALUES ('P','decision','決定 jiyu','s','[\"f\"]','2026-12-04T01:00:00Z')")
c.commit(); c.close()
PY
  mirror "$db" "$v" --all >/dev/null
  f="$(find "$v/Decisions" -name '*.md' ! -name 'Index.md' | head -1)"
  assert_eq "$(basename "$f" | LC_ALL=C grep -c '^[a-zA-Z0-9.-]*$')" "1"
  assert_contains "$(cat "$f")" "jiyu"
}

test_mirror_opens_db_readonly() {
  local d db v rc=0; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"; mk_memdb "$db"; chmod 444 "$db"
  mirror "$db" "$v" --all >/dev/null || rc=$?
  assert_eq "$rc" 0
  assert_eq "$(notes_in "$v")" "2"
}

test_mirror_tolerates_wal_writer() {
  local d db v out rc=0; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"; mk_memdb "$db"
  # Hold an open write transaction in WAL mode for the duration of the run.
  python3 - "$db" <<'PY' &
import sqlite3, sys, time
c = sqlite3.connect(sys.argv[1], isolation_level=None)
c.execute("PRAGMA journal_mode=WAL")
c.execute("BEGIN IMMEDIATE")
c.execute("INSERT INTO observations (project,type,title,created_at)"
          " VALUES ('P','decision','held','2026-12-04T02:00:00Z')")
time.sleep(3)
c.execute("ROLLBACK"); c.close()
PY
  sleep 1
  out="$(mirror "$db" "$v" --all)" || rc=$?
  wait
  assert_eq "$rc" 0
  assert_not_contains "$out" "database is locked"
}

test_decide_writes_manual_tagged_note() {
  local d v out f; d="$(mktemp -d)"; v="$d/vault"; mkdir -p "$v"
  out="$(YUJI_VAULT="$v" "$B/tron-decide" "Went with grouped sessions" "zoom is window-level" --project P 2>&1)"
  f="$(find "$v/Decisions" -name '*.md' ! -name 'Index.md' | head -1)"
  assert_contains "$(cat "$f" 2>/dev/null)" "manual"
}

test_mirror_since_filters_by_date() {
  local d db v out; d="$(mktemp -d)"; db="$d/mem.db"; v="$d/vault"
  mkdir -p "$v"; mk_memdb "$db"
  out="$(mirror "$db" "$v" --since 2099-01-01)"
  assert_eq "$(notes_in "$v")" "0"
  assert_contains "$out" "0"
}

# ---------- Task 7: installer ----------

inst() { "$B/install.sh" --prefix "$1" --systemd-dir "$2" 2>&1; }

test_install_symlinks_all_executables() {
  local d n; d="$(mktemp -d)"; mkdir -p "$d/bin" "$d/systemd"
  inst "$d/bin" "$d/systemd" >/dev/null
  n="$(find "$d/bin" -type l | wc -l | tr -d ' ')"
  assert_eq "$n" "10"
  # every link must point into ai-core/bin
  assert_eq "$(find "$d/bin" -type l -exec readlink {} \; | grep -vc "/ai-core/bin/")" "0"
}

test_install_links_tron_up_alias() {
  local d; d="$(mktemp -d)"; mkdir -p "$d/bin" "$d/systemd"
  inst "$d/bin" "$d/systemd" >/dev/null
  assert_eq "$(basename "$(readlink "$d/bin/tron-up")")" "yuji-up"
}

test_install_is_idempotent() {
  local d s1 s2; d="$(mktemp -d)"; mkdir -p "$d/bin" "$d/systemd"
  inst "$d/bin" "$d/systemd" >/dev/null
  # guard against a vacuous pass: an install that did nothing is also "stable"
  assert_eq "$(find "$d/bin" -type l | wc -l | tr -d ' ')" "10"
  s1="$(tree_sum "$d")"
  inst "$d/bin" "$d/systemd" >/dev/null
  s2="$(tree_sum "$d")"
  assert_eq "$s2" "$s1"
}

test_install_writes_tmux_unit() {
  local d u; d="$(mktemp -d)"; mkdir -p "$d/bin" "$d/systemd"
  inst "$d/bin" "$d/systemd" >/dev/null
  u="$(cat "$d/systemd/yuji-tmux.service" 2>/dev/null)"
  assert_contains "$u" "yuji-session ensure"
  assert_contains "$u" "Type=forking"
}

test_install_writes_mirror_timer() {
  local d t; d="$(mktemp -d)"; mkdir -p "$d/bin" "$d/systemd"
  inst "$d/bin" "$d/systemd" >/dev/null
  t="$(cat "$d/systemd/yuji-mirror.timer" 2>/dev/null)"
  assert_contains "$t" "OnCalendar=hourly"
  assert_contains "$t" "Persistent=true"
  assert_contains "$(cat "$d/systemd/yuji-mirror.service" 2>/dev/null)" "tron-mirror-decisions"
}

test_install_prefix_with_space() {
  local d n; d="$(mktemp -d)"; mkdir -p "$d/a space/bin" "$d/systemd"
  inst "$d/a space/bin" "$d/systemd" >/dev/null
  n="$(find "$d/a space/bin" -type l | wc -l | tr -d ' ')"
  assert_eq "$n" "10"
}

test_install_does_not_clobber_foreign_file() {
  local d out rc=0; d="$(mktemp -d)"; mkdir -p "$d/bin" "$d/systemd"
  printf 'do not eat me\n' > "$d/bin/tron-status"
  out="$(inst "$d/bin" "$d/systemd")" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "not a symlink"   # the refusal, not just any failure
  assert_eq "$(cat "$d/bin/tron-status")" "do not eat me"
}

# ---------- Task 10: icloud calendar helper ----------

# Credential handling and argument parsing are testable without network; the
# CalDAV calls themselves are covered by the live check in the brief's Step 5.
PY_VENV="$(cd "$B/../.." >/dev/null && pwd)/ai-core/.venv/bin/python"
[ -x "$PY_VENV" ] || PY_VENV="python3"

cal() { ICLOUD_ENV="$1" "$PY_VENV" "$B/icloud-cal.py" "${@:2}" 2>&1; }

mk_env_file() { # path mode
  mkdir -p "$(dirname "$1")"
  printf 'ICLOUD_USER=yuji@example.com\nICLOUD_APP_PASSWORD=abcd-efgh-ijkl-mnop\n' > "$1"
  chmod "$2" "$1"
}

test_cal_missing_credentials_exits_2() {
  local d out rc=0; d="$(mktemp -d)"
  # points at an icloud.env that does not exist: the message must name the file
  # you are expected to create, and say what goes in it
  out="$(cal "$d/icloud.env" list --from 2026-12-04 --to 2026-12-11)" || rc=$?
  assert_eq "$rc" 2
  assert_contains "$out" "icloud.env"
  assert_contains "$out" "ICLOUD_APP_PASSWORD"
}

test_cal_refuses_world_readable_env_file() {
  local d out rc=0; d="$(mktemp -d)"
  mk_env_file "$d/icloud.env" 644
  out="$(cal "$d/icloud.env" list --from 2026-12-04 --to 2026-12-11)" || rc=$?
  assert_eq "$rc" 2
  assert_contains "$out" "chmod 600"
}

test_cal_list_requires_date_range() {
  local d out rc=0; d="$(mktemp -d)"
  mk_env_file "$d/icloud.env" 600
  out="$(cal "$d/icloud.env" list)" || rc=$?
  assert_ne "$rc" 0
  assert_contains "$out" "--from"
}

test_cal_never_prints_password() {
  local d out; d="$(mktemp -d)"
  mk_env_file "$d/icloud.env" 600
  # Every failure path must stay quiet about the secret, including tracebacks.
  out="$(cal "$d/icloud.env" list)"
  out="$out$(cal "$d/icloud.env" list --from 2026-12-04 --to 2026-12-11 --server https://127.0.0.1:1 2>&1)"
  out="$out$(cal "$d/icloud.env" bogus-subcommand 2>&1)"
  assert_contains "$out" "--from"                    # the script actually ran
  assert_not_contains "$out" "abcd-efgh-ijkl-mnop"   # ...and said nothing about the secret
}

# ---------- installed-path invocation (via symlink) ----------

# install.sh symlinks these into ~/.local/bin, which is how they are actually
# run. lib.sh is deliberately NOT linked (it is sourced, never executed), so a
# script that resolves its own directory from "$0" instead of from the resolved
# symlink target looks for lib.sh next to the LINK and fails. Every command is
# affected, and no in-repo test notices.
test_installed_symlink_resolves_lib() {
  local d out stub pair f
  d="$(mktemp -d)/a space/bin"; mkdir -p "$d"
  stub="$(mk_stubs)"
  # name:target, mirroring install.sh — tron-up is an alias for yuji-up.
  for pair in tron-up:yuji-up tron-status:tron-status tron-dispatch:tron-dispatch \
              tron-decide:tron-decide yuji-session:yuji-session \
              yuji-attach:yuji-attach tron:tron; do
    ln -sfn "$B/${pair##*:}" "$d/${pair%%:*}"
  done
  # Invocations are side-effect-free (dry runs, or args that exit on usage) and
  # each is wrapped in `timeout` with stdout/stderr to a file: a tmux call on a
  # fresh socket can leave a daemon holding the captured pipe open, which hangs
  # a command substitution forever.
  for pair in tron-up: tron-status: tron-dispatch: tron-decide: \
              yuji-session:--probe yuji-attach:--probe tron:; do
    f="${pair%%:*}"
    : > "$stub/out"
    YUJI_UP_DRY_RUN=1 TRON_DRY_RUN=1 COLUMNS=200 \
      YUJI_TMUX_SOCKET="$(new_sock)" PATH="$stub:$PATH" \
      timeout 10 "$d/$f" ${pair##*:} > "$stub/out" 2>&1
    out="$(cat "$stub/out")"
    assert_not_contains "$out" "lib.sh: No such file or directory"
    assert_not_contains "$out" "yt: command not found"
    assert_not_contains "$out" "yuji_root: command not found"
    assert_not_contains "$out" "project_names: command not found"
  done
}

# ---------- run ----------

for t in $(declare -F | awk '{print $3}' | grep '^test_'); do run_test "$t"; done
echo "---"
echo "passed: $PASSED  failed: $FAILED"
[ "$FAILED" -eq 0 ]
