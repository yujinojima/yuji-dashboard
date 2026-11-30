#!/usr/bin/env bash
# Validates the harness manifest and the files it points at.
# Exit 0 when clean; exit 1 with one "FAIL: ..." line per problem.
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

FAILS=0
fail() { echo "FAIL: $*"; FAILS=$((FAILS + 1)); }

LINES="$(_manifest_lines)" || exit 1

# 1. Syntax: kinds and targets.
while read -r kind a b c; do
  [ -z "$kind" ] && continue
  case "$kind" in
    agent|skill) targets="$b" ;;
    retire) targets="$c"; case "$a" in agent|skill) ;; *) fail "retire line has bad kind '$a'";; esac ;;
    *) fail "unknown kind '$kind'"; continue ;;
  esac
  [ -z "$targets" ] && fail "$kind $a: no targets"
  for t in $(echo "$targets" | tr ',' ' '); do
    case "$t" in linux|mac) ;; *) fail "bad target '$t'";; esac
  done
done <<EOF
$LINES
EOF

# 2. Every agent/skill resolves and has matching frontmatter.
while read -r kind name targets; do
  case "$kind" in agent|skill) ;; *) continue;; esac
  if [ "$kind" = agent ]; then
    rel="agents/$name.md"; file="$HARNESS_ROOT/$rel"
  else
    rel="skills/$name/SKILL.md"; file="$HARNESS_ROOT/$rel"
  fi
  if [ ! -f "$file" ]; then fail "$kind $name: missing $rel"; continue; fi
  fm_name="$(frontmatter_field "$file" name)"
  [ "$fm_name" = "$name" ] || fail "$kind $name: frontmatter name is '$fm_name'"
  [ -n "$(frontmatter_field "$file" description)" ] || fail "$kind $name: empty description"
done <<EOF
$LINES
EOF

# 3. ~/.claude/skills/<x> references inside a skill must be installed on every machine the skill targets.
while read -r kind name targets; do
  [ "$kind" = skill ] || continue
  dir="$HARNESS_ROOT/skills/$name"
  [ -d "$dir" ] || continue
  refs="$(grep -rhoE '~/\.claude/skills/[A-Za-z0-9_-]+' "$dir" 2>/dev/null | sed 's#.*/##' | sort -u)"
  for ref in $refs; do
    for m in $(echo "$targets" | tr ',' ' '); do
      manifest_entries "$m" | grep -qx "skill	$ref" \
        || fail "skill $name references ~/.claude/skills/$ref (not installed on $m)"
    done
  done
done <<EOF
$LINES
EOF

# 4. Built Tron prompts are fresh (active once tron/core.md exists).
if [ -f "$HARNESS_ROOT/tron/core.md" ] && [ -f "$_HARNESS_LIB_DIR/build-tron.sh" ]; then
  bash "$_HARNESS_LIB_DIR/build-tron.sh" --check || FAILS=$((FAILS + 1))
fi

[ "$FAILS" -eq 0 ]
