#!/bin/sh
# list-number.sh — a list item's number stands level with the part first in it, on every page.
#
#   sh .github/list-number.sh
#
# Run by CI on press's typst and on the oldest toolchain. typst sets an item's number level with the
# item's first line. What sends a part on to the next page to keep its footnote comes before the
# part, and has no line of its own, so the number once stood at the item's top, 5 to 18pt above the
# part's first words. .github/list-number.typ sets each such part first in an item, down a page, and
# compiling asserts that its number stands where it does at the top of a page. The build must print
# no warning.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "list-number: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

typst compile --root . --font-path fonts --ignore-system-fonts .github/list-number.typ \
    "$tmp/out.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] ||
    { cat "$tmp/log" >&2; fail "an item's number is not level with the part first in it"; }
echo "list-number: a list item's number stands level with the part first in it on every page"
