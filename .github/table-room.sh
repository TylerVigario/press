#!/bin/sh
# table-room.sh — a part press keeps whole breaks where a table's repeated head or foot leaves it less
# than its height, and not only where it is taller than the page.
#
#   sh .github/table-room.sh
#
# Run by CI on press's typst and on the oldest toolchain. typst gives a part in a table's cell the
# height of the page, and not of what is between the head and the foot the table repeats there, so a
# part that fit the one and not the other was kept whole: its page's table went on to the next, and
# there the part ran over the foot or off the page, with all after it in a pile below. One that
# holds a footnote was moved on to the table's next page without it, or stayed whole where no page
# there has room for both. A part in one that breaks, as each unit of a grid's row is, found that
# out for itself, a pass or two later than typst has.
# A part in another that fits a page, but not under the other's title, was kept whole all the
# same: the title was left alone at the foot of a page, or the table left pages empty. So was one
# in a part that always breaks, as a callout does, and the first unit of a group in columns, with
# a page to each title over it, and that of a group whose later unit has a footnote, under one
# title or two. And one that
# broke only where the note of what follows it took room on its page left that note there, over no
# number.
# .github/table-room.typ sets each such part in each way there is to hold it, one part to a document,
# at each length from one that fits to one taller than the page, and compiling asserts where each
# line stands. The build must print no warning, which it does where typst gives up before a part's
# places settle.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "table-room: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

doc=.github/table-room.typ
# named <input>…: the parts $doc sets with those inputs, none of them set here.
named() {
    typst eval --root . --font-path fonts --ignore-system-fonts --input only=- "$@" --in "$doc" \
        'query(<parts>).first().value.join(" ")' | tr -d '"'
}
parts=$(named)
[ -n "$parts" ] || fail "$doc names no part"
noted=$(named --input note=yes --input hold=foot)
[ -n "$noted" ] || fail "$doc names no part with a note"
followed=$(named --input note=next --input hold=head)
[ -n "$followed" ] || fail "$doc names no part with a note after it"
titled=$(named --input hold=page)
[ -n "$titled" ] || fail "$doc names no part in another"

# sets <part> <hold> [<input>]: the part in what holds it, leaving a file where it is not right.
sets() {
    out=$tmp/$1-$2${3:+-$3}
    typst compile --root . --font-path fonts --ignore-system-fonts --input "only=$1" \
        --input "hold=$2" ${3:+--input "$3"} "$doc" "$out.pdf" 2> "$out.log" \
        && [ ! -s "$out.log" ] || : > "$out.wrong"
}
for part in $parts; do
    for hold in head foot both columns; do sets "$part" "$hold" & done
    wait
done
for part in $titled; do
    for hold in page list bare; do sets "$part" "$hold" & done
    wait
done
for part in $followed; do
    for hold in head foot list bare; do sets "$part" "$hold" note=next & done
    wait
done
for part in $noted; do
    for hold in head foot both page; do sets "$part" "$hold" note=yes & done
    wait
done
# Each length alone: with another beside it, typst settles both.
for length in 54 56; do sets units-list brief "at=$length" & done
for length in 42 48; do sets units-grid brief "at=$length" & done
sets nested brief at=52 &
wait
rc=0
for wrong in "$tmp"/*.wrong; do
    [ -e "$wrong" ] || continue
    rc=1
    name=$(basename "$wrong" .wrong)
    echo "$name:" >&2
    cat "$tmp/$name.log" >&2
done
[ "$rc" = 0 ] || fail "a part does not keep to the room a table leaves it, or its note to its page"
echo "table-room: a part keeps to the room a table's head and foot leave it, and its note with it"
