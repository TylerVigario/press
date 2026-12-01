#!/bin/sh
# checkbox.sh — a checkbox is 4mm square in any text it sits in, the box the Australian Bureau of
# Statistics' forms standard gives a closed question: a smaller box is hard to tick, and people
# write in a larger one. It is centred on the lowercase beside it, in its own line or in a sheet's
# next cell, whose line a box taller than its own does not push down; and it rises past its line
# no farther than the descenders of the line above.
#
#   sh .github/checkbox.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python.
# .github/checkbox.typ sets a checkbox and an x beside it, alone on each page: inline in sz.micro
# text, inline in 24pt text, in a sheet()'s cell with the x in the next, and as a list's marker
# before an item that is the x; and on a last page, a line of g's in 6pt text and a box at the end
# of the next line. Each page is rendered at 600 ppi. The box is measured across its middle and
# down it, from the centre of one side's line to the centre of the other's, so the width of its
# line does not count, and must be 4mm each way, to a tenth of one; its middle must be the x's, to
# a tenth of a millimetre. On the last page, its ink must start below the g's.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "checkbox: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

typst compile --root . --font-path fonts --ignore-system-fonts .github/checkbox.typ \
    "$tmp/box.pdf"
pdftoppm -r 600 -gray "$tmp/box.pdf" "$tmp/page"
verdict=$("${PRESS_PYTHON:-python3}" - "$tmp"/page-*.pgm <<'PY'
import sys
ppi = 600
mm = lambda px: px / ppi * 25.4
where = ["inline in sz.micro text", "inline in 24pt text", "in a sheet's cell",
         "as a list's marker"]
if len(sys.argv) - 1 != len(where) + 1:
    sys.exit(print("the probe has %d pages, not %d" % (len(sys.argv) - 1, len(where) + 1)))
# The runs of ink along a line of pixels, each as (first, last).
def runs(line):
    found, start = [], None
    for i, v in enumerate(line + [255]):
        if v < 128 and start is None:
            start = i
        elif v >= 128 and start is not None:
            found.append((start, i - 1))
            start = None
    return found
def page(name):
    d = open(name, "rb").read()
    w, h = map(int, d.split(maxsplit=3)[1:3])
    return w, h, d[-w * h:]
for name, at in zip(sys.argv[1:], where):
    w, h, px = page(name)
    col = lambda x: [px[y * w + x] for y in range(h)]
    row = lambda y: [px[y * w + x] for x in range(w)]
    # The columns with ink: the box's are the first run of them, and the x's the last.
    inked = runs([0 if any(v < 128 for v in col(x)) else 255 for x in range(w)])
    if len(inked) < 2:
        sys.exit(print("a checkbox %s and the x beside it are not both drawn" % at))
    (b0, b1), (x0, x1) = inked[0], inked[-1]
    down = runs(col((b0 + b1) // 2))
    if len(down) < 2:
        sys.exit(print("a checkbox %s is not a box" % at))
    top, foot = sum(down[0]) / 2, sum(down[-1]) / 2
    across = runs(row(int(top + foot) // 2)[b0:b1 + 1])
    width, height = mm(sum(across[-1]) / 2 - sum(across[0]) / 2), mm(foot - top)
    if abs(width - 4) > 0.1 or abs(height - 4) > 0.1:
        sys.exit(print("a checkbox %s is %.1f mm wide and %.1f mm tall, not 4 mm square"
                       % (at, width, height)))
    ys = [y for y in range(h) if any(v < 128 for v in row(y)[x0:x1 + 1])]
    off = mm((top + foot) / 2 - (ys[0] + ys[-1]) / 2)
    if abs(off) > 0.1:
        sys.exit(print("a checkbox %s is centred %.2f mm %s the x beside it"
                       % (at, abs(off), "above" if off < 0 else "below")))
# The last page: a line of g's in 6pt text, and a box at the end of the next. The box's ink must
# start below the g's.
w, h, px = page(sys.argv[-1])
ink = lambda x0, x1: [y for y in range(h) if any(v < 128 for v in px[y * w + x0:y * w + x1])]
g, box = ink(0, w // 2), ink(w // 2, w)
if not g or not box:
    sys.exit(print("the line of g's and the box under it are not both drawn"))
if box[0] <= g[-1]:
    sys.exit(print("a checkbox in 6pt text rises %.2f mm past the descenders of the line above"
                   % mm(g[-1] - box[0] + 1)))
print("ok")
PY
)
[ "$verdict" = ok ] || fail "$verdict"
echo "checkbox: a checkbox is 4mm square in any text it sits in, centred on the lowercase beside it"
