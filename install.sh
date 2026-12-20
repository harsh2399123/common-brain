#!/bin/sh
# common-brain one-line installer (macOS and Linux):
#
#   curl -fsSL https://raw.githubusercontent.com/harsh2399123/common-brain/main/install.sh | sh
#
# It puts brain.py in ~/.local/share/common-brain, links the `common-brain` command into ~/.local/bin,
# creates your brain at ~/common-brain and adds the hooks to Claude Code and Codex (whichever you have).
# Your existing settings are backed up first. Run it again any time to update: the program is replaced,
# your settings and notes never are.
# From a clone: sh install.sh --local
set -eu

RAW="${COMMON_BRAIN_RAW:-https://raw.githubusercontent.com/harsh2399123/common-brain/main}"
DEST="${COMMON_BRAIN_HOME:-$HOME/.local/share/common-brain}"
BIN="${COMMON_BRAIN_BIN:-$HOME/.local/bin}"

say() { printf '%s\n' "$*"; }
fail() { say "common-brain: $*" >&2; exit 1; }

command -v python3 >/dev/null 2>&1 || fail "needs python3 (3.10 or newer)"
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)' || fail "python3 is older than 3.10"

mkdir -p "$DEST" "$BIN"
if [ "${1:-}" = "--local" ]; then
  src="$(cd "$(dirname "$0")" && pwd)/brain.py"
  [ -f "$src" ] || fail "--local: no brain.py next to install.sh"
  cp "$src" "$DEST/brain.py.tmp"
else
  command -v curl >/dev/null 2>&1 || fail "needs curl"
  curl -fsSL "$RAW/brain.py" -o "$DEST/brain.py.tmp" || fail "download failed: $RAW/brain.py"
fi
python3 -c 'import ast, sys; ast.parse(open(sys.argv[1]).read())' "$DEST/brain.py.tmp" || fail "downloaded file is not valid Python"
mv "$DEST/brain.py.tmp" "$DEST/brain.py"
chmod +x "$DEST/brain.py"
ln -sf "$DEST/brain.py" "$BIN/common-brain"
say "installed $DEST/brain.py (command: common-brain)"

python3 "$DEST/brain.py" setup

case ":$PATH:" in
  *":$BIN:"*) ;;
  *) say ""; say "tip: add $BIN to your PATH to use the short command:  export PATH=\"$BIN:\$PATH\"" ;;
esac
