#!/bin/sh
# direction.sh — every part and template is drawn in the direction its document's language is
# read: right to left, it is the mirror of itself left to right.
#
#   sh .github/direction.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python.
# .github/direction.typ sets every part, and each template, in English and in Hebrew, its words in
# the letters of each, so a row is held to its document's direction and not to its words'. Each
# letter, shape and line of the page read right to left must stand where the other's does, measured
# from the other edge, to 0.1pt for a shape and 3pt for a letter: its sides are not quite alike,
# and typst sets no tracking where a line changes direction; and flow()'s arrows must point the way
# it is read. Only what is measured from the paper stays put, a form's ticks, and only a figure and
# a stamp read left to right in both. A figure's minus sign comes first, and a stamp stands after
# its word, as it is written: its date before its time, and in Arabic letters too, after which
# typst turns a date about. Compiling it asserts that press's list of the languages read right to
# left is typst's. A part or a template that direction.typ does not set fails too, so a new one is
# drawn there.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "direction: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for f in lib/*.typ; do
    for name in $(sed -n 's/^#let \([a-z][a-z-]*\)(.*/\1/p' "$f"); do
        # What hands back a calibration draws nothing.
        case $name in calibrated | printer) continue ;; esac
        grep -qE "(^|[^a-z-])$name(\(|\.with)|: $name\b" .github/direction.typ \
            || fail "$name(), in $f, is not drawn in direction.typ"
    done
done

# Sides named for the line and for the paper at once are refused, since the two may be one side.
printf '#import "/lib.typ": *\n#callout(stroke: (start: 1pt, left: 2pt))[A side twice.]\n' \
    | typst compile --root . --font-path fonts --ignore-system-fonts - "$tmp/both.pdf" \
        2> "$tmp/both" \
    && fail "a stroke with both a start and a left is drawn"
grep -q "start and end, or for the paper, left and right, not both" "$tmp/both" \
    || { cat "$tmp/both" >&2; fail "a stroke with both is refused without saying why"; }

"${PRESS_PYTHON:-python3}" - "$tmp" <<'PY'
import concurrent.futures, itertools, json, pathlib, subprocess, sys
sys.path.insert(0, "tools")
import drawn

tmp = pathlib.Path(sys.argv[1])
faults = []
def fault(why):
    faults.append(why)
    print("direction: " + why, file=sys.stderr)

SETS = ("parts", "brief", "letter", "recipe", "resume", "form", "number", "stamp")
FLAGS = ("--root", ".", "--font-path", "fonts", "--ignore-system-fonts")
def typst(command, *args):
    r = subprocess.run(("typst", command, *args), capture_output=True, text=True, encoding="utf-8")
    if r.returncode or "warning" in r.stderr:
        sys.exit("direction: direction.typ does not build clean: %s\n%s"
                 % (" ".join(args), r.stderr))
    return r.stdout

# Only the stamp's own page is stamped: it has no mirror. Its date has a month and a day apart.
STAMPED = ((), ("--input", "press-updated=2026-01-23 01:50:47 UTC"))

# (whether it is a letter, its box) for all each page draws, one a page's size apart.
def draw(case):
    what, letters, lang = case
    name = "-".join(case)
    typst("compile", *FLAGS, "--input", "set=" + what, "--input", "letters=" + letters,
          "--input", "lang=" + lang, *STAMPED[what == "stamp"], ".github/direction.typ",
          str(tmp / (name + ".pdf")))
    own = tmp / name
    own.mkdir()
    return list(drawn.things_by_page(str(tmp / (name + ".pdf")), str(own), 1, 999))

cases = list(itertools.product(SETS, ("latin", "hebrew"), ("en", "he")))
cases += [("stamp", "arabic", "en"), ("stamp", "arabic", "ar")]
with concurrent.futures.ThreadPoolExecutor(4) as pool:
    names = pool.submit(typst, "eval", *FLAGS, "query(<direction>).map(m => (m.location().page(), m.value))",
                        "--in", ".github/direction.typ")
    pages = dict(zip(cases, pool.map(draw, cases)))
marks = json.loads(names.result())
names = [[n for at, n in marks if at <= i + 1][-1] for i in range(len(pages["parts", "latin", "en"]))]

def middle(b): return (b[0] + b[1]) / 2
def size(b): return b[1] - b[0], b[3] - b[2]
WIDTH = 612  # US Letter, which each template's page is

