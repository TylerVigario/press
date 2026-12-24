#!/usr/bin/env python3
"""Report ink nearer a paper edge than that edge's floor, per page and edge.

Exists because a document can overflow the printable area silently: typst has
no concept of a printer's unprintable band, so the failure only appears on
paper, after the sheet is in your hand. The floor is the band: one for every
edge, or one each for the top, bottom, left and right, as a document's
calibration declares them (tokens.typ's `calibration`).

Reads PGM pages by rendering via pdftoppm, so it needs poppler — the same
dependency `check` already has — plus a Python to run this file.

A PAGE A PRINT SHOP CUTS has a bleed: its sheet runs past the cut, which its PDF
records as its TrimBox, so its colour can run to the paper's edge. The picture of
such a page cannot say whether the ink at an edge belongs there: a band that runs
off the sheet and a word set on it at the cut are the same pixels. So it is
measured from its cut, and each thing it draws is read apart, from pdftocairo's
SVG of it (drawn.py). A shape or an image that reaches the sheet's own edge runs
through the bleed, and is right. Any other, and any text, is a finding where it is
nearer the cut than the floor, or past it: a cut wanders, and would reach it, or
show the paper beside colour that stops short. A thing that puts no ink there, a
white margin inside an image, is none. pdfinfo gives each page's boxes.

`check` finds that interpreter by EXECUTING a candidate rather than by resolving
the name `python3`, and accepts `python`. On Windows the name proves nothing in
either direction: the App Execution Alias puts a zero-byte `python3` on PATH that
answers `command -v` and then exits 49, and disabling that alias leaves a working
`python` with no `python3` at all. Where neither is found, `check` skips this pass
rather than failing, because the font checks are worth having on their own.

PRESS_PYTHON, PRESS_PDFTOPPM, PRESS_PDFINFO and PRESS_PDFTOCAIRO name each
executable directly, for the same reason PRESS_PDFTOTEXT exists: on Windows PATH is
not the contributor's to order.
"""
import math, os, re, sys, tempfile, pathlib

# drawn.py is found beside this file, whatever Python is told of paths, and leaves no bytecode in
# press's folder, which a repository holds.
sys.dont_write_bytecode = True
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import drawn
from drawn import FINDING, die

DPI = 150

# The third poppler binary, and the one PRESS_PDFTOTEXT / PRESS_PDFFONTS forgot.
# Same reasoning as those two: on Windows a contributor cannot order PATH, so the
# lever has to be the executable's name. Unlike the other two this is an ABSENCE
# problem rather than a wrong-implementation one — Git for Windows bundles Xpdf's
# pdftotext but no pdftoppm at all — so there is nothing to assert against, only
# something to find.
PDFTOPPM = os.environ.get("PRESS_PDFTOPPM") or "pdftoppm"
PDFINFO = os.environ.get("PRESS_PDFINFO") or "pdfinfo"

# What the pass exits with where a page has a bleed and check says, in PRESS_UNDRAWN, that a build
# has nothing to draw it with: skipped, which is neither a finding nor a page audited.
UNDRAWN = 4

# Pages are rendered BATCH at a time and each raster is deleted once measured, so the
# temporary space stays flat: at 150 dpi a Letter page is about 2 MB, and rendering a
# 300-page book in one call took over 600 MB before the first page was looked at.
BATCH = 25

def page_count(pdf):
    """The root page tree's /Count, as report.sh reads it; None if it cannot be found."""
    counts = re.findall(rb"/Type\s*/Pages\s*/Count\s*(\d+)", pathlib.Path(pdf).read_bytes())
    return max(int(c) for c in counts) if counts else None

def render(pdf, tmp, first=None, last=None):
    """Render pages first..last (all of them without a range) to tmp, in page order."""
    span = ["-f", str(first), "-l", str(last)] if first else []
    drawn.run(PDFTOPPM, "PRESS_PDFTOPPM", ["-r", str(DPI), "-gray", *span, pdf, f"{tmp}/p"], pdf,
              "render")
    # pdftoppm numbers files by page, padded to the document's page count.
    return sorted(pathlib.Path(tmp).glob("p-*.pgm"),
                  key=lambda f: int(re.search(r"(\d+)\.pgm$", f.name).group(1)))

def pages(pdf, tmp):
    """(page number, raster) for every page, each raster removed once the caller is done."""
    count = page_count(pdf)
    spans = ([(a, min(a + BATCH - 1, count)) for a in range(1, count + 1, BATCH)]
             if count else [(None, None)])
    for first, last in spans:
        for f in render(pdf, tmp, first, last):
            yield int(re.search(r"(\d+)\.pgm$", f.name).group(1)), f
            f.unlink()

