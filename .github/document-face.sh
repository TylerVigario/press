#!/bin/sh
# document-face.sh — a document's face sets all it prints, and its size each part set at the body's
# size: under each template, given `face` and `size`, and in a document that applies none.
#
#   sh .github/document-face.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler. .github/document-face.typ
# is compiled for each template and for none, with press's own face and size and with Noto Sans
# Mono at 20pt, and compiling asserts each size. pdffonts names the faces the page is set in, which
# must be the document's alone. pdftotext reads how far apart the words either side of a heading
# are: brief and recipe set a heading's gaps by the body's size, 0.8 times it, so at 20pt they are
# 2 x 0.8 x 9pt, 14.4pt, further apart than at 11pt. It reads page two's head too: the section that
# opens the page is one within a line and a half of its top, a line of the document's.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "document-face: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# How far below one word the next is, to a tenth of a point.
apart() {
    pdftotext -bbox "$1" - | awk '
        { for (i = 1; i <= NF; i++) if ($i ~ /^yMin=/) { split($i, kv, "\""); y = kv[2] } }
        />Before</ { from = y }
        />After</ { printf "%.1f\n", y - from; exit }'
}
for template in none base brief recipe letter resume; do
    for given in 0 1; do
        typst compile --root . --font-path fonts --ignore-system-fonts \
            --input template="$template" --input given="$given" \
            .github/document-face.typ "$tmp/$template-$given.pdf" 2> "$tmp/log" ||
            { cat "$tmp/log" >&2; fail "$template does not build"; }
        [ ! -s "$tmp/log" ] || { cat "$tmp/log" >&2; fail "$template builds with a warning"; }
    done
    pdffonts "$tmp/$template-1.pdf" | sed 1,2d | awk '{ sub(/^[A-Z]+\+/, "", $1); print $1 }' \
        | sort -u > "$tmp/faces"
    [ -s "$tmp/faces" ] || fail "$template sets no text"
    ! grep -v '^NotoSansMono-' "$tmp/faces" > "$tmp/other" ||
        fail "$template, given Noto Sans Mono, sets text in $(tr '\n' ' ' < "$tmp/other")too"
done
for template in brief recipe; do
    own=$(apart "$tmp/$template-0.pdf") big=$(apart "$tmp/$template-1.pdf")
    awk -v a="$own" -v b="$big" 'BEGIN { d = b - a - 14.4; exit !(a > 0 && d < 0.2 && d > -0.2) }' ||
        fail "$template sets a heading's gaps ${own}pt apart at 11pt and ${big}pt at 20pt, not" \
            "14.4pt more"
done
for template in none brief; do
    for case in "0 Section" "1 Later"; do
        last=$(pdfinfo "$tmp/$template-${case% *}.pdf" | awk '$1 == "Pages:" { print $2 }')
        head=$(pdftotext -f "$last" -l "$last" "$tmp/$template-${case% *}.pdf" - | sed -n 1p)
        [ "$head" = "${case#* }" ] ||
            fail "$template, a heading 22pt down its last page, heads the page \"$head\", not" \
                "\"${case#* }\""
    done
done
echo "document-face: a document's face sets all it prints, and its size each part set at the body's"
