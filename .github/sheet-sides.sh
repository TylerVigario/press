#!/bin/sh
# sheet-sides.sh — a sheet draws a rule on each side its stroke names and on no other, and stops
# the build on a side of its inset that does not exist.
#
#   sh .github/sheet-sides.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python.
# typst's table fills in each side a stroke leaves out, with a black rule of its own, or in a cell
# with the table's. .github/sheet-sides.typ sets a sheet for each pair of the ways a stroke names
# its sides, the rows given ruled one way and the blank row the other, in English and in Hebrew.
# Each edge of each cell must draw a rule where a cell beside it names that side, and only there.
# A sheet reads its inset side by side, so typst never sees a misspelt one: the sheet refuses it.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "sheet-sides: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# inset <sides>: a sheet given that inset; prints typst's errors.
inset() {
    printf '#import "/lib.typ": *\n#sheet((auto,), ([Item],), [Wire], inset: %s)\n' "$1" \
        | typst compile --root . --font-path fonts --ignore-system-fonts - "$tmp/inset.pdf" 2>&1
}
for sides in '(lfet: 9pt)' '(left: 9pt, lfet: 9pt)' '(start: 9pt, lfet: 9pt)'; do
    if out=$(inset "$sides"); then fail "a sheet given inset: $sides compiles"; fi
    case $out in
        *'sheet(inset:) takes no side named "lfet"'*) ;;
        *) printf '%s\n' "$out" >&2; fail "inset: $sides stops without naming the side" ;;
    esac
done
for sides in '9pt' '(:)' '(start: 9pt, end: 1pt, y: 2pt)' '(left: 9pt, right: 1pt, rest: 2pt)' \
    '(x: 9pt, top: 1pt, bottom: 2pt)'; do
    out=$(inset "$sides") || { printf '%s\n' "$out" >&2; fail "inset: $sides does not compile"; }
done

"${PRESS_PYTHON:-python3}" - "$tmp" <<'PY'
import concurrent.futures, json, os, subprocess, sys
sys.path.insert(0, "tools")
import drawn

tmp = sys.argv[1]
SOURCE = ".github/sheet-sides.typ"
FLAGS = ("--root", ".", "--font-path", "fonts", "--ignore-system-fonts")
COLUMNS, ROWS, WIDTH, HEIGHT = 2, 3, 40, 20  # the last row is the blank one

def typst(command, *args):
    r = subprocess.run(("typst", command, *args), capture_output=True, text=True, encoding="utf-8")
    if r.returncode or "warning" in r.stderr:
        sys.exit("sheet-sides: %s does not build clean:\n%s" % (SOURCE, r.stderr))
    return r.stdout

# Each sheet's mark, and the box of each rule drawn, in one language.
def marks(lang):
    return json.loads(typst("eval", *FLAGS, "--input", "lang=" + lang,
                            "query(<sheet-sides>).map(m => m.value)", "--in", SOURCE))
def rules(lang):
    own = os.path.join(tmp, lang)
    os.mkdir(own)
    typst("compile", *FLAGS, "--input", "lang=" + lang, SOURCE, own + "/sides.pdf")
    pages = list(drawn.things_by_page(own + "/sides.pdf", own, 1, 99))
    if len(pages) != 1:
        sys.exit("sheet-sides: the sheets take %d pages, not 1" % len(pages))
    return [b for letter, b in pages[0] if not letter]

LANGS = (("en", "l", "r"), ("he", "r", "l"))
with concurrent.futures.ThreadPoolExecutor(4) as pool:
    jobs = [(pool.submit(marks, lang), pool.submit(rules, lang)) for lang, _, _ in LANGS]
faults = edges = sheets = 0
for (lang, start, end), (sides, drawn_on) in zip(LANGS, jobs):
    for m in sides.result():
        x0, y0 = m["x"], m["y"]
        near = [b for b in drawn_on.result() if x0 - 5 < b[0] and b[1] < x0 + 85
                and y0 - 5 < b[2] and b[3] < y0 + 65]
        def ruled(x, y):
            return any(b[0] - 0.3 <= x <= b[1] + 0.3 and b[2] - 0.3 <= y <= b[3] + 0.3
                       for b in near)
        names = [m["given"].replace("s", start).replace("e", end)] * (ROWS - 1) \
            + [m["blank"].replace("s", start).replace("e", end)]
        wrong = []
        # Each edge down the sheet, then each across it, at its middle.
        for r in range(ROWS):
            for c in range(COLUMNS + 1):
                want = (c < COLUMNS and "l" in names[r]) or (c > 0 and "r" in names[r])
                if ruled(x0 + c * WIDTH, y0 + (r + 0.5) * HEIGHT) != want:
                    wrong.append("%s down column edge %d of row %d"
                                 % ("no rule" if want else "a rule", c + 1, r + 1))
                edges += 1
        for r in range(ROWS + 1):
            want = (r < ROWS and "t" in names[r]) or (r > 0 and "b" in names[r - 1])
            for c in range(COLUMNS):
                if ruled(x0 + (c + 0.5) * WIDTH, y0 + r * HEIGHT) != want:
                    wrong.append("%s across row edge %d of column %d"
                                 % ("no rule" if want else "a rule", r + 1, c + 1))
                edges += 1
        sheets += 1
        if wrong:
            faults += 1
            if faults <= 5:
                print("sheet-sides: in %s, stroke: %s and blank-stroke: %s draw %s"
                      % (lang, m["stroke"], m["blank-stroke"], "; ".join(wrong)), file=sys.stderr)
if not sheets:
    sys.exit("sheet-sides: %s sets no sheet" % SOURCE)
if faults:
    sys.exit("sheet-sides: %d of %d sheets are not ruled on the sides given" % (faults, sheets))
print("sheet-sides: %d sheets rule the sides they are given and no other, at %d edges"
      % (sheets, edges))
PY
