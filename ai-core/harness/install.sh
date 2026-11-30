#!/usr/bin/env bash
# Symlinks manifest entries for one machine into Claude Code's agent/skill dirs.
# Usage: install.sh <linux|mac> [--dry-run]
# Env: HOME, HARNESS_ROOT (default: parent of harness/), YUJI_WORKSPACE (required for linux).
# Pre-existing real files at a target are moved to $HOME/.claude/backups/harness-<ts>/, never deleted.
# Bash 3.2 compatible.
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

MACHINE="${1:-}"
DRY=0
[ "${2:-}" = "--dry-run" ] && DRY=1
case "$MACHINE" in linux|mac) ;; *) die "usage: install.sh <linux|mac> [--dry-run]";; esac

SKILLS_DIR="$HOME/.claude/skills"
if [ "$MACHINE" = linux ]; then
  [ -n "${YUJI_WORKSPACE:-}" ] || die "YUJI_WORKSPACE must be set for linux installs"
  AGENTS_DIR="$YUJI_WORKSPACE/.claude/agents"
else
  AGENTS_DIR="$HOME/.claude/agents"
fi
BACKUP_DIR="$HOME/.claude/backups/harness-$(date +%Y%m%d-%H%M%S)"

act() { echo "$*"; }
run() { [ "$DRY" -eq 1 ] || "$@"; }

target_for() { # kind name
  if [ "$1" = agent ]; then printf '%s' "$AGENTS_DIR/$2.md"; else printf '%s' "$SKILLS_DIR/$2"; fi
}

# backup <target> <kind-subdir>: move a real file/dir (or foreign link) into this run's backup dir.
backup() {
  act "backup $1 -> $BACKUP_DIR/$2/"
  run mkdir -p "$BACKUP_DIR/$2" || die "backup failed: could not create $BACKUP_DIR/$2 (left $1 untouched)"
  run mv "$1" "$BACKUP_DIR/$2/" || die "backup failed: could not move $1"
}

subdir_for() { if [ "$1" = agent ]; then echo agents; else echo skills; fi; }

# 1. Link every entry.
WANTED=""
while IFS="$(printf '\t')" read -r kind name; do
  [ -z "$kind" ] && continue
  src="$(entry_source "$kind" "$name")"
  [ -e "$src" ] || die "source missing for $kind $name: $src"
  tgt="$(target_for "$kind" "$name")"
  WANTED="$WANTED
$tgt"
  if [ -L "$tgt" ] && [ "$(readlink "$tgt")" = "$src" ]; then
    act "ok $tgt"; continue
  fi
  run mkdir -p "$(dirname "$tgt")" || die "could not create $(dirname "$tgt")"
  if [ -L "$tgt" ]; then
    case "$(readlink "$tgt")" in
      "$HARNESS_ROOT"/*) run rm "$tgt" || die "could not remove stale link $tgt" ;;           # our own stale link: replace
      *) backup "$tgt" "$(subdir_for "$kind")" ;;   # someone else's link: keep a copy
    esac
  elif [ -e "$tgt" ]; then
    backup "$tgt" "$(subdir_for "$kind")"
  fi
  act "link $tgt -> $src"
  run ln -s "$src" "$tgt" || die "could not link $tgt"
done <<EOF
$(manifest_entries "$MACHINE")
EOF

# 2. Retire.
while IFS="$(printf '\t')" read -r kind name; do
  [ -z "$kind" ] && continue
  tgt="$(target_for "$kind" "$name")"
  if [ -e "$tgt" ] || [ -L "$tgt" ]; then
    act "retire $tgt"
    backup "$tgt" "$(subdir_for "$kind")" >/dev/null
  fi
done <<EOF
$(manifest_retired "$MACHINE")
EOF

# 3. Prune our links that are no longer in the manifest. Foreign links are left alone.
for dir in "$AGENTS_DIR" "$SKILLS_DIR"; do
  [ -d "$dir" ] || continue
  for tgt in "$dir"/* "$dir"/.[!.]*; do
    [ -L "$tgt" ] || continue
    case "$(readlink "$tgt")" in "$HARNESS_ROOT"/*) ;; *) continue;; esac
    if ! printf '%s\n' "$WANTED" | grep -qxF "$tgt"; then
      act "prune $tgt"
      run rm "$tgt" || die "could not prune $tgt"
    fi
  done
done
