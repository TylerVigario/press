#!/bin/sh
# resume-values.sh — a résumé's headings and name take their size, weight and tracking as
# arguments: each one given changes the heading or the name it sets and not the other, and a
# heading's size, where it is auto, is 1.1 times the body's.
#
#   sh .github/resume-values.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler. .github/resume-values.typ
# applies resume with its defaults, with each of those values given, and with a body of 12pt with
# its headings' size left auto and given as 1.1 times it. pdftotext reads the width and height of
# the name's first word and of the heading: a size changes its word's height, a weight or tracking
# its width. The two 12pt pages are compared as typst writes them as SVG, and must be the same.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "resume-values: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# The width and height of a word on the page, to a thousandth of a point.
measure() {
    pdftotext -bbox "$tmp/$1.pdf" - | awk -v word="$2" '
        index($0, ">" word "<") {
            for (i = 1; i <= NF; i++) { split($i, kv, "\""); v[substr(kv[1], 1, 4)] = kv[2] }
            printf "%.3f %.3f\n", v["xMax"] - v["xMin"], v["yMax"] - v["yMin"]; exit
        }'
}
for case in own heading-size heading-weight heading-tracking name-size name-weight size size-1.1
do
    set -- --root . --font-path fonts --ignore-system-fonts --input case="$case"
    typst compile "$@" .github/resume-values.typ "$tmp/$case.pdf"
    typst compile "$@" --format svg .github/resume-values.typ "$tmp/$case-{0p}.svg"
done
[ -n "$(measure own Pat)" ] && [ -n "$(measure own EXPERIENCE)" ] ||
    fail "the name or the heading is not on the page"
# Each value, the word it sets, what of that word it changes, its width (1) or its height (2),
# and the word it leaves as it is.
while read -r case word side other; do
    [ "$(measure "$case" "$word" | cut -d' ' -f"$side")" != \
      "$(measure own "$word" | cut -d' ' -f"$side")" ] ||
        fail "resume($case:) sets the same $word as resume's defaults"
    [ "$(measure "$case" "$other")" = "$(measure own "$other")" ] ||
        fail "resume($case:) changes $other, which it does not set"
done <<'EOF'
heading-size EXPERIENCE 2 Pat
heading-weight EXPERIENCE 1 Pat
heading-tracking EXPERIENCE 1 Pat
name-size Pat 2 EXPERIENCE
name-weight Pat 1 EXPERIENCE
EOF
cmp -s "$tmp/size-1.svg" "$tmp/size-1.1-1.svg" ||
    fail "resume(size: 12pt) sets its headings otherwise than at 1.1 times 12pt"
echo "resume-values: a résumé's headings and name take their size, weight and tracking as given"