def read_pgm(path):
    d = path.read_bytes()
    fields, i = [], 0
    while len(fields) < 4:
        while d[i:i+1].isspace(): i += 1
        if d[i:i+1] == b"#":
            while d[i:i+1] not in (b"\n", b""): i += 1
            continue
        j = i
        while not d[j:j+1].isspace(): j += 1
        fields.append(d[i:j]); i = j
    return int(fields[1]), int(fields[2]), d[i+1:]

# The least a pixel of paper is. White is 255, and poppler rounds it down where the edge of a white
# picture, a logo's margin, crosses a pixel: to 254, and to 253 at a corner in a build for newer
# processors, Ubuntu's amd64v3, and no lower wherever the picture stands and however many lie on
# one another. press's palest tint, paper-tint, renders at 247 and its others from 235 to 240, and
# a band of any of them clips at the edge as a rule does; an anti-aliased edge is ink too.
WHITE = 253

def clearance(path):
    w, h, px = read_pgm(path)
    minx, maxx, miny, maxy = w, -1, h, -1
    for y in range(h):
        row = px[y*w:(y+1)*w]
        xs = [x for x, v in enumerate(row) if v < WHITE]
        if xs:
            miny = min(miny, y); maxy = y
            minx = min(minx, xs[0]); maxx = max(maxx, xs[-1])
    if maxx < 0:
        return None                      # blank page, nothing to clip
    return {"top": miny / DPI, "bottom": (h-1-maxy) / DPI,
            "left": minx / DPI, "right": (w-1-maxx) / DPI}

EDGES = ("top", "bottom", "left", "right")

def floors(arg):
    """The floor at each edge, in inches: one number for all four, or four, comma-separated, for
    the top, bottom, left and right."""
    values = [float(v) for v in arg.split(",")]
    if len(values) == 1:
        values *= 4
    if len(values) != 4:
        die(f"press: {pathlib.Path(sys.argv[0]).name} takes one floor or four, top, bottom, left "
            f"and right; got {arg}")
    return dict(zip(EDGES, values))

def bleeds(pdf):
    """{page: (width, height, the bleed at each edge)}, in inches, for each page whose sheet runs
    past its cut: the sheet its MediaBox, the cut its TrimBox. typst writes the same box for both
    where a page has no bleed."""
    out = drawn.run(PDFINFO, "PRESS_PDFINFO", ["-box", "-f", "1", "-l", "999999", pdf], pdf,
                    "read the boxes of").decode("latin-1")
    boxes = {}
    for n, name, *sides in re.findall(
            r"^Page +(\d+) (MediaBox|TrimBox): +(\S+) +(\S+) +(\S+) +(\S+)", out, re.M):
        boxes.setdefault(int(n), {})[name] = [float(v) / 72 for v in sides]
    if not boxes:
        die(f"press: {PDFINFO} gave no page's boxes for {pdf}\n"
            f"       set PRESS_PDFINFO to poppler's pdfinfo if it is not on PATH")
    found = {}
    for n, b in boxes.items():
        (x0, y0, x1, y1), (cx0, cy0, cx1, cy1) = b["MediaBox"], b["TrimBox"]
        bleed = {"top": y1 - cy1, "bottom": cy0 - y0, "left": cx0 - x0, "right": x1 - cx1}
        if max(bleed.values()) > HAIR:
            found[n] = (x1 - x0, y1 - y0, bleed)
    return found

# Less than a print shop or a printer places a sheet to: a thing this near the sheet's edge reaches
# it, and one this near its floor clears it.
HAIR = 0.005

def inked(raster, sheet, box, edge, depth):
    """How far from the sheet's edge the first ink in the box is, in inches, looking no further in
    than depth; None where the box holds none there."""
    w, h, px = raster
    x0, x1 = max(0, math.floor(box[0] * DPI)), min(w, max(math.ceil(box[1] * DPI), 1))
    y0, y1 = max(0, math.floor(box[2] * DPI)), min(h, max(math.ceil(box[3] * DPI), 1))
    x0, y0 = min(x0, x1 - 1), min(y0, y1 - 1)
    across = edge in ("top", "bottom")
    steps = range(y0, y1) if across else range(x0, x1)
    size = sheet[1 if across else 0] * DPI
    far = edge in ("bottom", "right")
    for i in reversed(steps) if far else steps:
        d = (size - (i + 1) if far else i) / DPI
        if d > depth:
            return None
        row = px[i * w + x0:i * w + x1] if across else px[y0 * w + i:(y1 - 1) * w + i + 1:w]
        if row.strip(bytes(range(WHITE, 256))):
            return d
    return None

