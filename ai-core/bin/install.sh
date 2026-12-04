#!/usr/bin/env bash
# Install the one-terminal ops commands and their systemd user units.
#
#   ai-core/bin/install.sh [--prefix <dir>] [--systemd-dir <dir>]
#
# Idempotent: safe to re-run after every change. Refuses to replace anything in
# the prefix that is not already a symlink into ai-core/bin, so a real file
# sharing one of our names is never silently eaten.
# Resolve through the symlink: these run from ~/.local/bin, where lib.sh does
# not exist. "$0" is the link; readlink -f gives the real file.
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
. "$HERE/lib.sh"

ROOT="$(yuji_root)"
PREFIX="$HOME/.local/bin"
SYSTEMD_DIR="$HOME/.config/systemd/user"

while [ $# -gt 0 ]; do
  case "$1" in
    --prefix)      PREFIX="$2"; shift 2 ;;
    --systemd-dir) SYSTEMD_DIR="$2"; shift 2 ;;
    -h|--help)     sed -n '2,9p' "$0" >&2; exit 0 ;;
    *)             echo "install.sh: unknown option '$1'" >&2; exit 2 ;;
  esac
done

# name:target — tron-up is an alias for yuji-up, which is why this is a list of
# pairs rather than a list of files.
LINKS="
tron:tron
mac-mount:mac-mount
tron-dispatch:tron-dispatch
tron-status:tron-status
tron-mirror-decisions:tron-mirror-decisions
tron-decide:tron-decide
yuji-session:yuji-session
yuji-attach:yuji-attach
yuji-up:yuji-up
tron-up:yuji-up
"

mkdir -p "$PREFIX" "$SYSTEMD_DIR" || exit 1

# Check every destination before writing any of them: a refusal halfway through
# would leave a half-installed prefix.
for pair in $LINKS; do
  name="${pair%%:*}"
  dest="$PREFIX/$name"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    echo "install.sh: $dest exists and is not a symlink — refusing to replace it." >&2
    echo "  Move it aside and re-run." >&2
    exit 1
  fi
done

for pair in $LINKS; do
  name="${pair%%:*}"; target="${pair##*:}"
  src="$HERE/$target"
  [ -x "$src" ] || { echo "install.sh: missing or not executable: $src" >&2; exit 1; }
  ln -sfn "$src" "$PREFIX/$name" || exit 1
done

write_if_changed() { # path, content on stdin
  local path="$1" tmp
  tmp="$(mktemp)"
  cat > "$tmp"
  if [ -f "$path" ] && cmp -s "$tmp" "$path"; then rm -f "$tmp"; return 0; fi
  mv "$tmp" "$path"
}

write_if_changed "$SYSTEMD_DIR/yuji-tmux.service" <<EOF
[Unit]
Description=Yuji one-terminal tmux session (tron + floor)
Documentation=file://$ROOT/ai-core/docs/specs/2026-12-04-one-terminal-ops-design.md
After=network-online.target

[Service]
Type=forking
Environment=PATH=%h/.local/bin:/usr/local/bin:/usr/bin:/bin:/usr/local/sbin:/usr/sbin:/sbin
ExecStart=$ROOT/ai-core/bin/yuji-session ensure
ExecStop=$ROOT/ai-core/bin/yuji-session kill
RemainAfterExit=yes

[Install]
WantedBy=default.target
EOF

write_if_changed "$SYSTEMD_DIR/yuji-mirror.service" <<EOF
[Unit]
Description=Mirror claude-mem decisions into the Obsidian vault
Documentation=file://$ROOT/ai-core/docs/specs/2026-12-04-one-terminal-ops-design.md

[Service]
Type=oneshot
ExecStart=$ROOT/ai-core/bin/tron-mirror-decisions
EOF

write_if_changed "$SYSTEMD_DIR/yuji-mirror.timer" <<EOF
[Unit]
Description=Hourly decision mirror

[Timer]
OnCalendar=hourly
Persistent=true

[Install]
WantedBy=timers.target
EOF

echo "installed: $(printf '%s' "$LINKS" | grep -c .) commands -> $PREFIX"
echo "units:     yuji-tmux.service, yuji-mirror.service, yuji-mirror.timer -> $SYSTEMD_DIR"
