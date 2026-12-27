#!/bin/sh
# padded-room.sh — a group of units, and a sheet in columns, fill the page they are on in a block
# with padding as they do outside one.
#
#   sh .github/padded-room.sh
#
# Run by CI on press's typst and on the oldest toolchain. Both reckon what is left of their page by
# where they start on it and by the height typst gives them, which in a panel, or any block with
# padding, is the page's less what is above them and below. What is above was once taken off twice:
# a page was left with room for a unit or a row, which went to the next page alone.
# .github/padded-room.typ sets parts in blocks padded in several ways, and compiling asserts that
# each unit and row stands where it does with no padding on a page as much shorter. The build must
# print no warning, which it does where typst gives up before a part's places settle.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "padded-room: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

typst compile --root . --font-path fonts --ignore-system-fonts .github/padded-room.typ \
    "$tmp/out.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] || {
    cat "$tmp/log" >&2
    fail "a part in a padded block fills its page otherwise than outside one, or does not settle"
}
echo "padded-room: a part in a padded block fills its page as it does outside one"
