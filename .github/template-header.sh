#!/bin/sh
# template-header.sh — brief and recipe print the header a document gives them, header.with(…),
# calling it with the meta they print, and none where it gives none.
#
#   sh .github/template-header.sh
#
# Run by CI on press's typst and on the oldest toolchain. .github/template-header.typ applies
# each template with press's header, with one given its title, its meta and its rule each in a
# colour press never draws in, and with none. A header that prints records its mark,
# <press-header>, and the first page is read as typst writes it as SVG, where each glyph's fill
# and each line's stroke name its colour. The given header must draw its title, its meta and its
# rule in theirs: its meta is the template's, brief's `meta` or a recipe's yield and method, so a
# template that did not pass it on prints none. Press's own header draws none of them, and none
# prints no header.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "template-header: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for template in brief recipe; do
    for header in own given none; do
        set -- --root . --font-path fonts --ignore-system-fonts --input template="$template" \
            --input header="$header"
        typst compile "$@" --format svg .github/template-header.typ "$tmp/$header-{0p}.svg"
        marks=$(typst query "$@" .github/template-header.typ "<press-header>" --field value \
            2>/dev/null | grep -c null || true)
        page="$tmp/$header-1.svg"
        case $header in
            none) [ "$marks" -eq 0 ] || fail "$template(header: none) prints a header" ;;
            *) [ "$marks" -eq 1 ] || fail "$template prints $marks headers, given $header" ;;
        esac
        if [ "$header" != given ]; then
            for colour in e4007c 00a0e4 7cc400; do
                ! grep -q "\"#$colour\"" "$page" || fail "$template draws #$colour, given $header"
            done
            continue
        fi
        grep -q '<use [^>]*fill="#e4007c"' "$page" ||
            fail "$template's header draws no title in #e4007c"
        grep -q '<use [^>]*fill="#00a0e4"' "$page" ||
            fail "$template's header draws no meta in #00a0e4: $template does not pass on its own"
        grep -q 'stroke="#7cc400"' "$page" || fail "$template's header draws no rule in #7cc400"
    done
done
echo "template-header: brief and recipe print the header they are given, with their meta, or none"
