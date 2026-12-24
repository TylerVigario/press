// bleed.typ — pages with bleed, for .github/bleed.sh: --input case= names one, and bleed.sh what the
// audit must find on it. Each thing is placed by its distance from the cut's top-left corner, in a
// US Letter page with 0.125in of bleed. `templates` is each of press's templates instead, as
// --input template= names it, given print-shop, press's own calibration (--input printer=own), or
// print-shop and a preset with a bleed of its own (--input printer=preset).
#import "/lib.typ": *

#let case = sys.inputs.at("case")
#let bleed = 0.125in
#let put(x, y, body) = place(top + left, dx: x - 1in, dy: y - 1in, body)
// Colour the page's whole width, from the sheet's top edge.
#let band = put(-bleed, -bleed, rect(width: 8.5in + 2 * bleed, height: 2in, fill: navy))
// A picture, 60 pixels square: orange, or with a white margin 20 pixels wide.
#let picture(margin: 0, ..size) = image(bytes(range(60 * 60).map(i => {
  let (x, y) = (calc.rem(i, 60), calc.quo(i, 60))
  if calc.min(x, y, 59 - x, 59 - y) < margin { (255, 255, 255) } else { (255, 140, 0) }
}).flatten()), format: (encoding: "rgb8", width: 60, height: 60), ..size)

#let cases = (
  // Colour that runs through the bleed, whatever draws it, and all else clear of the cut.
  band: band,
  foot: put(-bleed, 9in, rect(width: 8.75in, height: 2.125in, fill: navy)),
  circle: put(1in, -1in, circle(radius: 2in, fill: navy)),
  diagonal: put(0in, 0in, polygon(fill: navy, (-1in, 1in), (-1in, 2in), (2in, -1in), (1in, -1in))),
  stroke: put(-1in, 3in, line(length: 11in, stroke: 12pt + navy)),
  picture: put(-bleed, -bleed, picture(width: 8.75in, height: 11.25in, fit: "cover")),
  clipped: put(-bleed, 1in, box(clip: true, width: 3in, height: 1in, picture(width: 6in))),
  gradient: put(-bleed, -bleed, rect(width: 8.75in, height: 2in, fill: gradient.linear(red, blue))),
  clear: [#put(-bleed, -bleed, rect(width: 8.75in, height: 2in, fill: navy.transparentize(40%)))
    #put(0.26in, 1in, text(fill: white)[Words clear of the cut])
    #put(0.26in, 1.3in, rect(width: 1in, height: 0.2in, fill: yellow))],
  // Its margin is white, so its ink starts 0.33in inside the cut.
  white-margin: put(0in, 3in, picture(margin: 20, width: 1in)),
  // Colour that stops short of the sheet's edge, or at the cut, beside colour that bleeds.
  short: put(-0.06in, 3in, rect(width: 3in, height: 2in, fill: navy)),
  at-cut: [#band #put(0in, 1.8in, rect(width: 8.5in, height: 3in, fill: navy))],
  frame: [#band #put(0.1in, 1in, rect(width: 8.3in, height: 9.9in, stroke: 1pt))],
  picture-at-cut: put(0in, 3in, picture(width: 3in)),
  // Clipped at the cut, though the picture runs on past the sheet.
  clipped-at-cut: put(0in, 3in, box(clip: true, width: 3in, height: 1in,
    place(dx: -1in, picture(width: 6in)))),
  line-at-foot: put(2in, 10.9in, line(length: 3in, stroke: 1pt)),
  // Text and shapes near the cut, on colour that bleeds and off it.
  text: put(0.05in, 3in)[Words near the cut],
  text-on-colour: [#band #put(0.05in, 1in, text(fill: white)[Words near the cut])],
  text-past: put(-0.1in, 3in)[Words the cut takes off],
  // A letter that runs off the sheet, as colour may.
  text-off: put(-0.3in, 3in, text(size: 100pt)[W]),
  shape-on-colour: [#band #put(0.1in, 1in, rect(width: 1in, height: 0.2in, fill: yellow))],
)

#show: it => if case == "templates" {
  let name = sys.inputs.at("template")
  let given = if sys.inputs.at("printer") == "own" { calibration } else { print-shop }
  let template = (base: base, brief: brief, letter: letter, recipe: recipe, resume: resume).at(name)
  let preset = if sys.inputs.at("printer") == "preset" {
    (preset: (..card, bleed: (left: 0pt, rest: 0.25in)))
  }
  show: template.with(title: [Bleed], author: "press", calibration: given, ..preset)
  lorem(900)
} else if case == "bound" {
  // No bleed at the edge a book is bound at, which is the left of its first page.
  set page(paper: "us-letter", margin: 1in, bleed: (left: 0pt, rest: bleed))
  put(0in, 3in, rect(width: 3in, height: 1in, fill: navy))
} else if case == "sizes" {
  // A larger page after a smaller, whose fault is off a sheet of the first one's size; then one
  // with no bleed, its colour to the paper's edge.
  page(width: 5in, height: 5in, margin: 1in, bleed: bleed, [Small.])
  page(paper: "a4", flipped: true, margin: 1in, bleed: bleed,
    place(bottom + right, dx: 1in - 0.1in, square(size: 1in, fill: navy)))
  page(paper: "us-letter", margin: 1in, band)
} else {
  set page(paper: "us-letter", margin: 1in, bleed: bleed)
  cases.at(case)
}
