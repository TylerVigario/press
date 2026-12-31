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
# steps down a page past its foot, and compiling asserts the page of every note. A part that nearly
# fills a page with its notes went on leaving its last ones alone on the next page after that, where
# no page held what moved it: .github/part-notes-tall.typ sets such parts. And a callout() or a
# panel() that went on to the next page whole left its notes on the page before:
# .github/part-notes-held.typ sets each part that can break. One that stayed at a page's foot, where
# its note had no room, left the note alone on the next page: .github/part-notes-foot.typ sets those
# at the foot of a page. A part that fits but for the notes of what it holds breaks, and a sheet or
# a group in it once had too few passes left to settle, or found no rows of its own and stopped the
# build: .github/part-notes-alone.typ sets one such part in each document it is built as. The builds
# must print no warning, which typst does where it gives up before the notes settle.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "part-notes: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# built <document> [half] [case]: it compiles, with no warning.
built() {
    out=$tmp/$1${2:-}${3:-}
    typst compile --root . --font-path fonts --ignore-system-fonts ${2:+--input "half=$2"} \
        ${3:+--input "case=$3"} ".github/$1.typ" "$out.pdf" 2> "$out.log" && [ ! -s "$out.log" ] ||
        { cat "$out.log" >&2; return 1; }
}
# Two at a time: each takes typst several GB.
rc=0
built part-notes 0 &
half=$!
built part-notes 1 || rc=1
wait "$half" || rc=1
built part-notes-tall &
tall=$!
built part-notes-held || rc=1
wait "$tall" || rc=1
built part-notes-foot 0 &
half=$!
built part-notes-foot 1 || rc=1
wait "$half" || rc=1
cases=$(typst eval --root . --font-path fonts --ignore-system-fonts \
    --in .github/part-notes-alone.typ 'query(<cases>).first().value')
# These are small, so four at a time.
case=0
while [ "$case" -lt "$cases" ]; do
    of=$((case + 4))
    [ "$of" -le "$cases" ] || of=$cases
    from=$case
    while [ "$case" -lt "$of" ]; do
        { built part-notes-alone "" "$case" && : > "$tmp/$case.ok"; } &
        case=$((case + 1))
    done
    wait
    while [ "$from" -lt "$of" ]; do
        [ -e "$tmp/$from.ok" ] || { echo "part-notes: case $from of part-notes-alone" >&2; rc=1; }
        from=$((from + 1))
    done
done
[ "$rc" -eq 0 ] || fail "a part leaves its footnotes on another page, or does not settle"
echo "part-notes: a part kept whole, and a group of units, stays with its footnotes"
