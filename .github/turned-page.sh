#!/bin/sh
# turned-page.sh — a part on a page turned with `flipped: true` is drawn as on the same page given
# by its width and height.
#
#   sh .github/turned-page.sh
#
# Run by CI on press's typst and on the oldest toolchain. typst gives a turned page's width and
# height as they were before it was turned. Parts once took them so: a banner stopped short of the
# paper's edge, and a sheet sent its footnotes to another page than their rows. So a part reads them
# through _page-size in lib/parts.typ, and this fails on a file of press's that reads them
# otherwise, and on a page of .github/turned-page.typ drawn differently when it is turned.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "turned-page: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

reads=$(grep -nE 'page\.(width|height|flipped)' lib/*.typ |
    grep -vE '^[^:]*:[0-9]+:(#let _page-size\(\) =| *//)' || :)
[ -z "$reads" ] || fail "a part reads the page's size, not through _page-size:
$reads"

draw() { # draw <turned>: turned-page.typ's pages, which prints nothing
    mkdir "$tmp/$1"
    typst compile --root . --font-path fonts --ignore-system-fonts --input turned="$1" \
        .github/turned-page.typ "$tmp/$1/{0p}.svg" 2> "$tmp/$1.log" && [ ! -s "$tmp/$1.log" ]
}
draw false & upright=$!
draw true || { cat "$tmp/true.log" >&2; fail "the turned pages do not build, or do not settle"; }
wait "$upright" || { cat "$tmp/false.log" >&2; fail "the pages do not build, or do not settle"; }

diff -rq "$tmp/false" "$tmp/true" > "$tmp/diff" ||
    { cat "$tmp/diff" >&2; fail "a part is drawn otherwise on a turned page"; }
echo "turned-page: a part is drawn the same on a turned page"
