"""What a page draws, read from the SVG poppler's pdftocairo writes of it: for the audit's two
passes, line-overlap.py and ink-margin.py, which import it from beside them.

The SVG keeps what a picture of the page discards: each glyph, shape and image is drawn apart, at
its own place, whatever is drawn over or under it.
"""
import math, os, pathlib, re, subprocess, sys

# A finding exits 3, a status Python never gives of its own accord: it exits 1 for an exception
# nothing caught and for a script it cannot parse, as a Python older than this file's syntax
# does, and 2 when it cannot open the script. check reads only 3 as a finding, so a Python that
# fails before a line of the pass runs is never a finding a document has accepted.
FINDING = 3


def die(msg):
    """The pass could not run: exit 2, apart from FINDING, so check never takes a missing or
    broken tool for a finding a document has accepted."""
    print(msg, file=sys.stderr)
    sys.exit(2)


PDFTOCAIRO = os.environ.get("PRESS_PDFTOCAIRO") or "pdftocairo"

# Poppler escapes &, < and > in what it writes, so a parser is correct here and a
# naive split is not. ElementTree is stdlib, which keeps this dependency-free.
import xml.etree.ElementTree as ET


def run(tool, var, args, pdf, what):
    """Run a poppler tool on the PDF, and give what it prints, or say why it could not run."""
    try:
        return subprocess.run([tool, *args], check=True, stdout=subprocess.PIPE,
                              stderr=subprocess.DEVNULL).stdout
    except FileNotFoundError:
        # Without this the failure is a bare Python traceback ending in "[WinError 2] The system
        # cannot find the file specified", which names neither the missing tool nor the remedy.
        die(f"press: the audit needs poppler; {tool} not found\n"
            f"       set {var} to poppler's binary if it is not on PATH")
    except OSError as e:
        # FOUND but not runnable. Aiming PRESS_PDFTOTEXT at a shell script on
        # Windows raises WinError 193 rather than FileNotFoundError, and the bare
        # traceback for that names CreateProcess instead of the variable that
        # caused it. Measured while testing the branch above.
        die(f"press: {tool} could not be run ({e})\n"
            f"       {var} must name an executable, not a script")
    except subprocess.CalledProcessError:
        die(f"press: {tool} could not {what} {pdf}")


def parse(text, tool, var, what):
    """XML a poppler tool wrote, or say it is not usable."""
    try:
        return ET.fromstring(text)
    except ImportError:
        # Importing ElementTree always succeeds; a Python built without expat fails here,
        # at the first parse, and its traceback would name neither the check nor a remedy.
        # The pass did not run, which is not a page with nothing on it: exit 2, never 0.
        die("press: the audit needs a python with an XML parser (expat); this one has none:\n"
            "       set PRESS_PYTHON to one that has")
    except ET.ParseError as e:
        # A truncated or non-XML answer means the binary is not producing what it
        # should, which is a tooling fault rather than a document one. A bare
        # ParseError traceback names neither the cause nor the remedy.
        die(f"press: {tool} did not return usable {what} ({e})\n"
            f"       set {var} to poppler's {pathlib.Path(tool).stem} if it is not on PATH")


SVG = "{http://www.w3.org/2000/svg}"
HREFS = ("{http://www.w3.org/1999/xlink}href", "href")
NUM = r"[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?"
IDENTITY = (1.0, 0.0, 0.0, 1.0, 0.0, 0.0)
# Not drawn where they stand: definitions, clips, masks and paints are drawn only through a
# reference, and a glyph only through a <use>.
UNDRAWN = {"defs", "clipPath", "mask", "pattern", "symbol", "marker", "linearGradient",
           "radialGradient", "style", "title", "desc", "metadata"}


def svg(pdf, tmp, *options):
    """pdftocairo's SVG of the PDF, parsed. It draws every page on a sheet of the first one's size,
    a larger page shrunk to fit it."""
    out = pathlib.Path(tmp) / "page.svg"
    run(PDFTOCAIRO, "PRESS_PDFTOCAIRO", ["-svg", *options, pdf, str(out)], pdf, "draw as SVG")
    root = parse(out.read_text(encoding="utf-8", errors="replace"), PDFTOCAIRO,
                 "PRESS_PDFTOCAIRO", "SVG")
    out.unlink()
    return root


def pages(root):
    """Each page's element: cairo writes a document of more than one page as a pageSet of them."""
    return list(root.iter(SVG + "page")) or [root]


def mul(m, n):
    """m after n, as SVG composes a transform list: the point goes through n, then m."""
    a, b, c, d, e, f = m
    A, B, C, D, E, F = n
    return (a * A + c * B, b * A + d * B, a * C + c * D, b * C + d * D,
            a * E + c * F + e, b * E + d * F + f)


