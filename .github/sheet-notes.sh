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
# breaks itself.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "sheet-notes: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

build() { # build <part> <file>: that part of sheet-notes.typ, which prints nothing
    typst compile --root . --font-path fonts --ignore-system-fonts --input part="$1" \
        .github/sheet-notes.typ "$2" 2> "$tmp/$1.log" && [ ! -s "$tmp/$1.log" ]
}

# Side by side: each third of the sheets, and those of one note each.
for part in 0 1 2 one; do
    { build "$part" "$tmp/$part.pdf" && : > "$tmp/$part.ok"; } &
done
wait
for part in 0 1 2 one; do
    [ -e "$tmp/$part.ok" ] ||
        { cat "$tmp/$part.log" >&2
          fail "a sheet's row is not with its footnotes, or the sheet does not settle"; }
done

# How many times each page draws each line, by its colour: under row 10, down the sheet, and
# beside rows 3 to 11.
build lines "$tmp/lines-{p}.svg" ||
    { cat "$tmp/lines.log" >&2; fail "a sheet whose lines name their rows does not build"; }
drawn=$(for page in "$tmp"/lines-*.svg; do
    for colour in fe0001 00fe01 0100fe; do grep -o "stroke=\"#$colour\"" "$page" | wc -l; done
done | tr -d ' ' | tr '\n' ' ')
[ "$drawn" = "0 1 1 1 1 1 0 1 0 " ] ||
    fail "a sheet's lines are not drawn by the rows they name: $drawn"
echo "sheet-notes: a sheet's row stays with its footnotes"
