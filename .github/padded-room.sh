#!/bin/sh
# padded-room.sh — a group of units, and a sheet in columns, fill the pages they are on by the room
# there is for them: in a block with padding, in a table that repeats a head or a foot on each page,
# and under words with a footnote.
#
#   sh .github/padded-room.sh
#
# Run by CI on press's typst and on the oldest toolchain. Both reckon what is left of their page by
# where they start on it and by the height typst gives them, which in a panel, or any block with
# padding, is the page's less what is above them and below. What is above was once taken off twice:
# a page was left with room for a unit or a row, which went to the next page alone. A head or a foot
# that a table repeats, and the notes of the words above, are not in that height at all: a part that
# took the page for a whole one shared out rows as its last page's that were not, and left that page
# all but empty. .github/padded-room.typ sets parts in each, and compiling asserts that each unit
# and row stands where it does alone on a page as much shorter, and that the last page's columns are
# level. The build must print no warning, which it does where typst gives up before a part's places
# settle.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "padded-room: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# The parts with footnotes, or under one, are a document of their own.
sets() {
    typst compile --root . --font-path fonts --ignore-system-fonts "$@" \
        .github/padded-room.typ "$out.pdf" 2> "$out.log" && [ ! -s "$out.log" ]
}
(out=$tmp/plain; sets) & plain=$!
(out=$tmp/notes; sets --input notes=yes) & notes=$!
rc=0
wait "$plain" || rc=1
wait "$notes" || rc=1
[ "$rc" = 0 ] || {
    cat "$tmp/plain.log" "$tmp/notes.log" >&2
    fail "a part fills its pages otherwise than by the room they have for it, or does not settle"
}
echo "padded-room: a part fills its pages by the room they have for it"
