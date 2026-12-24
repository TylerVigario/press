#!/bin/sh
# safety-message.sh — safety-message() sets its signal word in the panel ANSI Z535.4 gives it.
#
#   sh .github/safety-message.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python. The standard is
# ANSI Z535.4-2011 (R2017): DANGER in white on red, WARNING in black on orange, CAUTION in black on
# yellow and NOTICE in italic white on blue (7.2), in capitals (8.1.1) at least 1.5 times as tall as
# the message's (8.2.3); and before the first three, and never before NOTICE (4.14.4), the safety
# alert symbol, a triangle in the letters' colour round a mark in the panel's (7.2.6), standing on
# the letters' line and at least as tall as they are (6.3). Each colour is worked out here from ANSI
# Z535.1-2006's Table 1 and must be the token's, and each word must read 4.5:1 on its panel, both
# as press sets it and under a calibration that darkens the palest panel. .github/safety-message.typ
# sets each word on a page of its own, under each template, and in each case it names; a signal, a
# symbol or words the part does not take must stop the build, naming what it takes.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "safety-message: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}

# build <case> <template>: the document, a page a signal word, at $tmp/<case>-<template>.pdf
build() {
    typst compile --root . --font-path fonts --ignore-system-fonts --input case="$1" \
        --input template="$2" .github/safety-message.typ "$tmp/$1-$2.pdf" 2> "$tmp/err"
}

cat > "$tmp/judge.py" <<'PY'
import re, subprocess, sys

case, pdf, tokens = sys.argv[1:]

# Table 1's standard colours, CIE x, y and Y under illuminant C, taken to D65 by Bradford's matrix
# and to sRGB, a channel sRGB cannot hold at the nearest it can.
TABLE = {"red": (.5959, .3269, 12.00), "orange": (.5510, .4214, 30.05),
         "yellow": (.4562, .4788, 59.10), "blue": (.1691, .1744, 9.00)}
def mul(m, v): return [sum(a * b for a, b in zip(r, v)) for r in m]
def srgb(x, y, Y):
    brad = [[.8951, .2664, -.1614], [-.7502, 1.7135, .0367], [.0389, -.0685, 1.0296]]
    back = [[.9869929, -.1470543, .1599627], [.4323053, .5183603, .0492912],
            [-.0085287, .0400428, .9684867]]
    lin = [[3.2404542, -1.5371385, -.4985314], [-.969266, 1.8760108, .041556],
           [.0556434, -.2040259, 1.0572252]]
    Y /= 100
    c, d = mul(brad, [.98074, 1, 1.18232]), mul(brad, [.95047, 1, 1.08883])
    v = mul(brad, [x * Y / y, Y, (1 - x - y) * Y / y])
    v = mul(lin, mul(back, [a * q / p for a, p, q in zip(v, c, d)]))
    v = [12.92 * a if a <= .0031308 else 1.055 * a ** (1 / 2.4) - .055 for a in v]
    return [round(255 * min(1, max(0, a))) for a in v]
def lum(c):
    v = [a / 255 for a in c]
    v = [a / 12.92 if a <= .04045 else ((a + .055) / 1.055) ** 2.4 for a in v]
    return .2126 * v[0] + .7152 * v[1] + .0722 * v[2]
def contrast(a, b):
    a, b = sorted((lum(a), lum(b)), reverse=True)
    return (a + .05) / (b + .05)
def off(a, b): return max(abs(p - q) for p, q in zip(a, b))
def die(why): sys.exit(why)

own = {n: [int(h[i:i + 2], 16) for i in (0, 2, 4)] for n, h in re.findall(
    r'#let safety-(\w+) = rgb\("#(\w{6})"\)', open(tokens).read())}
if set(own) != set(TABLE): die("tokens.typ names the safety colours " + ", ".join(sorted(own)))
for name, row in TABLE.items():
    if off(srgb(*row), own[name]) > 1:
        die("safety-%s is %s, and Z535.1 gives %s" % (name, own[name], srgb(*row)))

