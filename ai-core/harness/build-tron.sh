#!/usr/bin/env bash
# Builds tron/build/tron-<machine>.md = tron/core.md + blank line + tron/profiles/<machine>.md
# Usage: build-tron.sh            write both builds
#        build-tron.sh --check    exit 1 if any committed build is stale
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

T="$HARNESS_ROOT/tron"
[ -f "$T/core.md" ] || die "missing $T/core.md"

render() { cat "$T/core.md"; echo; cat "$T/profiles/$1.md"; }

STALE=0
for m in linux mac; do
  [ -f "$T/profiles/$m.md" ] || die "missing $T/profiles/$m.md"
  out="$T/build/tron-$m.md"
  if [ "${1:-}" = "--check" ]; then
    if ! render "$m" | cmp -s - "$out"; then
      echo "FAIL: tron/build/tron-$m.md is stale (run harness/build-tron.sh)"
      STALE=1
    fi
  else
    mkdir -p "$T/build"
    render "$m" > "$out"
  fi
done
[ "$STALE" -eq 0 ]
