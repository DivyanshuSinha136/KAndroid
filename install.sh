#!/bin/sh
# Installs KAndroid: builds the tool with kcs, copies it with the NDK and templates, and links `kandroid` into a bin directory.
#   sh install.sh                      -> ~/.kandroid/sdk  (link in ~/.local/bin)
#   PREFIX=/opt/kandroid sh install.sh -> /opt/kandroid    (link in /usr/local/bin if writable)
#   sh install.sh --uninstall
set -e
cd "$(dirname "$0")"
PREFIX="${PREFIX:-$HOME/.kandroid/sdk}"
BINDIR="${BINDIR:-$HOME/.local/bin}"
if [ "$1" = "--uninstall" ]; then rm -rf "$PREFIX"; rm -f "$BINDIR/kandroid"; echo "removed $PREFIX"; exit 0; fi
KCS="${KCS:-$(command -v kcs || true)}"
[ -n "$KCS" ] && [ -x "$KCS" ] || { echo "kcs not found: install the KingCobra compiler (2.10.2+) or set KCS=/path/to/kcs" >&2; exit 1; }
"$KCS" build --release
mkdir -p "$PREFIX/bin" "$BINDIR"
cp build/release/kandroid "$PREFIX/bin/kandroid"
rm -rf "$PREFIX/ndk" "$PREFIX/templates"
cp -R ndk templates "$PREFIX/"
cp LICENSE README.md "$PREFIX/"
ln -sf "$PREFIX/bin/kandroid" "$BINDIR/kandroid"
echo "installed kandroid to $PREFIX"
case ":$PATH:" in *":$BINDIR:"*) ;; *) echo "add $BINDIR to PATH:  export PATH=\"$BINDIR:\$PATH\"" ;; esac
echo "try:  kandroid doctor"
