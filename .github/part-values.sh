#!/bin/sh
# part-values.sh — each value a part draws with is an argument, which reaches what it draws: a
# part given one draws otherwise than with its defaults, a colour it was given where it says it
# draws it, as text, a fill or a stroke. One of press's colours given is drawn as the calibration
# sets it, and a colour of the document's own as given, and a heading part in a section's colour
# where its fill is auto; a line given thinner than the calibration's floor is drawn at it, and one
# given as none is not drawn, by any part in lib/ that takes a line; a value given two ways, as a
# sheet's padding given by axis and given by side, press's where it leaves one out, is drawn the
# same; and each glyph a part sets on a fill of the document's own reads 4.5:1 on it. A link a
# document's own link-note draws, under a template that installs link-note too, is drawn once, as
# the template alone draws it. A template given a value it sets its head with draws its head
# otherwise than with its defaults, and a list of sources given one it draws its label with draws
# otherwise, a colour where it sets its label.
#
#   sh .github/part-values.sh
#
# Run by CI on press's typst and on the oldest toolchain, with a Python. .github/part-values.typ
# sets each case on a page of its own, under press's own calibration, an ink of 6, a fill of 1.5
# and rules of 1pt, and records what each page draws; each page is read as typst writes it as
# SVG, where each glyph's fill and each shape's fill, stroke and width name what it draws, and
# two pages are compared by what each draws where. .github/part-values-alone.typ sets each
# template's head, and a list of sources, in a document of its own, with its defaults and with
# each value given.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "part-values: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}

mkdir "$tmp/alone"
for given in brief:none brief:gap brief:gutter recipe:none recipe:gap letter:none \
    letter:letterhead resume:none resume:headline-size resume:contact-size resume:contact-fill \
    resume:dot-fill resume:rule-stroke resume:no-rule-stroke sources:none sources:color \
    sources:caps sources:label-size sources:label-weight sources:label-tracking sources:gap; do
    typst compile --root . --font-path fonts --ignore-system-fonts --format svg \
        --input part="${given%%:*}" --input arg="${given#*:}" \
        .github/part-values-alone.typ "$tmp/alone/${given%%:*}-${given#*:}-{p}.svg"
done