def at(m, x, y):
    return (m[0] * x + m[2] * y + m[4], m[1] * x + m[3] * y + m[5])


def transform(s):
    """An SVG transform list, as one matrix."""
    m = IDENTITY
    for name, args in re.findall(r"(\w+)\s*\(([^)]*)\)", s or ""):
        v = [float(x) for x in re.findall(NUM, args)]
        if name == "matrix" and len(v) == 6:
            n = tuple(v)
        elif name == "translate" and v:
            n = (1, 0, 0, 1, v[0], v[1] if len(v) > 1 else 0)
        elif name == "scale" and v:
            n = (v[0], 0, 0, v[1] if len(v) > 1 else v[0], 0, 0)
        elif name == "rotate" and v:
            r = math.radians(v[0])
            n = (math.cos(r), math.sin(r), -math.sin(r), math.cos(r), 0, 0)
            if len(v) == 3:
                n = mul(mul((1, 0, 0, 1, v[1], v[2]), n), (1, 0, 0, 1, -v[1], -v[2]))
        elif name == "skewX" and v:
            n = (1, 0, math.tan(math.radians(v[0])), 1, 0, 0)
        elif name == "skewY" and v:
            n = (1, math.tan(math.radians(v[0])), 0, 1, 0, 0)
        else:
            die(f"press: {PDFTOCAIRO} drew a transform the audit does not read: {name}({args})")
        m = mul(m, n)
    return m


def outlines(d):
    """Each of a path's outlines, as points: each segment's ends, and three points along each
    curve, a closed one ending where it began. cairo writes absolute M, L, C and Z; the rest of
    SVG's path commands are read too."""
    toks = re.findall(r"[A-Za-z]|" + NUM, d)
    out, pts, i, cmd = [], [], 0, None
    x = y = sx = sy = 0.0

    def take(n):
        nonlocal i
        v = [float(t) for t in toks[i:i + n]]
        i += n
        return v if len(v) == n else None

    def along(ctrl):
        # A Bézier curve's points at a quarter, a half and three quarters of the way: its
        # control points weighed by the Bernstein polynomials, 1 2 1 for a quadratic and
        # 1 3 3 1 for a cubic.
        k = len(ctrl) - 1
        weights = (1, 2, 1) if k == 2 else (1, 3, 3, 1)
        for t in (0.25, 0.5, 0.75):
            pts.append(tuple(sum(w * (1 - t) ** (k - j) * t ** j * p[a]
                                 for j, (w, p) in enumerate(zip(weights, ctrl))) for a in (0, 1)))
    while i < len(toks):
        if toks[i].isalpha():
            cmd = toks[i]
            i += 1
            if cmd in "Zz":
                if (x, y) != (sx, sy):
                    pts.append((sx, sy))
                x, y = sx, sy
            continue
        if cmd is None:
            i += 1
            continue
        ox, oy = (x, y) if cmd.islower() else (0.0, 0.0)
        c = cmd.upper()
        n = {"M": 2, "L": 2, "T": 2, "H": 1, "V": 1, "C": 6, "S": 4, "Q": 4, "A": 7}.get(c)
        v = take(n) if n else None
        if v is None:
            break
        if c == "M" and pts:
            out.append(pts)
            pts = []
        if c == "H":
            x = ox + v[0]
        elif c == "V":
            y = oy + v[0]
        elif c == "C":
            along([(x, y), (ox + v[0], oy + v[1]), (ox + v[2], oy + v[3]), (ox + v[4], oy + v[5])])
            x, y = ox + v[4], oy + v[5]
        elif c == "Q":
            along([(x, y), (ox + v[0], oy + v[1]), (ox + v[2], oy + v[3])])
            x, y = ox + v[2], oy + v[3]
        else:
            x, y = ox + v[-2], oy + v[-1]
        if c == "M":
            sx, sy = x, y
            cmd = "l" if cmd == "m" else "L"
        pts.append((x, y))
    return out + [pts] if pts else out


def hull(pts):
    """The convex hull, counter-clockwise (Andrew's monotone chain)."""
    pts = sorted(set(pts))
    if len(pts) <= 2:
        return pts

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    lo, hi = [], []
    for p in pts:
        while len(lo) >= 2 and cross(lo[-2], lo[-1], p) <= 0:
            lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(hi) >= 2 and cross(hi[-2], hi[-1], p) <= 0:
            hi.pop()
        hi.append(p)
    return lo[:-1] + hi[:-1]


def box(points):
    xs, ys = [p[0] for p in points], [p[1] for p in points]
    return min(xs), max(xs), min(ys), max(ys)