# What of a page read left to right has no mirror on the one read right to left.
def unmatched(ltr, rtl):
    left = list(rtl)
    out = []
    for letter, box in ltr:
        off = 3 if letter else 0.1
        for t in left:
            # The same letter or shape, by its size and its height on the page, as far across.
            if (t[0] == letter and abs(WIDTH - middle(box) - middle(t[1])) <= off
                    and all(abs(x - y) <= 0.05 for x, y in zip(box[2:] + size(box),
                                                               t[1][2:] + size(t[1])))):
                left.remove(t)
                break
        else:
            out.append((letter, box))
    return out, left

checked = 0
for what, letters in itertools.product(SETS[:5], ("latin", "hebrew")):
    ltr, rtl = (pages[what, letters, lang] for lang in ("en", "he"))
    if len(ltr) != len(rtl):
        fault("%s in %s letters has %d pages left to right and %d right to left"
              % (what, letters, len(ltr), len(rtl)))
        continue
    for i, (one, other) in enumerate(zip(ltr, rtl)):
        name = names[i] if what == "parts" else "%s, page %d" % (what, i + 1)
        if name == "languages":
            continue
        if not one:
            fault("%s in %s letters draws nothing" % (name, letters))
        lost, extra = unmatched(one, other)
        checked += len(one)
        if lost or extra:
            kind, box = (lost or extra)[0]
            fault("%s, its words in %s letters: %d of the %d things it draws are not mirrored "
                  "right to left, the first a %s %.1fpt from the left" % (name, letters,
                  max(len(lost), len(extra)), len(one), "letter" if kind else "shape", box[0]))

for letters, lang in itertools.product(("latin", "hebrew"), ("en", "he")):
    where = "in %s letters, %s" % (letters, "right to left" if lang == "he" else "left to right")
    # The answer starts at 100pt, and the tick is centred on 60pt.
    drawn_on = sorted((b for k, b in pages["form", letters, lang][0] if k), key=lambda b: b[2])
    if len(drawn_on) != 2:
        fault("form() %s: an answer or a tick is off its page" % where)
        continue
    answer, tick = drawn_on
    if abs((answer[1] if lang == "he" else answer[0]) - 100) > 1.5:
        fault("form() %s: an answer placed at 100pt starts at %.1fpt" % (where,
              answer[1] if lang == "he" else answer[0]))
    if abs(middle(tick) - 60) > 0.5:
        fault("form() %s: a tick at 60pt is centred on %.1fpt" % (where, middle(tick)))
    # The minus sign is the figure's flattest glyph but its stop, and the widest of the two.
    figure = sorted((b for k, b in pages["number", letters, lang][0] if k), key=lambda b: b[0])
    if size(figure[0])[1] > 1.5 or size(figure[0])[0] < 3:
        fault("num() %s: a figure's minus sign does not come first" % where)
    # flow()'s arrows, two in the first of its pages and one in the next.
    want, other = "\u2190\u2192" if lang == "he" else "\u2192\u2190"
    at = names.index("flow") + 1
    text = subprocess.run(("pdftotext", "-f", str(at), "-l", str(at + 1),
                           str(tmp / ("parts-%s-%s.pdf" % (letters, lang))), "-"),
                          check=True, capture_output=True).stdout.decode()
    if text.count(want) != 3 or other in text:
        fault("flow() %s: its arrows point back, from a stage to the one before it" % where)

# A page's stamp and its word: the letters by where they stand, the word's one apart.
def stamp(letters, lang):
    row = sorted((b for k, b in pages["stamp", letters, lang][0] if k), key=lambda b: b[0])
    return (row[-1], row[:-1]) if lang in ("he", "ar") else (row[0], row[1:])
_, plain = stamp("latin", "en")
for what, letters, lang in cases:
    if what != "stamp":
        continue
    _, row = stamp(letters, lang)
    # As long as the page left to right draws it, and each letter as far along and as large.
    if len(row) != len(plain) or any(
            abs((b[0] - row[0][0]) - (p[0] - plain[0][0])) > 0.5
            or any(abs(x - y) > 0.05 for x, y in zip(size(b), size(p)))
            for b, p in zip(row, plain)):
        fault("updated() in %s letters, in %s: the stamp does not print as it is written, "
              "after its word" % (letters, lang))
if faults:
    sys.exit(1)
print("direction: %d letters and shapes, on %d pages, mirrored right to left"
      % (checked, sum(len(pages[w, l, "en"]) for w in SETS[:5] for l in ("latin", "hebrew"))))
PY