for cal in own ink-6 fill-1.5 rule-1; do
    mkdir "$tmp/$cal"
    typst compile --root . --font-path fonts --ignore-system-fonts --format svg \
        --input calibration="$cal" .github/part-values.typ "$tmp/$cal/{0p}.svg"
    typst eval --root . --font-path fonts --ignore-system-fonts --input calibration="$cal" \
        --in .github/part-values.typ "query(<part-value>).map(m => m.value)" 2>/dev/null > "$tmp/$cal.json"
    # shellcheck disable=SC2046 # the pages drawn alone, given once, with press's own calibration
    verdict=$("$py" - "$tmp/$cal" "$tmp/$cal.json" $([ "$cal" != own ] || echo "$tmp/alone") \
        <<'SVG'
import glob, json, os, re, sys
import xml.etree.ElementTree as ET
pages, records = sys.argv[1:3]
alone = sys.argv[3] if len(sys.argv) > 3 else None
svg = {int(os.path.basename(n)[:-4]): open(n).read() for n in glob.glob(pages + "/*.svg")}
# What a page draws and where, in the order it draws it: each glyph, shape and link with its
# attributes and where it lands on the page. typst sets a frame it shares with another page in a
# group of its own, and one it does not inline in its parent's, so two pages that draw the same
# can differ as text; they are compared by this instead.
def times(a, b):
    return (a[0] * b[0] + a[2] * b[1], a[1] * b[0] + a[3] * b[1], a[0] * b[2] + a[2] * b[3],
            a[1] * b[2] + a[3] * b[3], a[0] * b[4] + a[2] * b[5] + a[4],
            a[1] * b[4] + a[3] * b[5] + a[5])
def transform(t):
    m = (1, 0, 0, 1, 0, 0)
    for op, args in re.findall(r"([a-z]+)\(([^)]*)\)", t or ""):
        v = [float(n) for n in args.replace(",", " ").split()]
        if op == "translate":
            m = times(m, (1, 0, 0, 1, v[0], v[1] if len(v) > 1 else 0))
        elif op == "matrix":
            m = times(m, tuple(v))
        else:
            sys.exit("part-values.sh reads no SVG transform %s(), which typst wrote" % op)
    return m
def drawing(text):
    out = []
    def walk(el, m):
        tag = el.tag.rsplit("}", 1)[-1]
        if tag in ("defs", "symbol", "linearGradient", "radialGradient", "clipPath"):
            return
        m = times(m, transform(el.get("transform")))
        if tag in ("use", "path", "rect", "image"):
            at = times(m, (1, 0, 0, 1, float(el.get("x", 0)), float(el.get("y", 0))))
            attrs = sorted((k, v) for k, v in el.attrib.items() if k not in ("transform", "x", "y"))
            out.append((tag, tuple(attrs), tuple(round(v, 3) for v in at)))
        elif tag == "a":
            out.append((tag, tuple(sorted(el.attrib.items()))))
        for child in el:
            walk(child, m)
    walk(ET.fromstring(text), (1, 0, 0, 1, 0, 0))
    return out
def flat(page): return drawing(svg[page])
def lin(v): return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
def lum(h): return sum(w * lin(int(h[i:i + 2], 16) / 255)
                       for w, i in zip((0.2126, 0.7152, 0.0722), (0, 2, 4)))
def on(c, ground): return (lum(ground) + 0.05) / (lum(c) + 0.05)
# How thick a path drawn of straight lines alone is across its narrower side, or none for one
# with a curve: typst draws a block's side, `stroke: (left: …)`, as a filled rectangle that thick.
def thickness(d):
    x = y = 0.0
    xs, ys = [0.0], [0.0]
    for op, args in re.findall(r"([A-Za-z])([^A-Za-z]*)", d):
        n = [float(v) for v in args.split()]
        if op in "Zz":
            continue
        if op not in "MmLlHhVv":
            return None
        step = {"H": 1, "h": 1, "V": 1, "v": 1}.get(op, 2)
        for i in range(0, len(n), step):
            if op in "Mm" + "Ll":
                x, y = (x + n[i], y + n[i + 1]) if op.islower() else (n[i], n[i + 1])
            elif op in "Hh":
                x = x + n[i] if op == "h" else n[i]
            else:
                y = y + n[i] if op == "v" else n[i]
            xs.append(x)
            ys.append(y)
    return min(max(xs) - min(xs), max(ys) - min(ys))
# What a page draws: its glyphs' colours, its fills', its lines' and their widths. A line is a
# path's stroke, or a filled path no thicker than 3pt across, as typst draws a block's side.
def drawn(page):
    s = svg[page]
    out = {"text": set(re.findall(r'<use [^>]*\bfill="#([0-9a-f]{6})"', s)),
           "fill": set(), "stroke": set(), "widths": []}
    for m in re.finditer(r"<path ([^>]*)>", s):
        attrs = dict(re.findall(r'([a-z-]+)="([^"]*)"', m.group(1)))
        if attrs.get("stroke", "none").startswith("#"):
            out["stroke"].add(attrs["stroke"][1:])
            out["widths"].append(float(attrs.get("stroke-width", 1)))
        if attrs.get("fill", "none").startswith("#") and attrs["fill"] != "#ffffff":
            across = thickness(attrs.get("d", ""))
            if across is not None and across <= 3:
                out["stroke"].add(attrs["fill"][1:])
                out["widths"].append(across)
            else:
                out["fill"].add(attrs["fill"][1:])
    return out
def no(why): print(why); sys.exit()
records = json.load(open(records))
cases = {}
for r in records:
    if r["kind"] == "case":
        cases.setdefault((r["part"], r["arg"]), {})[r["variant"]] = r
ruled = set()
for (part, arg), v in cases.items():
    name = "%s(%s:)" % (part, arg)
    default, given = v["default"]["page"], v["given"]["page"]
    if flat(default) == flat(given):
        no("%s draws the same as %s's defaults" % (name, part))
    mag = v["given"]["colour"]
    if any(mag in drawn(default)[k] for k in ("text", "fill", "stroke")):
        no("%s's defaults draw #%s already" % (part, mag))
    if arg.endswith("stroke"):
        ruled.add((part, arg))
        bare, side = v["none"]["page"], v["no side"]["page"]
        if flat(bare) != flat(side):
            no("%s given none draws otherwise than given no side" % name)
        if len(drawn(bare)["widths"]) >= len(drawn(given)["widths"]):
            no("%s given none still draws its line" % name)
    for where in v["given"]["where"]:
        if mag not in drawn(given)[where]:
            no("%s given #%s draws it as no %s" % (name, mag, where))
for r in records:
    name = r.get("name") or "%s(%s:)" % (r["part"], r.get("arg", "fill"))
    d = drawn(r["page"])
    if r["kind"] == "colour":
        if r["colour"] not in d[r["where"]]:
            no("%s draws no %s in #%s, as the calibration sets it or as given"
               % (name, r["where"], r["colour"]))
        if r["was"] and r["was"] in d[r["where"]]:
            no("%s draws #%s, which the calibration sets as #%s" % (name, r["was"], r["colour"]))
    elif r["kind"] == "width":
        if not d["widths"] or min(d["widths"]) < r["floor"] - 0.0005:
            no("%s draws a line %spt wide, under the calibration's floor, %spt"
               % (name, min(d["widths"], default=0), r["floor"]))
    elif r["kind"] == "on-fill":
        if r["fill"] not in d["fill"]:
            no("%s draws no fill in #%s, as given" % (name, r["fill"]))
        if not d["text"]:
            no("%s sets no text on its fill" % name)
        for c in d["text"]:
            if on(c, r["fill"]) < 4.5 - 0.0005:
                no("%s sets text in #%s at %.2f:1 on its fill, #%s, under 4.5:1"
                   % (name, c, on(c, r["fill"]), r["fill"]))
once = {r["variant"]: r["page"] for r in records if r["kind"] == "once"}
if len(once) != 2 or flat(once["template"]) != flat(once["document"]):
    no("a link a document's own link-note draws, under a template that installs link-note, is "
       "drawn otherwise than the template alone draws it")
same = {}
for r in records:
    if r["kind"] == "same":
        same.setdefault(r["pair"], {})[r["variant"]] = r["page"]
if not same:
    no("no part was given a value two ways")
for pair, v in same.items():
    if flat(v["one"]) != flat(v["other"]):
        no("%s draw otherwise, given the same value" % pair)
# A template or a list of sources drawn alone, given a value, against its defaults: each page 1,
# named <part>-<value>-1.svg, and <part>-none-1.svg for the defaults. A colour given, #e4007c,
# is a colour it sets text in.
heads = 0
if alone:
    page = {os.path.basename(n)[:-6]: open(n).read() for n in glob.glob(alone + "/*-1.svg")}
    for name, text in sorted(page.items()):
        part, arg = name.split("-", 1)
        if arg != "none":
            heads += 1
            if drawing(text) == drawing(page[part + "-none"]):
                no("%s(%s:) draws the same as %s's defaults" % (part, arg, part))
            glyphs = re.findall(r'<use [^>]*\bfill="#([0-9a-f]{6})"', text)
            if (arg in ("color", "letterhead", "contact-fill", "dot-fill")
                    and "e4007c" not in glyphs):
                no("%s(%s:) given #e4007c sets no text in it" % (part, arg))
    if heads == 0:
        no("nothing drawn alone was given a value")
    # Each line a part in lib/ takes is among them, a template's own drawn alone: a part drawn in
    # several ways has a case for each, named <part>-<way>.
    for file in glob.glob("lib/*.typ"):
        for m in re.finditer(r"^#let ([a-z][a-z-]*)\((.*?)\) = ", open(file).read(), re.M | re.S):
            for arg in re.findall(r"(?:^|[\s(,])((?:[a-z]+-)*stroke): ", m.group(2)):
                if not any(a == arg and (p + "-").startswith(m.group(1) + "-") for p, a in ruled) \
                        and "%s-no-%s" % (m.group(1), arg) not in page:
                    no("%s(%s:) is not given none" % (m.group(1), arg))
checked = sum(1 for r in records if r["kind"] in ("colour", "width", "on-fill"))
changed = sum(1 for r in records if r["kind"] == "colour" and r["was"])
print("ok %d %d %d %d" % (len(cases), checked, changed, heads))
SVG
)
    case $verdict in
        ok\ *) ;;
        *) fail "given $cal, $verdict" ;;
    esac
    # shellcheck disable=SC2086 # its words, a field each
    set -- $verdict
    [ "$cal" != own ] || [ "$2" -gt 0 ] || fail "no part was given an argument"
    # Where the calibration darkens press's inks or tints, a colour it changed proves the check.
    case $cal in
        ink-6 | fill-1.5) [ "$4" -gt 0 ] \
            || fail "given $cal, no colour a part was given changes, so the check proves nothing" ;;
    esac
    echo "part-values: given $cal, $3 pages of press's colours, lines and fills, drawn as it sets"
    [ "$cal" != own ] || echo "part-values: $2 cases, a part given one argument, draw what it gives"
    [ "$cal" != own ] || echo "part-values: $5 cases, a template's head or a list of sources drawn" \
        "alone, given one value, draw what it gives"
done
