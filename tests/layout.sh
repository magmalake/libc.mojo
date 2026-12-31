#!/bin/sh
# Checks that every released declaration is still defined in the module it was
# released in. A compiled package (.mojoc) refers to it there, and importing it
# from there isn't enough: with 0.1.4, which moved 12 functions, the compiler
# crashed on packages built with 0.1.3.
#
# After adding declarations: sh tests/layout.sh --add
set -eu
cd "$(dirname "$0")/.."
now=$(mktemp)
trap 'rm -f "$now"' EXIT
for f in src/libc/*.mojo; do
  sed -nE "s/^(def|comptime|struct) ([A-Za-z0-9_]+).*/$(basename "$f" .mojo) \2/p" "$f"
done | LC_ALL=C sort -u > "$now"
gone=$(LC_ALL=C comm -23 tests/layout.txt "$now")
if [ -n "$gone" ]; then
  echo "moved or removed since they were released (module, name):" >&2
  echo "$gone" >&2
  exit 1
fi
if [ "${1:-}" = --add ]; then cp "$now" tests/layout.txt; exit; fi
new=$(LC_ALL=C comm -13 tests/layout.txt "$now")
if [ -n "$new" ]; then
  echo "not in tests/layout.txt; run sh tests/layout.sh --add:" >&2
  echo "$new" >&2
  exit 1
fi
echo "layout: every declaration is where it was released"