def glyph_hulls(root):
    """Each glyph's hull by its id, in its own points: cairo draws a glyph once and uses it by id."""
    shapes = {}
    for el in root.iter():
        gid = el.get("id") or ""
        if gid.startswith("glyph") and el.tag in (SVG + "g", SVG + "symbol"):
            base = transform(el.get("transform"))
            pts = []
            for p in el.iter(SVG + "path"):
                m = mul(base, transform(p.get("transform")))
                pts += [at(m, x, y) for o in outlines(p.get("d") or "") for x, y in o]
            shapes[gid] = hull(pts)
    return shapes


def number(el, key, default=0.0):
    v = re.match(NUM, el.get(key) or "")
    return float(v.group()) if v else default


def target(el):
    """The id a <use> draws, and the place it draws it."""
    ref = next((el.get(h) for h in HREFS if el.get(h)), "")[1:]
    return ref, (1, 0, 0, 1, number(el, "x"), number(el, "y"))


def extent(el, m):
    """The points a path, a rect or an image reaches, through m; none for any other element. A
    stroke reaches half its width to each side of its line."""
    tag = el.tag.replace(SVG, "")
    m = mul(m, transform(el.get("transform")))
    if tag in ("rect", "image"):
        x, y, w, h = (number(el, k) for k in ("x", "y", "width", "height"))
        return [at(m, px, py) for px in (x, x + w) for py in (y, y + h)]
    if tag != "path":
        return []
    lines = outlines(el.get("d") or "")
    pts = [at(m, x, y) for o in lines for x, y in o]
    if el.get("stroke", "none") != "none":
        half = number(el, "stroke-width", 1.0) / 2
        ends = half if el.get("stroke-linecap", "butt") != "butt" else 0.0
        for o in lines:
            for (x0, y0), (x1, y1) in zip(o, o[1:]):
                size = math.hypot(x1 - x0, y1 - y0)
                if size == 0:
                    continue
                ux, uy = (x1 - x0) / size, (y1 - y0) / size
                for x, y, way in ((x0, y0, -1), (x1, y1, 1)):
                    for side in (-1, 1):
                        pts.append(at(m, x + way * ends * ux - side * half * uy,
                                      y + way * ends * uy + side * half * ux))
    return pts


def things(top, ids, hulls):
    """(whether it is text, its box) for each glyph, shape and image a page draws, in the page's
    points, each cut to the clips it is drawn through; one a clip hides whole is left out."""
    found = []

    def cut(b, clip):
        return max(b[0], clip[0]), min(b[1], clip[1]), max(b[2], clip[2]), min(b[3], clip[3])

    def add(text, pts, clip):
        if pts:
            b = cut(box(pts), clip)
            # A line has no width of its own, so a box with none is drawn; one clipped away is less.
            if b[0] <= b[1] and b[2] <= b[3]:
                found.append((text, b))

    def walk(el, m, clip, within):
        if el.tag.replace(SVG, "") in UNDRAWN:
            return
        ref = re.search(r"#([^)\"']+)", el.get("clip-path") or "")
        if ref and ref.group(1) in ids:
            own = mul(m, transform(el.get("transform")))
            pts = [p for k in ids[ref.group(1)] for p in extent(k, own)]
            clip = cut(box(pts), clip) if pts else (0, -1, 0, -1)
        if el.tag == SVG + "use":
            ref, place = target(el)
            m = mul(mul(m, transform(el.get("transform"))), place)
            if ref in hulls:
                add(True, [at(m, x, y) for x, y in hulls[ref]], clip)
            elif ref in ids and ref not in within:
                # A group cairo draws by reference, as it does one with an opacity.
                walk(ids[ref], m, clip, within | {ref})
            return
        add(False, extent(el, m), clip)
        m = mul(m, transform(el.get("transform")))
        for k in el:
            walk(k, m, clip, within)
    big = math.inf
    walk(top, IDENTITY, (-big, big, -big, big), frozenset())
    return found


def things_by_page(pdf, tmp, first, last):
    """What each of pages first to last draws, at its true place and size, as things() gives it.
    The pages are of one size. pdftocairo takes a page's size up to whole points and shrinks the
    page to fit its own, so an A4 page's edges would be drawn half a point inside the sheet's; told
    not to shrink, it leaves out whatever is off a sheet of the first page's size."""
    root = svg(pdf, tmp, "-noshrink", "-nocenter", "-f", str(first), "-l", str(last))
    ids, hulls = {el.get("id"): el for el in root.iter() if el.get("id")}, glyph_hulls(root)
    for top in pages(root):
        yield things(top, ids, hulls)
