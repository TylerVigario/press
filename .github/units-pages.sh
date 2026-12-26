#!/bin/sh
# units-pages.sh — a group under "stacks" that runs past its page reads in the order given from
# page to page: down each of a page's columns in turn, the last page split between them.
#
#   sh .github/units-pages.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler. Such a group was once one
# row of two columns broken across the page, so a page read the top of both columns before the
# rest of the left: six units read 1, 2, 4, 5, 3, 6. .github/units-pages.typ sets groups that run
# past their page, each unit starting "Unit" and its number and ending "Endmark" and the same.
# Read by where they are on the page, page by page, each column in turn, every unit's start and end
# must come in the order given; a unit that fits in a column must start and end in the same one,
# though typst's columns tell a part in the first page's later columns that what is left of the
# page is all of it; the group must run onto a page after the one it starts on; and the units its
# last page starts must be in as many of its columns as they fill, from the first, or after a unit
# taller than a column, from the one the unit after it starts in.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "units-pages: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Each case, its number of units and of columns, the unit taller than a column, 0 for none, and the
# column its last page's first unit starts in, 0 the first.
while read -r case n across tall from; do
    typst compile --root . --font-path fonts --ignore-system-fonts --input "case=$case" \
        .github/units-pages.typ "$tmp/$case.pdf"
    # Each unit's start and end: its page, its column, 0 the first, how far down, "start" or "end",
    # and its number; in the order a reader meets them. The columns share the page between its
    # margins, each as wide as the title, the page's first word, is from the paper's edge.
    pdftotext -bbox "$tmp/$case.pdf" - | awk -v across="$across" '
        function attr(k) {
            match($0, k "=\"[0-9.]+\"")
            return substr($0, RSTART + length(k) + 2, RLENGTH - length(k) - 3) + 0
        }
        /<page / { page++; width = attr("width") }
        /<word / {
            w = $0; sub(/.*">/, "", w); sub(/<\/word>.*/, "", w)
            if (!edge) edge = attr("xMin")
            if ((prev == "Unit" || prev == "Endmark") && w ~ /^[0-9]+\.?$/) {
                sub(/\./, "", w)
                printf "%d %d %.2f %s %d\n", page,
                    int((attr("xMin") - edge) / ((width - 2 * edge + 9) / across)), attr("yMin"),
                    (prev == "Unit" ? "start" : "end"), w
            }
            prev = w
        }' | sort -k1,1n -k2,2n -k3,3n > "$tmp/$case.at"
    got=$(awk '{ printf "%s%s %s", s, $4, $5; s = ", " }' "$tmp/$case.at")
    want=$(seq 1 "$n" | awk '{ printf "%sstart %d, end %d", s, $1, $1; s = ", " }')
    [ "$got" = "$want" ] || fail "$case: read page by page, the units come $got"
    # A unit that fits in a column starts and ends in the same one.
    split=$(awk -v tall="$tall" '
        $5 != tall && $4 == "start" { at[$5] = $1 " " $2 }
        $5 != tall && $4 == "end" && at[$5] != $1 " " $2 { print $5; exit }' "$tmp/$case.at")
    [ -z "$split" ] || fail "$case: unit $split fits in a column, and is split between two"
    first=$(awk 'NR == 1 { print $1 }' "$tmp/$case.at")
    last=$(awk 'END { print $1 }' "$tmp/$case.at")
    [ "$last" -gt "$first" ] || fail "$case: the group does not run past its page"
    # The columns the last page's units start in, and those they must.
    sides=$(awk -v p="$last" '$1 == p && $4 == "start" && !c[$2]++ { printf "%s%d", s, $2; s = " " }
        ' "$tmp/$case.at")
    want=$(awk -v p="$last" -v from="$from" -v across="$across" '
        $1 == p && $4 == "start" { n++ }
        END { for (c = from; c < across && c < from + n; c++) { printf "%s%d", s, c; s = " " } }
        ' "$tmp/$case.at")
    [ "$sides" = "$want" ] ||
        fail "$case: the last page starts units in its columns $sides, not $want, 0 the first"
    echo "units-pages: $case reads in order over pages $first to $last"
done <<'EOF'
plain 6 2 0 0
unit 6 2 0 0
tall 4 2 2 1
foot 5 2 0 0
deep 4 2 0 0
deep-plain 4 2 0 0
long 17 2 0 0
em 6 2 0 0
percent 6 2 0 0
three 12 3 0 0
four-long 23 4 0 0
three-tall 8 3 2 0
four-tall 6 4 1 1
EOF
echo "units-pages: a group under \"stacks\" past its page reads in order, from page to page"
