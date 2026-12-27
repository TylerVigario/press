// turned-page.typ — each part that reckons by its page's size, for .github/turned-page.sh: on a
// page turned with `flipped: true` under `--input turned=true`, and otherwise on one given as wide
// and as tall as that is once it is turned. The two are drawn alike.
#import "/lib.typ": *

#let turned = sys.inputs.at("turned", default: "false") == "true"
#let (width, height) = (420pt, 300pt)
#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 9pt)
#set page(..if turned { (width: height, height: width, flipped: true) } else {
  (width: width, height: height)
})

#let rows(n, noted: ()) = range(n).map(i => (
  [Row #i#if i in noted [#footnote[Note #i.]]], [#(i * i)])).flatten()
#let s = sheet.with((1fr, auto), ([Part], [No.]))
#let us = range(6).map(i => unit([Part #i], "note", [One#if calc.even(i) [#footnote[Note.]]],
  lorem(18 + calc.rem(i * 7, 20))))
#let parts = (
  banner: banner(height: 90pt)[#text(size: 18pt)[A manual]] + lorem(20),
  strip: banner(height: 12pt) + lorem(20),
  sheet: s(across: 2, ..rows(50)),
  noted: s(across: 2, ..rows(50, noted: (1, 7, 40))),
  one-column: s(..rows(24, noted: range(24))),
  in-unit: unit([Label], "note", [Lead], s(across: 2, ..rows(50, noted: (2,)))),
  units: units(..us),
)
// The margins a page can be given: typst's own, and lengths and shares of the page's size.
#let margins = (own: auto, shares: (x: 8%, y: 12%),
  bound: (inside: 12%, outside: 20pt, top: 30pt, bottom: 14%))

#for (kind, margin) in margins {
  for (name, body) in parts {
    for down in if name in ("banner", "strip") { (0,) } else { (70, 140) } {
      page(margin: margin, bleed: if name == "strip" { 2% } else { 0pt })[
        #if down > 0 { block(height: down * 1pt, below: 0pt)[#name, #kind] }
        #body
      ]
    }
  }
}
