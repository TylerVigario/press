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
set -eu
cd "$(dirname "$0")/.."

fail() { echo "units-notes: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# built <flag>...: the groups as a PDF, with no warning.
built() {
    typst compile --root . --font-path fonts --ignore-system-fonts "$@" .github/units-notes.typ \
        "$tmp/out.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] || {
        cat "$tmp/log" >&2
        fail "a group with footnotes does not build, does not settle, or leaves a page part empty"
    }
}
built --no-pdf-tags
pdftotext -raw "$tmp/out.pdf" "$tmp/out.txt"
grep -o 'Note [0-9]*x[0-9]*' "$tmp/out.txt" | sort > "$tmp/printed" || :
notes=$(typst eval --root . --font-path fonts --ignore-system-fonts --in .github/units-notes.typ \
    'query(<notes>).first().value')
again=$(uniq -d "$tmp/printed" | wc -l)
[ "$again" -eq 0 ] || fail "$again footnotes print more than once"
[ "$(wc -l < "$tmp/printed")" -eq "$notes" ] || fail "not all of the $notes footnotes print"
built
echo "units-notes: each footnote of a group of units prints once, in a list or a grid too"
