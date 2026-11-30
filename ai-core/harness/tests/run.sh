#!/usr/bin/env bash
# Test runner for ai-core/harness. Bash 3.2 compatible.
# Usage: bash ai-core/harness/tests/run.sh [test_name_filter]

HERE="$(cd "$(dirname "$0")" && pwd)"
H="$(cd "$HERE/.." && pwd)"   # harness dir under test
PASSED=0
FAILED=0
FILTER="${1:-}"

# ---------- helpers ----------

new_root() {
  # Creates a fixture harness root (with a space in its path) and echoes it.
  local tmp
  tmp="$(mktemp -d)"
  mkdir -p "$tmp/Yuji Root/agents" "$tmp/Yuji Root/skills"
  printf '%s' "$tmp/Yuji Root"
}

mk_agent() { # root name [frontmatter-name]
  local n="${3:-$2}"
  printf -- '---\nname: %s\ndescription: test agent %s\n---\nbody\n' "$n" "$2" > "$1/agents/$2.md"
}

mk_skill() { # root name [body]
  mkdir -p "$1/skills/$2"
  printf -- '---\nname: %s\ndescription: test skill %s\n---\n%s\n' "$2" "$2" "${3:-body}" > "$1/skills/$2/SKILL.md"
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
assert_contains() { case "$1" in *"$2"*) return 0;; esac; flag; echo "    missing: [$2]"; echo "    in: [$1]"; return 1; }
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

# ---------- Task 1: manifest / lib / check ----------

test_manifest_entries_filters_by_machine() {
  local r; r="$(new_root)"
  printf 'agent a linux,mac\nskill s mac\n' > "$r/manifest.txt"
  local lin mac
  lin="$(HARNESS_ROOT="$r" bash -c '. "$1/lib.sh"; manifest_entries linux' _ "$H")"
  mac="$(HARNESS_ROOT="$r" bash -c '. "$1/lib.sh"; manifest_entries mac' _ "$H")"
  assert_eq "$lin" "$(printf 'agent\ta')"
  assert_eq "$mac" "$(printf 'agent\ta\nskill\ts')"
}

test_check_missing_source_fails() {
  local r; r="$(new_root)"
  printf 'agent ghost linux\n' > "$r/manifest.txt"
  local out rc=0
  out="$(HARNESS_ROOT="$r" bash "$H/check.sh")" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "FAIL: agent ghost: missing agents/ghost.md"
}

test_check_frontmatter_name_mismatch_fails() {
  local r; r="$(new_root)"
  mk_agent "$r" a b
  printf 'agent a linux\n' > "$r/manifest.txt"
  local out rc=0
  out="$(HARNESS_ROOT="$r" bash "$H/check.sh")" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "FAIL: agent a: frontmatter name is 'b'"
}

test_check_bad_target_fails() {
  local r; r="$(new_root)"
  mk_agent "$r" a
  printf 'agent a windows\n' > "$r/manifest.txt"
  local out rc=0
  out="$(HARNESS_ROOT="$r" bash "$H/check.sh")" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "FAIL: bad target 'windows'"
}

test_check_dangling_skill_ref_fails() {
  local r; r="$(new_root)"
  mk_skill "$r" s 'Read ~/.claude/skills/other/agents/x.md and follow it.'
  mk_skill "$r" other
  printf 'skill s mac\nskill other linux\n' > "$r/manifest.txt"
  local out rc=0
  out="$(HARNESS_ROOT="$r" bash "$H/check.sh")" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "FAIL: skill s references ~/.claude/skills/other (not installed on mac)"
}

test_check_clean_fixture_passes() {
  local r; r="$(new_root)"
  mk_agent "$r" a
  mk_skill "$r" s 'Read ~/.claude/skills/s/agents/x.md'
  printf '# comment\nagent a linux,mac\n\nskill s mac\nretire agent old mac\n' > "$r/manifest.txt"
  HARNESS_ROOT="$r" bash "$H/check.sh" >/dev/null
}

