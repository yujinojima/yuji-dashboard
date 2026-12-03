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

# ---------- run ----------

for t in $(declare -F | awk '{print $3}' | grep '^test_'); do run_test "$t"; done
echo "---"
echo "passed: $PASSED  failed: $FAILED"
[ "$FAILED" -eq 0 ]
