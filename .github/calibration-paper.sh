#!/bin/sh
# calibration-paper.sh — the calibration sheet is set for the paper its input names, its gauges at
# that paper's edges, and stops the build on paper too short for its ruler.
#
#   sh .github/calibration-paper.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler. The sheet is audited on
# US Letter, which it takes with no input, on US Executive, the smallest paper it fits, on A4 and on
# larger, one of them wider than it is tall. On each its pages are that size, its title block names
# it, and the audit finds nothing but the gauges, which on both sides of a sheet reach all four edges.
# Nothing is on the gauge at the right edge but its own numbers, which the audit does not look for,
# since a bar drawn over text is not text on text; and each ruler's last mark is 0.48in or more from
# the edge, where a printer prints it.
set -eu
cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# sheet <paper> <name> <width> <height>: audits the sheet on that paper, its size in points; no
# paper builds it with no input.
sheet() {
    name=${1:-none}
    out=$tmp/$name
    set -- "$2" "$3 x $4" ${1:+--input "paper=$1"}
    want=$1 size=$2
    shift 2
    sh tools/check.sh calibration.typ "$out.pdf" . --root . --font-path fonts --ignore-system-fonts "$@" \
        > "$out.log" 2>&1 || { cat "$out.log"; echo "paper $name fails the audit"; return 1; }
    got=$(pdfinfo -l 99 "$out.pdf" | sed -n 's/^Page.* size: *\([0-9.]*\) x \([0-9.]*\) pts.*/\1 x \2/p' \
        | awk '{ printf "%.0f x %.0f\n", $1, $3 }' | sort -u)
    [ "$got" = "$size" ] || { echo "paper $name: its pages are $got points, not $size"; return 1; }
    pdftotext -l 1 "$out.pdf" - | grep -qF "· $want · actual size" \
        || { echo "paper $name: its title block does not name $want"; return 1; }
    for page in 2 3; do
        for edge in top bottom left right; do
            grep -qF "page $page has ink 0.00in from its $edge edge" "$out.log" \
                || { echo "paper $name: page $page has no gauge at its $edge edge"; return 1; }
        done
        # A word's place, in points: the gauge is 30 mm long, and its bar and numbers stand from
        # 5 mm above the middle of the edge to 9 mm below it. "cm" and "in" name a ruler's last mark.
        pdftotext -f "$page" -l "$page" -bbox "$out.pdf" - | awk -F'"' -v mm=2.834646 '
            /<page / { w = $2; h = $4 }
            /<word / {
                word = $9; gsub(/^>|<.*$/, "", word); x = ($2 + $6) / 2; y = ($4 + $8) / 2
                if ($6 > w - 30 * mm && $8 > h / 2 - 5 * mm && $4 < h / 2 + 9 * mm) {
                    if (word ~ /^[0-9]+$/) numbers++
                    else { print "\"" word "\" is on the gauge at the right edge"; bad = 1 }
                }
                if (word == "cm") { cm++; if (h - y < 34.5) { print "a ruler ends " (h - y) "pt from the bottom edge"; bad = 1 } }
                if (word == "in" && x > w / 2 && y < h / 3) { inch++; if (w - x < 34.5) { print "a ruler ends " (w - x) "pt from the right edge"; bad = 1 } }
            }
            END {
                if (numbers < 6 || cm < 2 || inch != 1) { print "reads " numbers + 0 " gauge numbers, " cm + 0 " cm and " inch + 0 " in"; bad = 1 }
                exit bad
            }' > "$out.words" || { sed "s/^/paper $name: page $page: /" "$out.words"; return 1; }
    done
}

# refused <paper> <height>: the sheet stops the build on that paper, saying what it needs.
refused() {
    if typst compile --root . --font-path fonts --ignore-system-fonts --input "paper=$1" \
        calibration.typ "$tmp/$1.pdf" 2> "$tmp/$1.log"; then
        echo "paper $1 builds, and is too short for the ruler"; return 1
    fi
    grep -qF "at least 263 mm tall; $1 is $2 mm" "$tmp/$1.log" \
        || { cat "$tmp/$1.log"; echo "paper $1 stops without saying what the sheet needs"; return 1; }
}

# Each on its own, all at once: what one says of a fault is kept in a file, and shown.
try() { n=$((n + 1)); { "$@" || echo "failed" > "$tmp/$n.failed"; } > "$tmp/$n.said" 2>&1 & }
n=0
try sheet "" "US Letter" 612 792
try sheet us-executive "US Executive" 522 756
try sheet a4 "A4" 595 842
try sheet iso-b4 "ISO B4" 709 1001
try sheet a3 "A3" 842 1191
try sheet us-ledger "US Ledger" 1224 792
try refused a5 210
try refused jis-b5 257
try refused jp-shiroku-ban-5 262
wait
for i in $(seq "$n"); do
    [ ! -f "$tmp/$i.failed" ] || { sed 's/^/calibration-paper: /' "$tmp/$i.said" >&2; bad=1; }
done
[ -z "${bad:-}" ] || exit 1
echo "calibration-paper: the sheet is set for each of 6 papers, and stops on 3 too short for its ruler"
