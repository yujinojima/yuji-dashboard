#!/usr/bin/env bash
# Pushes the Mac bundle from Linux ai-core to ~/.yuji-ai on the Mac, then runs install.sh mac there.
# Usage: sync-mac.sh [--force] [--diff] [--no-install]
#   --diff        show files edited on the Mac since the last sync, change nothing
#   --force       overwrite Mac-side edits
#   --no-install  copy the bundle but do not run install.sh on the Mac
# Env: MAC_SSH (default: $MAC_HOST or yujis-macbook-pro), MAC_ROOT (default .yuji-ai, relative to Mac home)
# Test seams: SYNC_LOCAL_TARGET=<dir> syncs to a local dir instead of ssh; SYNC_FAKE_UNREACHABLE=1.
. "$(cd "$(dirname "$0")" && pwd)/lib.sh"

FORCE=0; DIFF=0; INSTALL=1
for a in "$@"; do
  case "$a" in
    --force) FORCE=1 ;; --diff) DIFF=1 ;; --no-install) INSTALL=0 ;;
    *) die "unknown option: $a" ;;
  esac
done

# 0. Never push a bundle that fails validation (bad manifest, stale Tron build).
export HARNESS_ROOT
bash "$_HARNESS_LIB_DIR/check.sh" >&2 || die "check.sh failed; fix the harness before syncing"

MAC_SSH="${MAC_SSH:-${MAC_HOST:-yujis-macbook-pro}}"
if [ -n "${SYNC_LOCAL_TARGET:-}" ]; then ROOT="$SYNC_LOCAL_TARGET"; else ROOT="${MAC_ROOT:-.yuji-ai}"; fi
QROOT="$(printf '%q' "$ROOT")"

# remote <sh-command>: runs on the Mac (or locally in test mode). ROOT is available as $R.
remote() {
  if [ -n "${SYNC_LOCAL_TARGET:-}" ]; then
    sh -c "R=$QROOT; $1"
  else
    ssh -o BatchMode=yes -o ConnectTimeout=10 "$MAC_SSH" "R=$QROOT; $1"
  fi
}
rsync_dest() {
  if [ -n "${SYNC_LOCAL_TARGET:-}" ]; then printf '%s' "$ROOT.incoming/"; else printf '%s' "$MAC_SSH:$ROOT.incoming/"; fi
}

# 1. Reachability.
if [ "${SYNC_FAKE_UNREACHABLE:-0}" = 1 ]; then
  die "Mac unreachable ($MAC_SSH). Wake it / check Tailscale and Remote Login, then retry."
fi
if [ -z "${SYNC_LOCAL_TARGET:-}" ]; then
  ssh -o BatchMode=yes -o ConnectTimeout=5 "$MAC_SSH" true 2>/dev/null \
    || die "Mac unreachable ($MAC_SSH). Wake it / check Tailscale and Remote Login, then retry."
fi

# 2. Drift guard: files on the Mac that differ from what the last sync wrote.
[ "${SYNC_FAKE_DRIFT_FAIL:-0}" = 1 ] && die "could not read drift state on the Mac (ssh failed); nothing changed"
DRIFT="$(remote 'cd "$R" 2>/dev/null && [ -f .sync-manifest ] || exit 0
  shasum -a 256 -c .sync-manifest 2>/dev/null | grep -v ": OK$"
  find . -type f ! -name .sync-manifest | awk '"'"'NR == FNR { sub(/^[0-9a-f]+  /, ""); seen[$0] = 1; next } !($0 in seen) { print $0 ": NEW" }'"'"' .sync-manifest -
' )" || die "could not read drift state on the Mac (ssh failed); nothing changed"
if [ "$DIFF" -eq 1 ]; then
  if [ -n "$DRIFT" ]; then echo "Edited on the Mac since last sync:"; echo "$DRIFT"; else echo "No Mac-side edits."; fi
  exit 0
fi
if [ -n "$DRIFT" ] && [ "$FORCE" -eq 0 ]; then
  echo "Edited on the Mac since last sync (move these changes into ai-core, or re-run with --force to discard them):"
  echo "$DRIFT"
  exit 1
fi

# 3. Stage the bundle locally.
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/agents" "$STAGE/skills" "$STAGE/tron/build"
cp -Rp "$_HARNESS_LIB_DIR" "$STAGE/harness"   # -p: keep mtimes (day-manager rebuilds if cal.swift looks newer than its binary)
cp -p "$(manifest_file)" "$STAGE/harness/manifest.txt"
TRON_MAC="$HARNESS_ROOT/tron/build/tron-mac.md"
[ -f "$TRON_MAC" ] || die "missing $TRON_MAC (run harness/build-tron.sh)"
cp -p "$TRON_MAC" "$STAGE/tron/build/"
while IFS="$(printf '\t')" read -r kind name; do
  [ -z "$kind" ] && continue
  src="$(entry_source "$kind" "$name")"
  [ -e "$src" ] || die "source missing for $kind $name: $src"
  if [ "$kind" = agent ]; then cp -p "$src" "$STAGE/agents/"; else cp -Rp "$src" "$STAGE/skills/"; fi
done <<EOF
$(manifest_entries mac)
EOF
SUMS="$(mktemp)"   # outside STAGE so the list never includes itself
( cd "$STAGE" && find . -type f -print0 | LC_ALL=C sort -z | xargs -0 shasum -a 256 > "$SUMS" ) \
  && mv "$SUMS" "$STAGE/.sync-manifest" || die "could not checksum the bundle"

# 4. Upload to <root>.incoming, then swap atomically (old tree kept as .prev until the swap succeeds).
remote 'rm -rf "$R.incoming" && mkdir -p "$R.incoming"' || die "could not prepare $ROOT.incoming on the Mac"
rsync -a --delete "$STAGE/" "$(rsync_dest)" || die "upload failed; Mac copy left unchanged"
remote '
  rm -rf "$R.prev"
  if [ -d "$R" ]; then mv "$R" "$R.prev" || exit 1; fi
  if mv "$R.incoming" "$R"; then rm -rf "$R.prev"; else [ -d "$R.prev" ] && mv "$R.prev" "$R"; exit 1; fi
' || die "swap failed; previous Mac copy restored"
echo "synced bundle -> $MAC_SSH:$ROOT"

# 5. Install on the Mac.
if [ "$INSTALL" -eq 1 ]; then
  if [ -n "${SYNC_LOCAL_TARGET:-}" ]; then
    echo "skip install (local target)"
  else
    ssh -o BatchMode=yes "$MAC_SSH" "HARNESS_ROOT=\"\$HOME/$ROOT\" bash \"\$HOME/$ROOT/harness/install.sh\" mac" \
      || die "remote install failed"
  fi
fi
