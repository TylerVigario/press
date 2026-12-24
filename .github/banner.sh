#!/bin/sh
# banner.sh — banner() runs its colour through the bleed where the page has one, and stops it at the
# band the printer cannot print where it has none, its words in the same place on either.
#
#   sh .github/banner.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python.
# .github/banner.typ holds a page for each case below, US Letter, 612pt by 792pt, set for a print
# shop, which bleeds 9pt and is audited to 18pt inside the cut, for an office printer with a band of
# 0.2in, 14.4pt, and for one that prints to the paper's edge. The colour's box, as drawn.py reads it
# from the page, must be the one given, in points from the cut: left, right, top and bottom, past
# the cut by the bleed, for each page it is on. Then the words, and all else, must stand where they
# do on the office printer's page, each page must pass the audit's edge pass, one drawn to its floor
# among them and none 0.015in inside it, and typst must settle the page without a warning.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "banner: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}

# case, template, language, then each printer's box on each page, `-` for a page with none; a
# printer left out draws none of it.
cat > "$tmp/cases" <<'EOF'
opens base en shop -9,621,-9,180 office 14.4,597.6,14.4,180 whole 0,612,0,180
opens brief en shop -9,621,-9,180 office 14.4,597.6,14.4,180 whole 0,612,0,180
opens recipe en shop -9,621,-9,180 office 14.4,597.6,14.4,180 whole 0,612,0,180
opens base he shop -9,621,-9,180 office 14.4,597.6,14.4,180 whole 0,612,0,180
opens none en shop -9,621,-9,180
as-words base en shop -9,621,-9,67.9 office 14.4,597.6,14.4,67.9
lower base en shop -9,621,64,136 office 14.4,597.6,64,136 whole 0,612,64,136
lower letter en shop -9,621,*,* office 14.4,597.6,*,*
lower resume en shop -9,621,*,* office 14.4,597.6,*,*
moved base en shop -;-9,621,-9,180 office -;14.4,597.6,14.4,180
grows base en shop -9,621,-9,197.2 office 14.4,597.6,14.4,197.2
strip base en shop -9,621,-9,21.6 office 14.4,597.6,14.4,21.6
foot base en shop -9,621,-9,180 office 14.4,597.6,14.4,180
facing base en shop 18,621,-9,180;-9,594,-9,180
facing base he shop -9,594,-9,180;18,621,-9,180
columns base en shop -9,621,-9,180;-
no-strip base en shop - office -
EOF

"$py" - "$tmp" <<'PY' || exit 1
import concurrent.futures, os, re, subprocess, sys, tempfile
sys.dont_write_bytecode = True
sys.path.insert(0, "tools")
import drawn

tmp = sys.argv[1]
FLOOR = {"shop": "0.25", "office": "0.2", "whole": "0"}


def fail(why):
    sys.exit("banner: " + why)


def build(job):
    case, template, lang, printer = job
    pdf = os.path.join(tmp, "-".join(job) + ".pdf")
    inputs = [a for k, v in zip(("case", "template", "lang", "printer"), job)
              for a in ("--input", k + "=" + v)]
    r = subprocess.run(["typst", "compile", "--root", ".", "--font-path", "fonts",
                        "--ignore-system-fonts", *inputs, ".github/banner.typ", pdf],
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if r.returncode or r.stdout.strip():
        return job, None, r.stdout.decode("utf-8", "replace")
    with tempfile.TemporaryDirectory(dir=tmp) as own:
        pages = list(drawn.things_by_page(pdf, own, 1, 99))
    a = subprocess.run([sys.executable, "tools/ink-margin.py", pdf, FLOOR[printer], "-".join(job)],
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if a.returncode:
        return job, None, a.stdout.decode("utf-8", "replace")
    # From the cut: the template none, and columns and facing, bleed by a page rule of their own.
    sheet = subprocess.run(["pdfinfo", "-box", "-f", "1", "-l", "99", pdf], check=True,
                           stdout=subprocess.PIPE).stdout.decode("latin-1")
    cuts = [(float(x), 0.0) for x in re.findall(r"TrimBox: +(\S+)", sheet)]
    media = [float(y) for y in re.findall(r"MediaBox: +\S+ +\S+ +\S+ +(\S+)", sheet)]
    tops = [m - float(y) for m, y in zip(media, re.findall(r"TrimBox: +\S+ +\S+ +\S+ +(\S+)", sheet))]
    out = []
    for things, (left, _), top in zip(pages, cuts, tops):
        out.append([(text, (b[0] - left, b[1] - left, b[2] - top, b[3] - top)) for text, b in things])
    return job, out, None


cases, jobs = [], []
for line in open(os.path.join(tmp, "cases")):
    case, template, lang, *rest = line.split()
    want = {p: [None if b == "-" else b.split(",") for b in boxes.split(";")]
            for p, boxes in zip(rest[::2], rest[1::2])}
    cases.append((case, template, lang, want))
    jobs += [(case, template, lang, p) for p in want]
with concurrent.futures.ThreadPoolExecutor(os.cpu_count() or 2) as pool:
    built = {job: (pages, why) for job, pages, why in pool.map(build, jobs)}

for case, template, lang, want in cases:
    rest = {}
    for printer, boxes in want.items():
        pages, why = built[case, template, lang, printer]
        name = f"{case} under {template}, in {lang}, set for {printer}"
        if why:
            fail(f"{name}: {why.strip()}")
        if len(pages) != len(boxes):
            fail(f"{name} has {len(pages)} pages, not {len(boxes)}")
        rest[printer] = []
        for n, (things, box) in enumerate(zip(pages, boxes), 1):
            # The band is the one shape on these pages more than 5pt tall.
            bands = [b for text, b in things if not text and b[3] - b[2] > 5]
            if box is None:
                if bands:
                    fail(f"{name}: page {n} has a band at {bands[0]}, and is to have none")
            elif len(bands) != 1 or any(w != "*" and abs(float(w) - g) > 0.15
                                        for w, g in zip(box, bands[0])):
                fail(f"{name}: page {n} has its band at {bands}, not at {','.join(box)}")
            if box and "*" in box and abs(bands[0][3] - bands[0][2] - 72) > 0.15:
                fail(f"{name}: a band of 72pt is {bands[0][3] - bands[0][2]}pt tall")
            rest[printer].append([(t, b) for t, b in things if b not in bands])
    if "office" in rest:
        for printer, pages in rest.items():
            for n, (a, b) in enumerate(zip(pages, rest["office"]), 1):
                if len(a) != len(b) or any(
                        abs(i - j) > 0.15 for x, y in zip(a, b) for i, j in zip(x[1], y[1])):
                    fail(f"{case} under {template}, in {lang}: page {n} does not set its words for "
                         f"{printer} where it does for an office printer")

# The band stops 0.2in from the paper's edge: two pixels of the audit's inside 0.215in, a finding.
short = subprocess.run([sys.executable, "tools/ink-margin.py",
                        os.path.join(tmp, "opens-base-en-office.pdf"), "0.215"],
                       stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
if short.returncode != drawn.FINDING:
    fail(f"the audit ended {short.returncode} on a band 0.2in from the edge, kept 0.215in clear")

# A strip placed in the top margin moves nothing: the page's words stand where they do without it.
def words(case):
    return [b for t, b in built[case, "base", "en", "office"][0][0] if t]
if words("strip") != words("no-strip"):
    fail("a strip placed in the top margin moves the page's words")
PY
echo "banner: a banner's colour runs through the bleed, or stops at the printer's band, its words in one place"
