#!/bin/sh
# Builds bin/kandroid (and bin/kandroid.exe for Windows) with the KingCobra compiler (kcs 2.10.2 or later).
set -e
cd "$(dirname "$0")"
KCS="${KCS:-$(command -v kcs || true)}"
[ -x "$KCS" ] || { echo "kcs not found: put it on PATH or set KCS=/path/to/kcs" >&2; exit 1; }
mkdir -p bin
"$KCS" src/main.kc -I src -O2 -o bin/kandroid
echo "built bin/kandroid"
"$KCS" src/main.kc -I src -O2 --target=windows -o bin/kandroid.exe
echo "built bin/kandroid.exe"
