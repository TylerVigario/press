#!/bin/sh
# bleed.sh — a page with bleed, which a print shop cuts from a larger sheet, is audited from its
# cut: colour that runs through the bleed passes, and all else nearer the cut than the calibration
# keeps it is found, on that colour or off it.
#
#   sh .github/bleed.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python. .github/bleed.typ
# holds a page for each case below, and the audit's edge pass must find on it what the case says,
# to a hundredth of an inch, and nothing else. Then each of press's templates, given print-shop,
# must print past its cut by its bleed, or by its preset's where that has its own, all it draws where
# it is without it, and pass the audit itself, which takes print-shop's distance; and where a build cannot draw such a page it skips the
# pass and says so, and check refuses.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "bleed: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}
flags="--root . --font-path fonts --ignore-system-fonts"

# finds <case> <finding>...: what the audit finds, set to keep 0.25in clear, each as its page, what
# it is, how far inside the cut (less than nothing, past it) and at which edge; none for a page
# that is right.
finds() {
    name=$1
    shift
    # shellcheck disable=SC2086
    typst compile $flags --input case="$name" .github/bleed.typ "$tmp/$name.pdf" 2> "$tmp/err" \
        || { cat "$tmp/err" >&2; fail "$name does not compile"; }
    want=0
    [ $# -eq 0 ] || want=3
    s=0
    "$py" tools/ink-margin.py "$tmp/$name.pdf" 0.25 doc.pdf > "$tmp/out" 2>&1 || s=$?
    [ "$s" -eq "$want" ] || { cat "$tmp/out" >&2; fail "the audit of $name ended $s, not $want"; }
    for f in "$@"; do printf '%s\n' "$f"; done | sort > "$tmp/want"
    sed -n \
        -e 's/^press: doc.pdf page \([0-9]*\) has \(ink\|text\) \([0-9.]*\)in inside its \([a-z]*\) cut.*, and it is set to keep 0.25in clear: .*/\1 \2 \3 \4/p' \
        -e 's/^press: doc.pdf page \([0-9]*\) has ink that stops \([0-9.]*\)in past its \([a-z]*\) cut, short of the 0.125in bleed: .*/\1 ink -\2 \3/p' \
        -e 's/^press: doc.pdf page \([0-9]*\) has text past its \([a-z]*\) cut, which cuts it off$/\1 text past \2/p' \
        -e 's/^press: doc.pdf page \([0-9]*\) has ink \([0-9.]*\)in from its \([a-z]*\) edge, .*/\1 edge \2 \3/p' \
        "$tmp/out" | sort > "$tmp/got"
    [ "$(wc -l < "$tmp/out")" -eq "$(wc -l < "$tmp/got")" ] \
        || { cat "$tmp/out" >&2; fail "the audit of $name says something this check does not read"; }
    diff "$tmp/want" "$tmp/got" > "$tmp/diff" \
        || { cat "$tmp/diff" >&2; fail "the audit of $name finds other than it should (< should, > does)"; }
}

for right in band foot circle diagonal stroke picture clipped gradient clear white-margin; do
    finds "$right"
done
finds short "1 ink -0.06 left"
finds at-cut "1 ink 0.00 left" "1 ink 0.00 right"
finds frame "1 ink 0.09 left" "1 ink 0.09 right" "1 ink 0.09 bottom"
finds picture-at-cut "1 ink 0.00 left"
finds clipped-at-cut "1 ink 0.00 left"
finds line-at-foot "1 ink 0.09 bottom"
finds text "1 text 0.05 left"
finds text-on-colour "1 text 0.05 left"
finds text-past "1 text past left"
finds text-off "1 text past left"
finds shape-on-colour "1 ink 0.10 left"
finds bound "1 ink 0.00 left"
finds sizes "2 ink 0.10 right" "3 edge 0.00 top" "3 edge 0.00 left" "3 edge 0.00 right"
echo "bleed: the audit reads a page with bleed from its cut"

# Each template prints 0.125in past its cut, 9pt, and draws each glyph and line where it does
# without: compared as drawn.py reads them, less the 9pt.
for t in base brief letter recipe resume; do
    for p in shop own preset; do
        # shellcheck disable=SC2086
        typst compile $flags --creation-timestamp 1700000000 --input case=templates --input template=$t \
            --input printer=$p .github/bleed.typ "$tmp/$t-$p.pdf"
    done
    pdfinfo -box -f 1 -l 1 "$tmp/$t-preset.pdf" | tr -s ' ' | grep -qx 'Page 1 TrimBox: 0.00 18.00 612.00 810.00' \
        || fail "$t, given print-shop and a preset with a bleed of its own, does not print the preset's"
    pdfinfo -box -f 1 -l 99 "$tmp/$t-shop.pdf" | awk '
        /MediaBox/ && ($4 + 0 != 0 || $5 + 0 != 0 || $6 + 0 != 630 || $7 + 0 != 810) { bad = 1 }
        /TrimBox/ { n++; if ($4 + 0 != 9 || $5 + 0 != 9 || $6 + 0 != 621 || $7 + 0 != 801) bad = 1 }
        END { exit bad || n < 2 }' || fail "$t, given print-shop, does not print 0.125in past its cut"
    "$py" - "$tmp/$t-shop.pdf" "$tmp/$t-own.pdf" "$tmp" <<'PY' || fail "$t draws its page otherwise, given print-shop"
import sys
sys.dont_write_bytecode = True
sys.path.insert(0, "tools")
import drawn
shop, own, tmp = sys.argv[1:]
def read(pdf, off):
    return [sorted((text, *(round(v - off, 1) for v in box)) for text, box in page)
            for page in drawn.things_by_page(pdf, tmp, 1, 99)]
a, b = read(shop, 9), read(own, 0)
near = len(a) == len(b) and all(len(p) == len(q) and all(
    x[0] == y[0] and all(abs(i - j) < 0.25 for i, j in zip(x[1:], y[1:])) for x, y in zip(p, q))
    for p, q in zip(a, b))
sys.exit(not near)
PY
done
echo "bleed: each template prints past its cut by print-shop's bleed, its page as it was"

# The audit itself takes the distance print-shop keeps, 0.25in, and a build that has nothing to draw
# such a page with skips the pass, where check refuses.
doc=.github/bleed/shop.typ
# shellcheck disable=SC2086
sh tools/stamp.sh "$doc" "$tmp/shop.pdf" $flags > "$tmp/out" 2>&1 && fail "the audit passed text 0.22in inside its cut"
grep -qF "has text 0.22in inside its left cut, and it is set to keep 0.25in clear" "$tmp/out" \
    || { cat "$tmp/out" >&2; fail "the audit does not say its text is 0.22in inside the cut"; }
[ "$(grep -c '^press:' "$tmp/out")" -eq 1 ] || { cat "$tmp/out" >&2; fail "the audit finds more than its text"; }
# shellcheck disable=SC2086
PRESS_PDFTOCAIRO=/nonexistent/pdftocairo sh tools/stamp.sh "$doc" "$tmp/shop.pdf" $flags > "$tmp/out" 2>&1 \
    || { cat "$tmp/out" >&2; fail "a build with no pdftocairo failed a page with bleed"; }
grep -qF "skipping the printable-area check, as the page has a bleed (no pdftocairo" "$tmp/out" \
    || { cat "$tmp/out" >&2; fail "a build with no pdftocairo did not say it skipped the pass"; }
for tool in pdftocairo pdfinfo; do
    var=PRESS_$(printf '%s' "$tool" | tr '[:lower:]' '[:upper:]')
    # shellcheck disable=SC2086
    ! env "$var=/nonexistent/$tool" sh tools/check.sh "$doc" "$tmp/shop.pdf" . $flags > "$tmp/out" 2>&1 \
        || fail "check passed a page with bleed with no $tool"
    grep -qF "set $var" "$tmp/out" || { cat "$tmp/out" >&2; fail "check with no $tool did not name $var"; }
done
echo "bleed: the audit takes print-shop's distance, and a build that cannot draw the page says so"
