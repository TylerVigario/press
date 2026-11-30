#!/bin/sh
# sheet-rules.sh — a sheet draws no rule round the cells of the rows it is given, which its head's
# fill and its stripes mark, and a rule round every cell of its blank rows, a guide for the pen.
#
#   sh .github/sheet-rules.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python.
# .github/sheet-rules.typ sets a sheet of three columns and four rows at its rules' defaults, and
# then the same sheet with two blank rows. Each page is rendered at 150 ppi and read for its rules:
# a column of ink at least a quarter of an inch tall is a vertical rule, a row of it at least two
# inches long a horizontal one, longer than any word. The first sheet must draw none; the second a
# rule down each side of each column and across each blank row's top and foot, and no other.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "sheet-rules: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

typst compile --root . --font-path fonts --ignore-system-fonts .github/sheet-rules.typ \
    "$tmp/rules.pdf"
pdftoppm -r 150 -gray "$tmp/rules.pdf" "$tmp/page"
verdict=$("${PRESS_PYTHON:-python3}" - "$tmp"/page-*1.pgm "$tmp"/page-*2.pgm <<'PY'
import sys
ppi = 150
def rules(name):
    d = open(name, "rb").read()
    w, h = map(int, d.split(maxsplit=3)[1:3])
    px = d[-w * h:]
    inked = lambda x, y: px[y * w + x] < 250
    # The lines of pixels along which a run of ink is at least `need` long; a rule several pixels
    # thick is one rule.
    def find(n, m, at, need):
        found, last = 0, None
        for i in range(n):
            run = best = 0
            for j in range(m):
                run = run + 1 if at(i, j) else 0
                best = max(best, run)
            if best >= need:
                if last is None or i > last + 1:
                    found += 1
                last = i
        return found
    return (find(w, h, lambda x, y: inked(x, y), ppi // 4),
            find(h, w, lambda y, x: inked(x, y), 2 * ppi))
v, hz = rules(sys.argv[1])
if v or hz:
    sys.exit(print("a sheet with no blank rows draws %d vertical rules and %d horizontal ones"
                   % (v, hz)))
v, hz = rules(sys.argv[2])
if (v, hz) != (4, 3):
    sys.exit(print("a sheet of three columns and two blank rows draws %d vertical rules and %d "
                   "horizontal ones, not 4 and 3" % (v, hz)))
print("ok")
PY
)
[ "$verdict" = ok ] || fail "$verdict"
echo "sheet-rules: a sheet rules its blank rows, and not the rows it is given"
