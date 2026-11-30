# Shared helpers for the AI harness. Source this file; bash 3.2 compatible.
# HARNESS_ROOT = directory holding agents/, skills/, tron/, manifest.txt.
# Default: the parent of this harness/ directory (i.e. ai-core/ or ~/.yuji-ai/).

_HARNESS_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${HARNESS_ROOT:=$(cd "$_HARNESS_LIB_DIR/.." && pwd)}"

# The manifest lives at $HARNESS_ROOT/manifest.txt when present (fixtures),
# otherwise next to this lib (the real ai-core/harness/manifest.txt).
manifest_file() {
  if [ -f "$HARNESS_ROOT/manifest.txt" ]; then
    printf '%s' "$HARNESS_ROOT/manifest.txt"
  else
    printf '%s' "$HARNESS_ROOT/harness/manifest.txt"
  fi
}

die() { echo "ERROR: $*" >&2; exit 1; }

# Prints manifest lines with comments and blank lines removed, whitespace normalised.
_manifest_lines() {
  local f; f="$(manifest_file)"
  [ -f "$f" ] || die "manifest not found: $f"
  sed -e 's/#.*$//' "$f" | awk 'NF { $1=$1; print }'
}

# manifest_entries <machine>: "kind<TAB>name" for agent/skill entries targeting <machine>.
manifest_entries() {
  _manifest_lines | awk -v m="$1" '
    ($1 == "agent" || $1 == "skill") {
      n = split($3, t, ","); for (i = 1; i <= n; i++) if (t[i] == m) { print $1 "\t" $2; break }
    }'
}

# manifest_retired <machine>: "kind<TAB>name" for retire lines targeting <machine>.
manifest_retired() {
  _manifest_lines | awk -v m="$1" '
    $1 == "retire" {
      n = split($4, t, ","); for (i = 1; i <= n; i++) if (t[i] == m) { print $2 "\t" $3; break }
    }'
}

# entry_source <kind> <name>: absolute path of the entry's source.
entry_source() {
  case "$1" in
    agent) printf '%s' "$HARNESS_ROOT/agents/$2.md" ;;
    skill) printf '%s' "$HARNESS_ROOT/skills/$2" ;;
    *) die "unknown kind: $1" ;;
  esac
}

# frontmatter_field <file> <field>: value of a top-level YAML frontmatter field.
frontmatter_field() {
  awk -v k="$2" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    NR > 1 { i = index($0, ":"); if (i && substr($0, 1, i - 1) == k) {
      v = substr($0, i + 1); sub(/^[ \t]+/, "", v); sub(/[ \t]+$/, "", v); print v; exit } }
  ' "$1"
}
