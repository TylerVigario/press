#!/bin/sh
# template-title-block.sh — brief and recipe print the title block a document gives them,
# title-block.with(…), calling it with the meta they print, and none where it gives none.
#
#   sh .github/template-title-block.sh
#
# Run by CI on press's typst and on the oldest toolchain. .github/template-title-block.typ applies
# each template with press's title block, with one given its title, its meta and its rule each in a
# colour press never draws in, and with none. A title block that prints records its mark,
# <press-title-block>, and the first page is read as typst writes it as SVG, where each glyph's
# fill and each line's stroke name its colour. The given one must draw its title, its meta and its
# rule in theirs: its meta is the template's, brief's `meta` or a recipe's yield and method, so a
# template that did not pass it on prints none. Press's own draws none of them, and none prints no
# title block.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "template-title-block: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for template in brief recipe; do
    for block in own given none; do
        set -- --root . --font-path fonts --ignore-system-fonts --input template="$template" \
            --input title-block="$block"
        typst compile "$@" --format svg .github/template-title-block.typ "$tmp/$block-{0p}.svg"
        marks=$(typst eval "$@" --in .github/template-title-block.typ "query(<press-title-block>).len()" 2>/dev/null)
        page="$tmp/$block-1.svg"
        case $block in
            none) [ "$marks" -eq 0 ] || fail "$template(title-block: none) prints a title block" ;;
            *) [ "$marks" -eq 1 ] || fail "$template prints $marks title blocks, given $block" ;;
        esac
        if [ "$block" != given ]; then
            for colour in e4007c 00a0e4 7cc400; do
                ! grep -q "\"#$colour\"" "$page" || fail "$template draws #$colour, given $block"
            done
            continue
        fi
        grep -q '<use [^>]*fill="#e4007c"' "$page" ||
            fail "$template's title block draws no title in #e4007c"
        grep -q '<use [^>]*fill="#00a0e4"' "$page" ||
            fail "$template's title block draws no meta in #00a0e4: $template does not pass on its own"
        grep -q 'stroke="#7cc400"' "$page" || fail "$template's title block draws no rule in #7cc400"
    done
done
echo "template-title-block: brief and recipe print the title block they are given, with their meta, or none"
