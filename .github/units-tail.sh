#!/bin/sh
# units-tail.sh — under "stacks", the units after one taller than a column are split between the
# columns left from where typst ends that one, not from where its height in one piece would.
#
#   sh .github/units-tail.sh
#
# Run by CI on press's typst and on the oldest toolchain. Broken across columns, a unit takes its
# padding again in each piece, and a line that does not fit at a column's end leaves its room
# empty. units() once placed the units after it by its height unbroken, so a group could run on to
# a page it did not need, or leave its last page's columns far from level. .github/units-tail.typ
# sets a run of such groups, and compiling asserts that the units after each tall one are where
# they are best, of every way to split them. The build must print no warning, which it does where
# typst gives up before a group's places settle.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "units-tail: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

typst compile --root . --font-path fonts --ignore-system-fonts .github/units-tail.typ \
    "$tmp/out.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] ||
    { cat "$tmp/log" >&2; fail "the units after one taller than a column are out of place"; }
echo "units-tail: units after one taller than a column are split from where typst ends it"
