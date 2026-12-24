#!/bin/sh
# letter-header.sh — a letter's page-two header prints 0.5in or more from the paper's edge, clear
# of the printer's band, on any of press's pages and however long the writer's name.
#
#   sh .github/letter-header.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python. A header grows
# up from the body, so a page with a short top margin prints it near the edge, and so does a name
# that wraps. .github/letter-header.typ sets a letter on each page, by each writer and for each
# calibration below: its ink must stay 0.5in from every edge, or clear of a calibration's band of
# 1in, with its header on page two, the name, the date and the page on one line, the name at the
# margin its language starts from and the page at the other. A name with room beside a centred date
# leaves the date at the centre. A letter given no header keeps its preset's own top margin.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "letter-header: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}

# build <preset> <writer> <calibration> [header]: the letter at $tmp/doc.pdf, its words' boxes at
# $tmp/doc.html
build() {
    typst compile --root . --font-path fonts --ignore-system-fonts --input preset="$1" \
        --input writer="$2" --input calibration="$3" --input header="${4:-}" \
        .github/letter-header.typ "$tmp/doc.pdf" 2> "$tmp/err" \
        || { cat "$tmp/err" >&2; fail "$name does not compile"; }
    [ ! -s "$tmp/err" ] || { cat "$tmp/err" >&2; fail "$name compiles with a warning"; }
    pdftotext -bbox -f 2 -l 2 "$tmp/doc.pdf" "$tmp/doc.html"
}

# head_of <ltr or rtl>: page two's header, read from its words' boxes, whatever they spell, since
# pdftotext gives a Hebrew word's letters back to front: "one" where it is one line, or "wrapped";
# how many words the name has; and in points, the name's distance from the paper's edge on the side
# its language starts from, the page's from the other, and the date's middle from the paper's
head_of() {
    awk -v way="$1" '
        function attr(k) {
            match($0, k "=\"[0-9.]+\"")
            return substr($0, RSTART + length(k) + 2, RLENGTH - length(k) - 3) + 0
        }
        function reach(k, i) {
            if (!(k in lo) || x0[i] < lo[k]) lo[k] = x0[i]
            if (!(k in hi) || x1[i] > hi[k]) hi[k] = x1[i]
        }
        /<page / { width = attr("width") }
        /<word / {
            t = $0; sub(/^.*">/, "", t); sub(/<\/word>.*$/, "", t)
            n++; w[n] = t; x0[n] = attr("xMin"); x1[n] = attr("xMax"); y[n] = attr("yMin")
            if (t == "Page" && foot == "") foot = y[n]
        }
        END {
            if (foot == "") { print "none"; exit }
            # The header is the page number'"'"'s line and any above it.
            for (i = 1; i <= n; i++) {
                if (y[i] > foot + 3) continue
                if (y[i] < foot - 3) wrapped = 1
                if (w[i] ~ /^(24|December|2026)$/) reach("date", i)
                else if (w[i] ~ /^(Page|2)$/) reach("page", i)
                else { reach("name", i); words++ }
            }
            near = way == "rtl" ? width - hi["name"] : lo["name"]
            far = way == "rtl" ? lo["page"] : width - hi["page"]
            off = (lo["date"] + hi["date"]) / 2 - width / 2
            printf "%s %d %.0f %.0f %d\n", wrapped ? "wrapped" : "one", words, near, far,
                off < 0 ? 0.5 - off : off + 0.5
        }' "$tmp/doc.html"
}

for preset in card reading a4 between; do
    for writer in short long accents hebrew; do
        for calibration in own wide; do
            name="a letter on $preset, its writer $writer, set for $calibration"
            build "$preset" "$writer" "$calibration"
            case $calibration in own) band=0.5 ;; *) band=1 ;; esac
            status=0
            "$py" tools/ink-margin.py "$tmp/doc.pdf" "$band" "$name" > "$tmp/out" 2>&1 || status=$?
            [ "$status" = 0 ] || { cat "$tmp/out" >&2
                fail "$name prints within ${band}in of the paper's edge (status $status)"; }
            case $writer in
                long) words=10 way=ltr ;;
                hebrew) words=2 way=rtl ;;
                *) words=2 way=ltr ;;
            esac
            got=$(head_of "$way")
            # The margin is 1.05in, 75.6pt, at each side.
            case $got in
                "one $words 76 76 "*) ;;
                *) fail "$name: its header is \"$got\", not one line of $words words and from margin to margin" ;;
            esac
            case $writer in
                long) [ "${got##* }" -gt 20 ] || fail "$name: its date is at the centre, and the name on one line" ;;
                *) [ "${got##* }" -eq 0 ] || fail "$name: its date is ${got##* }pt from the centre" ;;
            esac
        done
    done
done

# top: where page two's first word starts, in points from the paper's top
top() { sed -n 's/.*<word .*yMin="\([0-9]*\).*/\1/p' "$tmp/doc.html" | sort -n | head -1; }
name="a letter on card with no header"
build card short own none
[ "$(top)" -lt 42 ] || fail "$name starts page two $(top)pt down, not at card's own margin, 0.55in"
echo "letter-header: a letter's page-two header is one line, 0.5in or more from the paper's edge"