WHITE, BLACK = [255] * 3, [0] * 3
PAGES = (("danger", "red", WHITE, False, True), ("warning", "orange", BLACK, False, True),
         ("caution", "yellow", BLACK, False, True), ("notice", "blue", WHITE, True, False))
WORDS = {"own-words": ("GEFAHR", "WARNUNG", "VORSICHT", "HINWEIS")}
DPI = 600
def run(*a): return subprocess.run(a, check=True, capture_output=True).stdout

for page, (signal, colour, letters, italic, alert) in enumerate(PAGES, 1):
    at = "%s, page %d, " % (signal, page)
    word = WORDS[case][page - 1] if case in WORDS else signal.upper()
    p = str(page)
    boxes = run("pdftotext", "-bbox", "-f", p, "-l", p, pdf, "-").decode()
    # A tracked word's letters may be read with spaces between some of them, so the word is every
    # box on the line above the message.
    boxes = [([float(v) for v in m[:4]], m[4]) for m in re.findall(
        r'xMin="([^"]*)" yMin="([^"]*)" xMax="([^"]*)" yMax="([^"]*)">([^<]*)<', boxes)]
    said = [i for i, (_, t) in enumerate(boxes) if t == "Message"]
    if len(said) != 1: die(at + "prints no message")
    message = boxes[said[0]][0]
    line = [(b, t) for b, t in boxes if 0 < message[1] - b[1] < 40 and b[3] <= message[1] + 6]
    read = "".join(t for _, t in line)
    # A symbol of the document's own goes before every word, printed as it is given.
    want = ("Own" if case == "symbol" else "") + word
    if read != want: die(at + "prints %r in its panel, not %r" % (read, want))

    # The page's pixels at DPI, a band from 60pt above the message to 100pt below its top.
    k = DPI / 72
    skip = max(0, int((message[1] - 60) * k))
    raw = run("pdftoppm", "-f", p, "-l", p, "-r", str(DPI), "-aa", "no", "-aaVector", "no",
              "-x", "0", "-y", str(skip), "-W", str(int(612 * k)), "-H", str(int(160 * k)), pdf)
    head = re.match(rb"P6\s+(\d+)\s+(\d+)\s+255\s", raw)
    w, px = int(head[1]), raw[head.end():]
    def at_px(x, y):
        i = 3 * ((y - skip) * w + x)
        return list(px[i:i + 3])
    # The panel's text, from its first edge to its last: in a script read from the right the symbol
    # is the last thing on it, over the message's end, and the panel is clear at its left.
    rtl = case == "rtl"
    lo = min([message[0]] + [b[0] for b, _ in line])
    hi = max([message[2]] + [b[2] for b, _ in line])
    # Past the text is the panel's own colour.
    x_clear = int((lo - 20 if rtl else hi + 20) * k)
    middle = int((min(b[1] for b, _ in line) + max(b[3] for b, _ in line)) / 2 * k)
    panel = at_px(x_clear, middle)
    if case == "fill":
        if contrast(panel, WHITE) < 1.99:
            die(at + "draws its panel at %.2f:1, under the calibration's 2:1" % contrast(panel, WHITE))
        if contrast(own[colour], WHITE) >= 2 and off(panel, own[colour]) > 1:
            die(at + "changes a panel the calibration does not reach")
    elif off(panel, own[colour]) > 1:
        die(at + "has a panel in %s, not safety-%s, %s" % (panel, colour, own[colour]))
    top = middle
    while off(at_px(x_clear, top - 1), panel) <= 1: top -= 1
    foot = middle
    while off(at_px(x_clear, foot + 1), panel) <= 1: foot += 1

    # Everything drawn on the panel, column by column: letters in one colour and nothing else.
    marks = {}
    for y in range(top, foot + 1):
        for x in range(int(lo * k) - 4, int((hi + 2) * k)):
            c = at_px(x, y)
            if off(c, panel) > 1: marks.setdefault(x, []).append((y, c))
    odd = [c for col in marks.values() for _, c in col if off(c, letters) > 1]
    if odd: die(at + "draws %s on its panel, not its letters' %s" % (odd[0], letters))
    if contrast(letters, panel) < 4.5:
        die(at + "sets its word at %.2f:1 on its panel" % contrast(letters, panel))
    groups, last = [], None
    for x in sorted(marks):
        if last is None or x > last + 1: groups.append([])
        groups[-1].append(x)
        last = x
    if rtl: groups.reverse()
    def span(g): return (min(marks[x][0][0] for x in g), max(marks[x][-1][0] for x in g))

    # The letters, by poppler's font for the word, and their height, a capital's.
    fonts = run("pdftohtml", "-xml", "-i", "-stdout", "-f", p, "-l", p, pdf).decode()
    style = "<i>" in "".join(l for l in fonts.splitlines() if "Message" not in l and
                             re.sub(r"<[^>]*>|\s", "", l).endswith(word[-3:]))
    if style != italic: die(at + "sets its word %s" % ("upright" if italic else "in italic"))
    capital = span(groups[-1])
    cap = capital[1] - capital[0] + 1
    left = int(message[0] * k)
    # The message's M: the first run of rows under the panel with ink at the message's left.
    dark = [y for y in range(foot + 2, foot + 400)
            if any(lum(at_px(x, y)) < .2 for x in range(left, left + int(6 * k)))]
    small = next(i for i, y in enumerate(dark + [None]) if i and y != dark[i - 1] + 1)
    if cap < 1.49 * small: die(at + "sets its word %.2f times its message's height" % (cap / small))

    # The alert symbol: the first thing on the panel, wider than it is tall by an equilateral
    # triangle's 2/sqrt(3), narrowing to its top, its mark the panel's own colour inside it.
    first = groups[0]
    y0, y1 = span(first)
    tall, wide = y1 - y0 + 1, len(first)
    def row(y): return [x for x in first if any(q == y for q, _ in marks[x])]
    rows = [row(y0 + int(tall * f)) for f in (.15, .5, .85)]
    widths = [r[-1] - r[0] + 1 if r else 0 for r in rows]
    triangle = 1.05 < wide / tall < 1.25 and widths[0] < .5 * widths[1] < .5 * widths[2]
    if triangle != (alert and case not in ("bare", "symbol")):
        die(at + ("draws a triangle before its word" if triangle else "draws no alert symbol"))
    if triangle:
        # The mark's stroke, halfway down, and its dot, below: each a gap in the middle of its row.
        for part, r in (("stroke", rows[1]), ("dot", rows[2])):
            gap = [x for x in range(r[0], r[-1]) if x not in r]
            if not gap: die(at + "draws its alert symbol's mark with no " + part)
            if abs(gap[0] + gap[-1] - first[0] - first[-1]) > 4:
                die(at + "draws its alert symbol's mark off its middle, its %s" % part)
        if abs(y1 - capital[1]) > 2: die(at + "draws its alert symbol off its letters' line")
        if tall < cap: die(at + "draws its alert symbol shorter than its letters")
PY

judge() {
    why=$("$py" "$tmp/judge.py" "$1" "$tmp/$1-$2.pdf" lib/tokens.typ 2>&1) || fail "$1 under $2: $why"
}
for template in base brief letter recipe resume; do
    build words "$template" || { cat "$tmp/err" >&2; fail "the words do not build under $template"; }
    judge words "$template"
done
for case in own-words fill rtl bare symbol; do
    build "$case" base || { cat "$tmp/err" >&2; fail "$case does not build"; }
    judge "$case" base
done
# refused <case> <what the message names>
refused() {
    ! build "$1" base || fail "$1 builds"
    grep -qF "$2" "$tmp/err" || { cat "$tmp/err" >&2; fail "$1 stops the build without saying: $2"; }
}
refused bad-signal 'safety-message(signal) expects "danger", "warning", "caution" or "notice"; got "warn"'
refused bad-symbol 'safety-message(symbol:) takes auto, none or content; got "triangle"'
refused bad-words 'safety-message(words:) takes danger:, warning:, caution:, notice:; warning: is missing'
echo "safety-message: each signal word is set in the panel ANSI Z535.4 gives it, under every template"