# ---------- Task 3: install.sh ----------

install_fixture() { # echoes root; creates agents a,b skill s; HOME + workspace siblings
  local r; r="$(new_root)"
  mk_agent "$r" a; mk_agent "$r" b; mk_skill "$r" s
  printf 'agent a linux,mac\nagent b linux,mac\nskill s linux,mac\nretire agent explainer mac\n' > "$r/manifest.txt"
  mkdir -p "$r/../home" "$r/../ws"
  printf '%s' "$r"
}
inst() { # root machine [args...]
  local r="$1" m="$2"; shift 2
  HOME="$r/../home" YUJI_WORKSPACE="$r/../ws" HARNESS_ROOT="$r" bash "$H/install.sh" "$m" "$@"
}

test_install_links_entries() {
  local r; r="$(install_fixture)"
  inst "$r" mac >/dev/null
  assert_link_to "$r/../home/.claude/agents/a.md" "$r/agents/a.md"
  assert_link_to "$r/../home/.claude/skills/s" "$r/skills/s"
}

test_install_linux_agents_go_to_workspace() {
  local r; r="$(install_fixture)"
  inst "$r" linux >/dev/null
  assert_link_to "$r/../ws/.claude/agents/a.md" "$r/agents/a.md"
  assert_eq "$([ -e "$r/../home/.claude/agents/a.md" ] && echo exists || echo absent)" absent
  assert_link_to "$r/../home/.claude/skills/s" "$r/skills/s"
}

test_install_backs_up_real_files() {
  local r; r="$(install_fixture)"
  mkdir -p "$r/../home/.claude/skills/s"; echo keep > "$r/../home/.claude/skills/s/x"
  inst "$r" mac >/dev/null
  assert_link_to "$r/../home/.claude/skills/s" "$r/skills/s"
  local found; found="$(ls "$r"/../home/.claude/backups/harness-*/skills/s/x 2>/dev/null | head -1)"
  assert_eq "$(cat "$found" 2>/dev/null)" keep
}

test_install_idempotent() {
  local r; r="$(install_fixture)"
  inst "$r" mac >/dev/null
  local out; out="$(inst "$r" mac)"
  assert_contains "$out" "ok "
  assert_eq "$(echo "$out" | grep -v '^ok ' | grep -c .)" 0
  assert_link_to "$r/../home/.claude/agents/a.md" "$r/agents/a.md"
  assert_eq "$(ls -d "$r"/../home/.claude/backups/harness-* 2>/dev/null | grep -c .)" 0
}

test_install_prunes_stale_links() {
  local r; r="$(install_fixture)"
  inst "$r" mac >/dev/null
  ln -s /tmp/foreign-target "$r/../home/.claude/agents/foreign.md"
  printf 'agent a linux,mac\nskill s linux,mac\n' > "$r/manifest.txt"
  inst "$r" mac >/dev/null
  assert_eq "$([ -L "$r/../home/.claude/agents/b.md" ] && echo present || echo pruned)" pruned
  assert_link_to "$r/../home/.claude/agents/foreign.md" /tmp/foreign-target
  assert_link_to "$r/../home/.claude/agents/a.md" "$r/agents/a.md"
}

test_install_retire_moves_to_backup() {
  local r; r="$(install_fixture)"
  mkdir -p "$r/../home/.claude/agents"; echo old > "$r/../home/.claude/agents/explainer.md"
  inst "$r" mac >/dev/null
  assert_eq "$([ -e "$r/../home/.claude/agents/explainer.md" ] && echo present || echo gone)" gone
  assert_eq "$(cat "$r"/../home/.claude/backups/harness-*/agents/explainer.md 2>/dev/null)" old
}

