#!/bin/sh
# sheet-notes.sh — a sheet's row stays with its footnotes.
#
#   sh .github/sheet-notes.sh
#
# Run by CI on press's typst and on the oldest toolchain. typst sets the notes of all that fits a
# page first, and lays the page out again in the room they leave. The rows of a sheet that no
# longer fitted once started the next page and left their notes on the one before, or a note that
# did not fit went on without its row. .github/sheet-notes.typ sets every kind of sheet at steps
# down a page past its foot, and compiling asserts the page of every note, and that every row is
# drawn once, above the notes. A sheet in columns once reckoned its pages without its notes, and
# went on to another page while one had room, so compiling asserts that none has. One in text
# smaller than the page's, as in a unit, once took a page's only note to be as small, and left the
# page to the note alone. The build must print no warning, which it does where typst gives up
# before the rows settle. A line that names its row is drawn where typst draws it in a sheet it
# breaks itself. A sheet short enough to go on to the next page whole did so without its note in
# what typst breaks across pages, a list or a table's cell or a panel, or left the list item's
# number or the title over it alone: .github/sheet-notes-short.typ sets those down a page.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "sheet-notes: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

build() { # build <document> <part> <file>: that part of the document, which prints nothing
    typst compile --root . --font-path fonts --ignore-system-fonts --input part="$2" \
        ".github/$1.typ" "$3" 2> "$tmp/$1-$2.log" && [ ! -s "$tmp/$1-$2.log" ]
}

rc=0
together() { # together <document> <part>...: those parts of it, built side by side
    document=$1
    shift
    for part in "$@"; do
        { build "$document" "$part" "$tmp/$document-$part.pdf" &&
            : > "$tmp/$document-$part.ok"; } &
    done
    wait
    for part in "$@"; do
        [ -e "$tmp/$document-$part.ok" ] || { cat "$tmp/$document-$part.log" >&2; rc=1; }
    done
}

# Each third of the sheets, and those of one note each; then the short ones, four parts at a time.
together sheet-notes 0 1 2 one
part=0
while [ "$part" -lt 24 ]; do
    together sheet-notes-short "$part" $((part + 1)) $((part + 2)) $((part + 3))
    part=$((part + 4))
done
[ "$rc" -eq 0 ] || fail "a sheet's row is not with its footnotes, or the sheet does not settle"

# How many times each page draws each line, by its colour: under row 10, down the sheet, and
# beside rows 3 to 11.
build sheet-notes lines "$tmp/lines-{p}.svg" ||
    { cat "$tmp/sheet-notes-lines.log" >&2
      fail "a sheet whose lines name their rows does not build"; }
drawn=$(for page in "$tmp"/lines-*.svg; do
    for colour in fe0001 00fe01 0100fe; do grep -o "stroke=\"#$colour\"" "$page" | wc -l; done
done | tr -d ' ' | tr '\n' ' ')
[ "$drawn" = "0 1 1 1 1 1 0 1 0 " ] ||
    fail "a sheet's lines are not drawn by the rows they name: $drawn"
echo "sheet-notes: a sheet's row stays with its footnotes"
