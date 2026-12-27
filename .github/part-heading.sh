#!/bin/sh
# part-heading.sh — a heading stays with the part it is right before, where that holds a footnote.
#
#   sh .github/part-heading.sh
#
# Run by CI on press's typst and on the oldest toolchain. A part press keeps whole goes to the next
# page with its first footnote, where the part fits under what is above it and the note does not.
# typst once moved it alone, and left a heading right before it at the foot of the page, over
# nothing. .github/part-heading.typ sets each such part under a heading, at small steps down a page
# past its foot, and compiling asserts that the heading, the part and its note are on one page. It
# sets one taller than its page at the end of a list too, which stopped the build when it was held
# to what is before it. The build must print no warning, which it does where typst gives up before
# they settle.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "part-heading: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

typst compile --root . --font-path fonts --ignore-system-fonts .github/part-heading.typ \
    "$tmp/out.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] ||
    { cat "$tmp/log" >&2; fail "a heading is left on another page than its part"; }
echo "part-heading: a heading stays with the part it is right before"