test_install_dry_run_changes_nothing() {
  local r; r="$(install_fixture)"
  mkdir -p "$r/../home/.claude/skills/s"; echo keep > "$r/../home/.claude/skills/s/x"
  local before after out
  before="$(tree_sum "$r/../home")"
  out="$(inst "$r" mac --dry-run)"
  after="$(tree_sum "$r/../home")"
  assert_eq "$after" "$before"
  assert_contains "$out" "backup "
  assert_contains "$out" "link "
}

# ---------- Task 4: build-tron.sh ----------

tron_fixture() {
  local r; r="$(new_root)"
  mkdir -p "$r/tron/profiles"
  printf 'C\n' > "$r/tron/core.md"
  printf 'P\n' > "$r/tron/profiles/linux.md"
  printf 'M\n' > "$r/tron/profiles/mac.md"
  printf '%s' "$r"
}

test_build_tron_concatenates() {
  local r; r="$(tron_fixture)"
  HARNESS_ROOT="$r" bash "$H/build-tron.sh"
  assert_eq "$(cat "$r/tron/build/tron-linux.md")" "$(printf 'C\n\nP')"
  assert_eq "$(cat "$r/tron/build/tron-mac.md")" "$(printf 'C\n\nM')"
}

test_build_tron_check_detects_stale() {
  local r; r="$(tron_fixture)"
  HARNESS_ROOT="$r" bash "$H/build-tron.sh"
  HARNESS_ROOT="$r" bash "$H/build-tron.sh" --check >/dev/null
  printf 'C2\n' > "$r/tron/core.md"
  local out rc=0
  out="$(HARNESS_ROOT="$r" bash "$H/build-tron.sh" --check)" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "FAIL: tron/build/tron-linux.md is stale"
}

# ---------- Task 6: sync-mac.sh ----------

sync_fixture() { # root with mac agent 'debugger', linux-only agent 'director', mac skill s, tron build
  local r; r="$(new_root)"
  mk_agent "$r" debugger; mk_agent "$r" director; mk_skill "$r" s
  mkdir -p "$r/tron/build"; printf 'TRON MAC\n' > "$r/tron/build/tron-mac.md"
  printf 'agent debugger linux,mac\nagent director linux\nskill s mac\n' > "$r/manifest.txt"
  printf '%s' "$r"
}
syn() { # root target [args...]
  local r="$1" t="$2"; shift 2
  HARNESS_ROOT="$r" SYNC_LOCAL_TARGET="$t" bash "$H/sync-mac.sh" --no-install "$@"
}

test_sync_copies_only_mac_entries() {
  local r t; r="$(sync_fixture)"; t="$r/../mac home/.yuji-ai"
  mkdir -p "$r/../mac home"
  syn "$r" "$t" >/dev/null
  assert_eq "$(cat "$t/agents/debugger.md" | head -2 | tail -1)" "name: debugger"
  assert_eq "$([ -e "$t/agents/director.md" ] && echo present || echo absent)" absent
  assert_eq "$(cat "$t/tron/build/tron-mac.md")" "TRON MAC"
  assert_eq "$([ -f "$t/harness/install.sh" ] && [ -f "$t/harness/manifest.txt" ] && echo yes)" yes
  assert_eq "$([ -f "$t/skills/s/SKILL.md" ] && echo yes)" yes
}

test_sync_unreachable_leaves_target() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"
  mkdir -p "$t"; echo existing > "$t/keep"
  local before rc=0 err
  before="$(tree_sum "$r/../mh")"
  err="$(SYNC_FAKE_UNREACHABLE=1 syn "$r" "$t" 2>&1 >/dev/null)" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$err" "ERROR: Mac unreachable"
  assert_eq "$(tree_sum "$r/../mh")" "$before"
}

test_sync_drift_aborts() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"; mkdir -p "$r/../mh"
  syn "$r" "$t" >/dev/null
  echo "mac edit" >> "$t/skills/s/SKILL.md"
  local out rc=0
  out="$(syn "$r" "$t" 2>&1)" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "skills/s/SKILL.md"
  assert_contains "$(cat "$t/skills/s/SKILL.md")" "mac edit"
}

