#!/bin/sh
# units-notes.sh — each footnote of a group of units prints once, in a list or a grid too.
#
#   sh .github/units-notes.sh
#
# Run by CI on press's typst and on the oldest toolchain. typst lays a page out again as it finds
# the notes on it, and gives what stands in a list or a grid less room each time. A group of units
# once filled its columns by that room, each time another way. typst knows a note by where its unit
# stands, so the notes of each way it had tried stayed on the page, over no number, and the PDF,
# which ties each note to its number, was not written: "internal error: parent group".
# .github/units-notes.typ sets such groups in each kind of place, and a page is to hold as many
# units as fit it. The build must print no warning, which it does where typst gives up before they
# settle. The notes are counted in a PDF without tags, which typst writes either way.
#
# In a unit() a group once measured its notes at the unit's text size and width, where typst prints
# them at the page's, and left pages all but empty, with notes on the page before their numbers.
# In a cell it once did not count a head or a foot that typst repeats on each page, and anywhere
# its first column took all it could, and its notes left the next one nearly empty. Where a unit is
# taller than a column, it once left to typst where that starts and what goes under it, and typst
# set the note of either on another page than its number. And a unit whose tenth note made it a line
# taller on typst's second pass, since the first sets every number one digit wide, was once taken to
# fit no page, and its group did not settle.
# .github/units-notes-alone.typ sets one group in each document it is built as, and asserts the page
# of every note, how many pages the group takes, and that each page's columns hold as many units.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "units-notes: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# built <flag>... <document>: its groups as a PDF, with no warning.
built() {
    typst compile --root . --font-path fonts --ignore-system-fonts "$@" \
        "$tmp/out.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] || {
        cat "$tmp/log" >&2
        fail "a group with footnotes does not build, does not settle, or leaves a page part empty"
    }
}
built --no-pdf-tags .github/units-notes.typ
pdftotext -raw "$tmp/out.pdf" "$tmp/out.txt"
grep -o 'Note [0-9]*x[0-9]*' "$tmp/out.txt" | sort > "$tmp/printed" || :
notes=$(typst eval --root . --font-path fonts --ignore-system-fonts --in .github/units-notes.typ \
    'query(<notes>).first().value')
again=$(uniq -d "$tmp/printed" | wc -l)
[ "$again" -eq 0 ] || fail "$again footnotes print more than once"
[ "$(wc -l < "$tmp/printed")" -eq "$notes" ] || fail "not all of the $notes footnotes print"
built .github/units-notes.typ

cases=$(typst eval --root . --font-path fonts --ignore-system-fonts \
    --in .github/units-notes-alone.typ 'query(<cases>).first().value')
case=0
while [ "$case" -lt "$cases" ]; do
    built --input "case=$case" .github/units-notes-alone.typ
    case=$((case + 1))
done
echo "units-notes: each footnote of a group of units prints once, on its unit's page, in a part too"