def near_cut(things, raster, sheet, bleed, floor):
    """{(edge, whether it is text): how far inside the cut}, the nearest of each a page draws nearer
    than the floor and not through the bleed; less than nothing is past the cut."""
    w, h = sheet
    near = {}
    for text, b in things:
        x0, x1, y0, y1 = b = [v / 72 for v in b]
        if x1 < 0 or y1 < 0 or x0 > w or y0 > h:
            continue                     # off the sheet whole: check's off-page pass reads for text
        for edge, d in (("top", y0), ("bottom", h - y1), ("left", x0), ("right", w - x1)):
            limit = bleed[edge] + floor[edge]
            if d > limit - HAIR or (not text and bleed[edge] > HAIR and d <= HAIR):
                continue
            ink = inked(raster, sheet, b, edge, limit)
            if ink is None or max(d, ink) > limit - HAIR:
                continue
            inside = max(d, ink) - bleed[edge]
            near[edge, text] = min(inside, near.get((edge, text), inside))
    return near

def cut_findings(near, bleed, floor):
    """What each finding near_cut makes says, after the page it is on."""
    for edge in EDGES:
        inside = near.get((edge, False))
        if inside is not None and inside < -HAIR:
            yield (f"has ink that stops {-inside:.2f}in past its {edge} cut, short of the "
                   f"{inches(bleed[edge])} bleed: a cut that wanders shows the paper beside it")
        elif inside is not None:
            why = ("that does not run through the bleed" if bleed[edge] > HAIR
                   else "where it has no bleed")
            yield (f"has ink {abs(inside):.2f}in inside its {edge} cut {why}, and it is set to keep "
                   f"{inches(floor[edge])} clear: a cut that wanders reaches it")
        inside = near.get((edge, True))
        if inside is not None and inside < -HAIR:
            yield f"has text past its {edge} cut, which cuts it off"
        elif inside is not None:
            yield (f"has text {abs(inside):.2f}in inside its {edge} cut, and it is set to keep "
                   f"{inches(floor[edge])} clear: a cut that wanders reaches it")

def inches(v):
    return f"{v:.3f}".rstrip("0").rstrip(".") + "in"

def main():
    # A third argument names the PDF in findings, when the one read is a copy of it: check reads
    # a copy with its scans hidden (lib/parts.typ's scan()), and reports against the document's PDF.
    pdf, floor = sys.argv[1], floors(sys.argv[2])
    name = sys.argv[3] if len(sys.argv) > 3 else pdf
    rc = 0
    with tempfile.TemporaryDirectory() as tmp:
        cut = bleeds(pdf)
        if cut and os.environ.get("PRESS_UNDRAWN"):
            return UNDRAWN
        for n, page in pages(pdf, tmp):
            if n in cut:
                w, h, bleed = cut[n]
                # The first of a run of pages of one size: the run is read at once.
                if cut.get(n - 1, ())[:2] != (w, h):
                    last = n
                    while cut.get(last + 1, ())[:2] == (w, h):
                        last += 1
                    things = drawn.things_by_page(pdf, tmp, n, last)
                near = near_cut(next(things), read_pgm(page), (w, h), bleed, floor)
                for finding in cut_findings(near, bleed, floor):
                    print(f"press: {name} page {n} {finding}", file=sys.stderr)
                    rc = FINDING
                continue
            c = clearance(page)
            if c is None:
                continue
            for edge in EDGES:
                # The pixel an edge falls in is inked whole or in part, so ink is inside its floor
                # only where that pixel is, whole: a band drawn to its floor is right.
                if c[edge] + 1 / DPI <= floor[edge]:
                    print(f"press: {name} page {n} has ink {c[edge]:.2f}in from its {edge} edge, "
                          f"inside the {floor[edge]:.2f}in band it is set for: a printer with that "
                          f"band clips it at actual size", file=sys.stderr)
                    rc = FINDING
    return rc

if __name__ == "__main__":
    try:
        sys.exit(main())
    except SystemExit:
        raise
    except Exception as e:                    # a crash is the pass failing to run, never a finding
        die(f"press: {pathlib.Path(sys.argv[0]).name} failed: {e!r}")