test_sync_force_overwrites_drift() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"; mkdir -p "$r/../mh"
  syn "$r" "$t" >/dev/null
  echo "mac edit" >> "$t/skills/s/SKILL.md"
  syn "$r" "$t" --force >/dev/null
  assert_eq "$(cat "$t/skills/s/SKILL.md")" "$(cat "$r/skills/s/SKILL.md")"
}

test_sync_atomic_swap() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"; mkdir -p "$r/../mh"
  syn "$r" "$t" >/dev/null
  mk_agent "$r" debugger   # unchanged content, re-sync
  syn "$r" "$t" >/dev/null
  assert_eq "$([ -e "$t.incoming" ] || [ -e "$t.prev" ] && echo leftover || echo clean)" clean
  assert_eq "$([ -f "$t/.sync-manifest" ] && echo yes)" yes
}

test_sync_drift_detects_new_file() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"; mkdir -p "$r/../mh"
  syn "$r" "$t" >/dev/null
  echo "new on mac" > "$t/skills/s/notes.md"
  local out rc=0
  out="$(syn "$r" "$t" 2>&1)" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "skills/s/notes.md: NEW"
  assert_eq "$(cat "$t/skills/s/notes.md" 2>/dev/null)" "new on mac"
}

test_sync_clean_resync_reports_no_drift() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"; mkdir -p "$r/../mh"
  syn "$r" "$t" >/dev/null
  assert_eq "$(syn "$r" "$t" --diff)" "No Mac-side edits."
  syn "$r" "$t" >/dev/null
}

# ---------- Final review fixes ----------

test_install_failed_backup_dies() {
  local r; r="$(install_fixture)"
  mkdir -p "$r/../home/.claude/skills/s"; echo keep > "$r/../home/.claude/skills/s/x"
  echo "not a dir" > "$r/../home/.claude/backups"     # mkdir of backup dir will fail
  local rc=0; inst "$r" mac >/dev/null 2>&1 || rc=$?
  assert_eq "$rc" 1
  assert_eq "$([ -e "$r/../home/.claude/skills/s/s" ] && echo nested || echo clean)" clean
  assert_eq "$(cat "$r/../home/.claude/skills/s/x")" keep
}

test_sync_preserves_mtimes() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"; mkdir -p "$r/../mh"
  touch -t 202001010101 "$r/skills/s/SKILL.md"
  syn "$r" "$t" >/dev/null
  assert_eq "$(date -r "$t/skills/s/SKILL.md" +%Y%m%d%H%M)" 202001010101
}

test_sync_drift_read_failure_dies() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"; mkdir -p "$r/../mh"
  syn "$r" "$t" >/dev/null
  echo "mac edit" >> "$t/skills/s/SKILL.md"
  local out rc=0
  out="$(SYNC_FAKE_DRIFT_FAIL=1 syn "$r" "$t" 2>&1)" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "could not read drift state"
  assert_contains "$(cat "$t/skills/s/SKILL.md")" "mac edit"
}

test_sync_runs_check_first() {
  local r t; r="$(sync_fixture)"; t="$r/../mh/.yuji-ai"; mkdir -p "$r/../mh/.yuji-ai"
  printf 'agent debugger linux,mac\nagent ghost mac\nskill s mac\n' > "$r/manifest.txt"
  local before out rc=0
  before="$(tree_sum "$r/../mh")"
  out="$(syn "$r" "$t" 2>&1)" || rc=$?
  assert_eq "$rc" 1
  assert_contains "$out" "check.sh failed"
  assert_eq "$(tree_sum "$r/../mh")" "$before"
}

# ---------- run ----------

for t in $(declare -F | awk '{print $3}' | grep '^test_'); do run_test "$t"; done
echo "---"
echo "passed: $PASSED  failed: $FAILED"
[ "$FAILED" -eq 0 ]
