#!/bin/sh
# running-head.sh — running-head() names the section each page opens in, with its meta beside it:
# the section that starts at the page's top, or else the last to start before the page.
#
#   sh .github/running-head.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python.
# .github/running-head.typ holds a document for each case below, and the head of each page, all
# that prints above its body, must be what the case says, `-` for a page with nothing there: under
# brief, a page its title is on, one a section runs on to, one where another starts partway down,
# and the depth layer's; with no title; before the first section; and under no template, with
# sections drawn by the document's own rule. brief must make room for the head on each of press's
# pages: its ink stays 0.5in from the paper's edge, and clear of a calibration's band of 1in.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "running-head: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}

# build <case> <preset> <calibration>: the document, at $tmp/doc.pdf
build() {
    typst compile --root . --font-path fonts --ignore-system-fonts --input case="$1" \
        --input preset="$2" --input calibration="$3" .github/running-head.typ "$tmp/doc.pdf" \
        2> "$tmp/err" || { cat "$tmp/err" >&2; fail "$1 does not compile on $2"; }
    [ ! -s "$tmp/err" ] || { cat "$tmp/err" >&2; fail "$1 compiles on $2 with a warning"; }
}

# heads <case> <preset> <points from the paper's top to the body> <each page's head, in order>
heads() {
    name="$1 on $2" top=$3
    build "$1" "$2" own
    shift 3
    pages=$(pdfinfo "$tmp/doc.pdf" | sed -n 's/^Pages: *//p')
    [ "$pages" -eq $# ] || fail "$name has $pages pages, not $#"
    page=0
    for want in "$@"; do
        page=$((page + 1))
        got=$(pdftotext -f "$page" -l "$page" -x 0 -y 0 -W 612 -H "$top" -layout "$tmp/doc.pdf" - |
            tr -d '\f' | tr -s ' \n' ' ' | sed 's/^ //; s/ $//')
        [ "${got:--}" = "$want" ] ||
            fail "$name: the head of page $page prints \"${got:--}\", not \"$want\""
        # Its rule prints with it, and not without it: ink there, a byte that is not white.
        pdftoppm -f "$page" -l "$page" -r 72 -x 0 -y 0 -W 612 -H "$top" -gray "$tmp/doc.pdf" |
            tail -c $((612 * top)) | tr -d '\377' | wc -c | tr -d ' ' > "$tmp/ink"
        case $want in
            -) [ "$(cat "$tmp/ink")" -eq 0 ] || fail "$name: page $page has a rule and no head" ;;
            *) [ "$(cat "$tmp/ink")" -gt 400 ] || fail "$name: page $page's head has no rule" ;;
        esac
    done
}

heads manual card 50 - 'Safety first estimate Edition' 'Safety first estimate Edition' \
    'Vehicle Edition' 'Camera Edition' 'Reference Edition'
heads untitled card 50 Edition 'Safety Edition'
heads no-meta card 50 - Safety
heads own card 50 'Safety Edition' 'Vehicle Edition' 'Vehicle Edition' 'Camera Edition'

for on in card reading; do
    for calibration in own wide; do
        case $calibration in own) band=0.5 ;; *) band=1 ;; esac
        build manual "$on" "$calibration"
        status=0
        "$py" tools/ink-margin.py "$tmp/doc.pdf" "$band" > "$tmp/out" 2>&1 || status=$?
        [ "$status" = 0 ] || { cat "$tmp/out" >&2
            fail "a head on $on prints within ${band}in of the paper's edge (status $status)"; }
    done
done
echo "running-head: a running head names the section each page opens in, clear of the paper's edge"
