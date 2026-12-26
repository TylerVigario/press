#!/bin/sh
# letter-number.sh — a letter's pages are numbered as its `numbering` says, each letter's from its
# own first page to its own last.
#
#   sh .github/letter-number.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler. .github/letter-number.typ
# holds a document for each case below, and the header of each page must end with what the case
# says, a page of `-` having no header: a letter as it is; given words after the number, as
# Hungarian writes them, and on both sides of it; with a total, in words and by a function; with a
# footer, which prints the same number; followed by an enclosure that counts its own pages; two
# letters in one document; and the parts under no template. Page one is its letterhead's. A
# reference to a page must print what the case says of it, with no word of letter's own. No page
# prints its number at its foot but in a footer the document gives.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "letter-number: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# prints <case> <what a reference to its last page prints, or -> <each page's header, in order>
prints() {
    name=$1 ref=$2
    shift 2
    typst compile --root . --font-path fonts --ignore-system-fonts --input case="$name" \
        .github/letter-number.typ "$tmp/$name.pdf" 2> "$tmp/err" ||
        { cat "$tmp/err" >&2; fail "$name does not compile"; }
    # typst warns, and does not stop, where a count has not settled in the passes it makes.
    [ ! -s "$tmp/err" ] || { cat "$tmp/err" >&2; fail "$name compiles with a warning"; }
    pages=$(pdfinfo "$tmp/$name.pdf" | sed -n 's/^Pages: *//p')
    [ "$pages" -eq $# ] || fail "$name has $pages pages, not $#"
    page=0
    for want in "$@"; do
        page=$((page + 1))
        # pdftotext closes up "2 / 3" at some sizes, so a slash is read with a space on each side.
        pdftotext -f "$page" -l "$page" -layout "$tmp/$name.pdf" - | tr -d '\f' \
            | sed 's# */ *# / #g; s/  */ /g; s/^ //; s/ $//; /^$/d' > "$tmp/page.txt"
        got=$(sed -n '1s/^press [12] May 2026 //p' "$tmp/page.txt")
        [ "${got:--}" = "$want" ] ||
            fail "$name: page $page's header prints \"${got:--}\", not \"$want\""
        foot=$(sed -n '$p' "$tmp/page.txt")
        case $name:$foot in
            footed:"Probe Edition · $page of 3") ;;
            footed:*) fail "$name: page $page's footer prints \"$foot\"" ;;
            *:Body. | *:Reference:*) ;;
            *) fail "$name: page $page ends with \"$foot\", which the document does not hold" ;;
        esac
    done
    got=$(sed -n 's/^Reference: page \(.*\)\.$/\1/p' "$tmp/page.txt")
    [ "${got:--}" = "$ref" ] ||
        fail "$name: a reference to its last page prints \"${got:--}\", not \"$ref\""
}

prints as-is 3 - 'Page 2' 'Page 3'
prints after '3. oldal' - '2. oldal' '3. oldal'
prints around '<3>' - '<2>' '<3>'
prints words 3 - '2 of 3' '3 of 3'
prints roman iii - ii iii
prints function 'Page 3' - 'Page 2 of 3' 'Page 3 of 3'
prints total 3 - '2 / 3' '3 / 3'
prints footed 3 - '2 of 3' '3 of 3'
prints enclosure - - '2 of 3' '3 of 3' - -
prints letters - - '2 of 3' '3 of 3' - '2 of 2'
prints unnumbered - - '2 / 3' '3 / 3'
prints no-letterhead - - '2 of 3' '3 of 3'
echo "letter-number: each letter's pages are numbered in its own numbering, from its letterhead"
