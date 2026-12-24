#!/bin/sh
# shapes.sh — each state draws the shape its template gives it, press's `shapes` where the
# document gives none: a chip, boxed and not, a unit, a callout, and a section's headings, slate's
# drawing none whatever note draws; a part's own `shape` wins; and a template refuses `shapes`
# that is not a dictionary of tones to shapes.
#
#   sh .github/shapes.sh
#
# Run by CI on press's typst and on the oldest toolchain, with a Python. .github/shapes.typ sets
# each case on a page of its own, under each template, given nothing and given shapes of its own,
# and records the shape each page must draw. Each page is read as typst writes it as SVG, where a
# shape is a filled path: one of four corners drawn square to the page is a square, and one with
# its corners on the page's axes a diamond; three corners are a triangle, eight an octagon, and a
# path of curves alone a circle. A box drawn round a label is curves and straight sides both, and
# a page's fill or a part's edge is larger than any shape, so neither is counted.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "shapes: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}

for template in base brief letter recipe resume; do
    for shapes in own given; do
        out="$tmp/$template-$shapes"
        mkdir "$out"
        set -- --root . --font-path fonts --ignore-system-fonts --input template="$template" \
            --input shapes="$shapes"
        typst compile "$@" --format svg .github/shapes.typ "$out/{0p}.svg"
        typst eval "$@" --in .github/shapes.typ "query(<shape-case>).map(m => m.value)" 2>/dev/null \
            > "$out.json"
        verdict=$("$py" - "$out" "$out.json" <<'SVG'
import glob, json, os, re, sys
pages, records = sys.argv[1:]
svg = {int(os.path.basename(n)[:-4]): open(n).read() for n in glob.glob(pages + "/*.svg")}
# A path's shape: its corners, from its straight segments, or a circle where it is curves alone.
def shape(d):
    x = y = 0.0
    corners, kinds = [], set()
    for op, args in re.findall(r"([MmLlHhVvCcZz])([^MmLlHhVvCcZz]*)", d):
        n = [float(v) for v in args.replace(",", " ").split()]
        if op in "Zz":
            continue
        kinds.add("move" if op in "Mm" else "curve" if op in "Cc" else "line")
        step = {"H": 1, "h": 1, "V": 1, "v": 1, "C": 6, "c": 6}.get(op, 2)
        for i in range(0, len(n), step):
            a = n[i:i + step]
            if op in "MLC":
                x, y = a[-2], a[-1]
            elif op in "mlc":
                x, y = x + a[-2], y + a[-1]
            elif op in "Hh":
                x = x + a[0] if op == "h" else a[0]
            else:
                y = y + a[0] if op == "v" else a[0]
            if op in "Mm":
                corners = [(x, y)]
            else:
                corners.append((x, y))
    if len(corners) > 1 and all(abs(p - q) < 1e-6 for p, q in zip(corners[0], corners[-1])):
        corners.pop()
    xs, ys = [p[0] for p in corners], [p[1] for p in corners]
    size = (max(xs) - min(xs), max(ys) - min(ys)) if corners else (0, 0)
    if "curve" in kinds:
        return ("circle" if "line" not in kinds else "box"), size
    square = all(abs(a[0] - b[0]) < 1e-6 or abs(a[1] - b[1]) < 1e-6
                 for a, b in zip(corners, corners[1:] + corners[:1]))
    named = {3: "triangle", 8: "octagon", 4: "square" if square else "diamond"}
    return named.get(len(corners), "a path of %d corners" % len(corners)), size
cases = json.load(open(records))
if len(cases) != 28:
    print("records %d cases, not 28" % len(cases))
    sys.exit()
for case in cases:
    page = svg.get(case["page"], "")
    drawn = []
    for attrs in re.findall(r"<path ([^>]*)>", page):
        fill = re.search(r'fill="([^"]*)"', attrs)
        d = re.search(r'd="([^"]*)"', attrs)
        if not fill or fill.group(1) == "none" or not d:
            continue
        name, (w, h) = shape(d.group(1))
        if name != "box" and 1 < w < 12 and 1 < h < 12:
            drawn.append(name)
    want = [case["expect"]] if case["expect"] else []
    if drawn != want:
        print("%s draws %s, not %s" % (case["name"], " and ".join(drawn) or "no shape",
                                       case["expect"] or "none"))
        sys.exit()
print("ok")
SVG
)
        case $shapes in own) given="with press's shapes" ;; *) given="given shapes of its own" ;; esac
        [ "$verdict" = ok ] || fail "$template, $given: $verdict"
    done
done

# A template refuses shapes it cannot draw, saying what it takes.
takes='"circle", "triangle", "square", "diamond", "octagon" or none'
for given in 'tone|a tone press does not have|shapes takes note, ok, warn and bad; got oops' \
    "shape|a shape press does not draw|shapes' ok takes $takes; got \"star\"" \
    'bare|a shape alone|shapes takes a dictionary from a tone to its shape'; do
    case=${given%%|*} rest=${given#*|}
    what=${rest%%|*} says=${rest#*|}
    if typst compile --root . --font-path fonts --ignore-system-fonts --input shapes="$case" \
        .github/shapes.typ "$tmp/refused.pdf" 2> "$tmp/refused.log"
    then
        fail "brief builds, given $what as its shapes"
    fi
    grep -qF "$says" "$tmp/refused.log" || { cat "$tmp/refused.log" >&2
        fail "brief fails, given $what as its shapes, without saying what it takes"; }
done
echo "shapes: each state draws its template's shape, press's by default, and a part's own wins"
