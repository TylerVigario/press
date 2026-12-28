#!/bin/sh
# heading-number.sh — a heading a document numbers prints its number, in every template.
#
#   sh .github/heading-number.sh
#
# Run by CI on press's typst and on the oldest toolchain. A rule that draws a heading prints only
# what it takes from it, and the band, the label and the résumé's heading once took the words alone:
# a document that numbered its headings had the numbers in its contents and its references, and none
# on the headings they name. .github/heading-number.typ sets numbered headings in one template, and
# compiling asserts that each prints its number, before its words, as typst's own headings do. The
# build must print no warning.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "heading-number: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for starter in template/*.typ; do
    name=$(basename "$starter" .typ)
    for dir in ltr rtl; do
        typst compile --root . --font-path fonts --ignore-system-fonts --input "template=$name" \
            --input "dir=$dir" .github/heading-number.typ "$tmp/out.pdf" 2> "$tmp/log" &&
            [ ! -s "$tmp/log" ] ||
            { cat "$tmp/log" >&2; fail "$name, $dir: a heading is not drawn with its number"; }
    done
done
echo "heading-number: a numbered heading prints its number in every template"
