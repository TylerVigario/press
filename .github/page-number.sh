#!/bin/sh
# page-number.sh — footer() prints each page's number as the page's own `numbering` sets it, and
# the total of the page's own count, where the numbering starts again.
#
#   sh .github/page-number.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler. .github/page-number.typ
# holds a document for each case below, and each page's footer must print what the case says, a
# page of `-` having no footer: under brief and recipe as they are, given a numbering, and under
# neither; with one number, with a total, in words and by a function; across counts that start
# again, from 1 or not, that go on under another numbering, and whose last pages have no footer;
# and where a page prints its number twice. In a document of one count, a reference to its last
# page must print that page's number and no total.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "page-number: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# prints <case> <what a reference to its last page prints, or -> <each page's number, in order>
prints() {
    name=$1 ref=$2
    shift 2
    typst compile --root . --font-path fonts --ignore-system-fonts --input case="$name" \
        .github/page-number.typ "$tmp/$name.pdf" 2> "$tmp/err" ||
        { cat "$tmp/err" >&2; fail "$name does not compile"; }
    # typst warns, and does not stop, where a count has not settled in the passes it makes.
    [ ! -s "$tmp/err" ] || { cat "$tmp/err" >&2; fail "$name compiles with a warning"; }
    pages=$(pdfinfo "$tmp/$name.pdf" | sed -n 's/^Pages: *//p')
    [ "$pages" -eq $# ] || fail "$name has $pages pages, not $#"
    page=0
    for want in "$@"; do
        page=$((page + 1))
        pdftotext -f "$page" -l "$page" -layout "$tmp/$name.pdf" "$tmp/page.txt"
        got=$(sed -n 's/.*Edition · //p' "$tmp/page.txt" | sort -u)
        [ "${got:--}" = "$want" ] ||
            fail "$name: page $page's footer prints \"${got:--}\", not \"$want\""
    done
    got=$(sed -n 's/.*Reference: page \(.*\)\.$/\1/p' "$tmp/page.txt")
    [ "${got:--}" = "$ref" ] ||
        fail "$name: a reference to its last page prints \"${got:--}\", not \"$ref\""
}

prints brief 3 '1 / 3' '2 / 3' '3 / 3'
prints recipe 3 '1 / 3' '2 / 3' '3 / 3'
prints none - '1 / 2' '2 / 2'
prints roman ii i ii
prints roman-recipe ii i ii
prints dashes 2 '— 1 —' '— 2 —'
prints words 2 '1 of 2' '2 of 2'
prints function 'Page 2' 'Page 1 of 2' 'Page 2 of 2'
prints manual - i ii '1 of 4' '2 of 4' '3 of 4' - 'A / C' 'B / C' 'C / C'
prints restarts - '1 / 1' '1 / 3' '2 / 3' '3 / 3' '1 / 3' '2 / 3' -
prints goes-on - 'i / iv' 'ii / iv' '3 / 4' '4 / 4'
prints skips - '1 / 10' '2 / 10' '9 / 10' '10 / 10' '1 / 1'
prints from-0 - '1 / 3' '2 / 3' - '0 / 1' '1 / 1'
prints from-3 - '1 / 5' '2 / 5' '3 / 5' '4 / 5' '5 / 5' '3 / 4' '4 / 4'
prints twice - '1 / 3' '2 / 3' '3 / 3'
echo "page-number: footer() prints each page in its own numbering, of the pages in its own count"
