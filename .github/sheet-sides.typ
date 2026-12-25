// sheet-sides.typ — sheets ruled on some of their sides, for .github/sheet-sides.sh: one for each
// pair of the strokes below, the first given as its `stroke` and the second as its `blank-stroke`,
// each on a page of its own language, English or Hebrew, which --input lang= names. A sheet is a
// head, a row and a blank row, each 20pt tall, of two columns 40pt wide, and draws nothing but its
// rules. Its place, and the sides each stroke names, are a mark the check reads.
#import "/lib.typ": *

#set text(font: face-text, lang: sys.inputs.at("lang", default: "en"))

// Each way a stroke names its sides, and the sides it names: `l` and `r` the paper's, `s` and `e`
// the line's, where it starts and where it ends.
#let ways = (
  (none, ""), (1pt, "lrtb"), (1pt + slate, "lrtb"), ((paint: slate), "lrtb"), ((:), ""),
  ((left: 1pt), "l"), ((right: 1pt), "r"), ((top: 1pt), "t"), ((bottom: 1pt), "b"),
  ((start: 1pt), "s"), ((end: 1pt), "e"), ((x: 1pt), "lr"), ((y: 1pt), "tb"),
  ((left: none), ""), ((x: 1pt, top: 1pt), "lrt"), ((rest: 1pt, left: none), "rtb"),
  ((rest: 1pt, end: none), "stb"), ((start: 1pt, rest: none), "s"),
)

#let (across, down) = (100pt, 80pt)
#set page(width: ways.len() * across, height: ways.len() * down, margin: 0pt)
#let cell = box(width: 1pt, height: 12pt)
#for (i, (stroke, given)) in ways.enumerate() {
  for (j, (blank-stroke, blank)) in ways.enumerate() {
    let (x, y) = (j * across + 10pt, i * down + 10pt)
    place(top + left, dx: x, dy: y, block(width: 80pt, sheet((40pt, 40pt), (cell, cell),
      cell, cell, blank: 1, blank-height: 20pt, head-fill: none, stripe-fill: none,
      stroke: stroke, blank-stroke: blank-stroke)))
    [#metadata((x: x.pt(), y: y.pt(), given: given, blank: blank, stroke: repr(stroke),
      blank-stroke: repr(blank-stroke)))<sheet-sides>]
  }
}
