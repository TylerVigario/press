#!/bin/sh
# part-values.sh — each value a part draws with is an argument, which reaches what it draws: a
# part given one draws otherwise than with its defaults, a colour it was given where it says it
# draws it, as text, a fill or a stroke. One of press's colours given is drawn as the calibration
# sets it, and a colour of the document's own as given, and a heading part in a section's colour
# where its fill is auto; a line given thinner than the calibration's floor is drawn at it; a
# value given two ways, as a sheet's padding given by axis and given by side, press's where it
# leaves one out, is drawn the same; and each glyph a part sets on a fill of the document's own
# reads 4.5:1 on it. A link a document's own link-note draws, under a template that installs
# link-note too, is drawn once, as the template alone draws it.
#
#   sh .github/part-values.sh
#
# Run by CI on press's typst and on the oldest toolchain, with a Python. .github/part-values.typ
# sets each case on a page of its own, under press's own calibration, an ink of 6, a fill of 1.5
# and rules of 1pt, and records what each page draws; each page is read as typst writes it as
# SVG, where each glyph's fill and each shape's fill, stroke and width name what it draws.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "part-values: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}

for cal in own ink-6 fill-1.5 rule-1; do
    mkdir "$tmp/$cal"
    typst compile --root . --font-path fonts --ignore-system-fonts --format svg \
        --input calibration="$cal" .github/part-values.typ "$tmp/$cal/{0p}.svg"
    typst query --root . --font-path fonts --ignore-system-fonts --input calibration="$cal" \
        .github/part-values.typ "<part-value>" --field value 2>/dev/null > "$tmp/$cal.json"
    verdict=$("$py" - "$tmp/$cal" "$tmp/$cal.json" <<'SVG'
import glob, json, os, re, sys
pages, records = sys.argv[1:]
svg = {int(os.path.basename(n)[:-4]): open(n).read() for n in glob.glob(pages + "/*.svg")}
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
for (part, arg), v in cases.items():
    name = "%s(%s:)" % (part, arg)
    default, given = v["default"]["page"], v["given"]["page"]
    if svg[default] == svg[given]:
        no("%s draws the same as %s's defaults" % (name, part))
    mag = v["given"]["colour"]
    if any(mag in drawn(default)[k] for k in ("text", "fill", "stroke")):
        no("%s's defaults draw #%s already" % (part, mag))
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
if len(once) != 2 or svg[once["template"]] != svg[once["document"]]:
    no("a link a document's own link-note draws, under a template that installs link-note, is "
       "drawn otherwise than the template alone draws it")
same = {}
for r in records:
    if r["kind"] == "same":
        same.setdefault(r["pair"], {})[r["variant"]] = r["page"]
if not same:
    no("no part was given a value two ways")
for pair, v in same.items():
    if svg[v["one"]] != svg[v["other"]]:
        no("%s draw otherwise, given the same value" % pair)
checked = sum(1 for r in records if r["kind"] in ("colour", "width", "on-fill"))
changed = sum(1 for r in records if r["kind"] == "colour" and r["was"])
print("ok %d %d %d" % (len(cases), checked, changed))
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
done
