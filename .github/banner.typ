// banner.typ — banner() as .github/banner.sh measures it. --input case= names a page, --input
// printer= what it is set for: print-shop (shop), a printer that cannot print within 0.2in of the
// paper's edge (office) or one that prints to it (whole), and --input template= the template, or none
// for a page of typst's own, which bleeds, or not, by its own rule. Every page is US Letter.
#import "/lib.typ": *

#let case = sys.inputs.at("case", default: "opens")
#let printer = sys.inputs.at("printer", default: "shop")
#let name = sys.inputs.at("template", default: "base")
#let every(band) = (top: band, bottom: band, left: band, right: band)
#let given = (shop: print-shop, office: (edges: every(0.2in)), whole: (edges: every(0pt))).at(printer)

#let words = text(size: 20pt)[Words on the band]
#let cases = (
  opens: [#banner(height: 2.5in, words) After.],
  as-words: [#banner(words) After.],
  // Lower on a page, and one no room is left for, which opens the next.
  lower: [Before. #banner(height: 1in, words) After.],
  moved: [#v(7.6in) Before. #banner(height: 2.5in, words) After.],
  // Words taller than the height given it.
  grows: [#banner(height: 1in, lorem(120)) After.],
  // No words, and less than the top margin, placed there: the page as it is without it, no-strip.
  strip: [#place(top, banner(height: 0.3in)) After.],
  no-strip: [After.],
  foot: [#banner(height: 2.5in, align: bottom, words) After.],
)
#let written = if case == "facing" {
  // Bound at the inside edge, which has no bleed: the left of page 1 and the right of page 2.
  set page(paper: "us-letter", margin: (inside: 1.5in, outside: 1in, y: 1in),
    bleed: (inside: 0pt, outside: 0.125in, y: 0.125in))
  banner(height: 2.5in, words)
  pagebreak()
  banner(height: 2.5in, words)
} else if case == "columns" {
  set page(paper: "us-letter", columns: 2, margin: 1in, bleed: 0.125in)
  place(top, scope: "parent", float: true, banner(height: 2.5in, words))
  lorem(500)
} else { cases.at(case) }

#set text(lang: sys.inputs.at("lang", default: "en"))
#if name == "none" {
  set page(paper: "us-letter", bleed: if printer == "shop" { 0.125in } else { 0pt })
  written
} else {
  let template = (base: base, brief: brief, letter: letter, recipe: recipe, resume: resume).at(name)
  let bare = (brief: (title-block: none), recipe: (title-block: none), letter: (header: none)).at(
    name, default: (:))
  show: template.with(title: [Banner], author: "press", calibration: given, ..bare)
  written
}
