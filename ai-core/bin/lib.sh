#!/usr/bin/env bash
# Shared helpers for the ai-core/bin operator commands. Bash 3.2 compatible.
# Source it; don't execute it:  . "$(dirname "$0")/lib.sh"
#
# ai-core/configs/projects.json is the only source of project paths. Nothing
# here may hardcode one.

# Workspace root. $YUJI_WORKSPACE wins (tests point it at a fixture); otherwise
# walk up from this file: ai-core/bin/lib.sh -> ai-core -> root.
yuji_root() {
  if [ -n "$YUJI_WORKSPACE" ]; then
    printf '%s' "$YUJI_WORKSPACE"
    return 0
  fi
  ( cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd )
}

registry() { printf '%s/ai-core/configs/projects.json' "$(yuji_root)"; }

project_names() { jq -r '.projects | keys[]' "$(registry)" 2>/dev/null; }

# project_field <name> <field> -> value on stdout, empty when absent.
# `has` rather than `//` so a legitimately false value reads as "false".
project_field() {
  jq -r --arg n "$1" --arg f "$2" \
    '(.projects[$n] // {}) | if has($f) then (.[$f] | tostring) else "" end' \
    "$(registry)" 2>/dev/null
}

is_ralph() { [ "$(project_field "$1" ralph_enabled)" = "true" ]; }

# resolve_project <name[@worktree]> -> absolute path on stdout.
# Exits 1 on an unknown project, a registry path that is not a directory, or an
# @worktree with no match. Never falls back to the workspace root: a stale path
# must fail loudly rather than run an agent in the wrong tree.
resolve_project() {
  local spec="$1" name wt path found cur line br
  case "$spec" in
    *@*) name="${spec%@*}"; wt="${spec##*@}" ;;   # split on the LAST @
    *)   name="$spec"; wt="" ;;
  esac

  path="$(jq -r --arg n "$name" \
    'if (.projects | has($n)) then .projects[$n].path else empty end' \
    "$(registry)" 2>/dev/null)"

  if [ -z "$path" ]; then
    echo "resolve_project: unknown project '$name'. Valid names:" >&2
    project_names | sed 's/^/  /' >&2
    return 1
  fi
  if [ ! -d "$path" ]; then
    echo "resolve_project: '$name' path is not a directory: $path" >&2
    return 1
  fi

  if [ -n "$wt" ]; then
    found=""
    cur=""
    # Match the suffix against the worktree's branch and its directory basename.
    # Basename is checked on the `worktree` line so detached worktrees (which
    # have no `branch` line) still resolve.
    while IFS= read -r line; do
      case "$line" in
        "worktree "*)
          cur="${line#worktree }"
          [ "$(basename "$cur")" = "$wt" ] && found="$cur"
          ;;
        "branch refs/heads/"*)
          br="${line#branch refs/heads/}"
          [ "$br" = "$wt" ] && found="$cur"
          ;;
      esac
    done <<EOF
$(git -C "$path" worktree list --porcelain 2>/dev/null)
EOF
    if [ -z "$found" ]; then
      echo "resolve_project: no worktree '$wt' for project '$name'" >&2
      return 1
    fi
    if [ ! -d "$found" ]; then
      echo "resolve_project: worktree '$wt' path is not a directory: $found" >&2
      return 1
    fi
    ( cd "$found" && pwd )
    return 0
  fi

  ( cd "$path" && pwd )
}

# tmux wrapper. Tests set YUJI_TMUX_SOCKET so they never touch the live server.
yt() {
  if [ -n "$YUJI_TMUX_SOCKET" ]; then
    tmux -L "$YUJI_TMUX_SOCKET" "$@"
  else
    tmux "$@"
  fi
}
