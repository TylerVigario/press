#!/bin/sh
# part-notes.sh — a part press keeps whole, and a group of units, stays with its footnotes.
#
#   sh .github/part-notes.sh
#
# Run by CI on press's typst and on the oldest toolchain. typst sets the notes of all that fits a
# page first, and lays the page out again in the room they leave. A unit() that no longer fitted
# above its own note once started the next page and left the note on the one before, where nothing
# says what it is for, and a group of units that ran past its page did so on every page: typst moves
# a part with its notes only where it is a block kept whole in the page itself, and these were drawn
# in a layout() or a grid. It moves one by its first note alone, too, so a part with several once
# stayed and sent the rest on. .github/part-notes.typ sets each such part, and groups of units, at
# steps down a page past its foot, and compiling asserts the page of every note. The build must
# print no warning, which it does where typst gives up before the notes settle.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "part-notes: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

typst compile --root . --font-path fonts --ignore-system-fonts .github/part-notes.typ \
    "$tmp/out.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] ||
    { cat "$tmp/log" >&2; fail "a part leaves its footnotes on another page, or does not settle"; }
echo "part-notes: a part kept whole, and a group of units, stays with its footnotes"
