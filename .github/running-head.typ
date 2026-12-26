// running-head.typ — documents with running-head() at the top of their pages, for
// .github/running-head.sh, which says what each page's must print. --input case= names the
// document, --input preset= the page, card or reading, and --input calibration= what it is given:
// press's own (own) or bands of 1in at every edge (wide).
#import "/lib.typ": *

#let on = (card: card, reading: reading).at(sys.inputs.at("preset", default: "card"))
#let given = (own: (:), wide: (calibration: (edges: (top: 1in, bottom: 1in, left: 1in,
  right: 1in)))).at(sys.inputs.at("calibration", default: "own"))
#let head = running-head(meta: [Edition])
#let applied = brief.with(title: [Probe], author: "press", preset: on, ..given)
// A chapter drawn by a rule of the document's own, which starts a page and sets a line above its
// name, as a manual draws one.
#let chapter(it) = {
  pagebreak(weak: true)
  [SECTION #counter(heading).display("1")]
  linebreak()
  upper(it.body)
}

#(
  // A page under brief's title; a section that opens a page and runs on to the next, its name
  // marked; one that starts partway down that page, and runs on; one that opens a page; and the
  // depth layer, which brief starts on a page of its own under a line of its own.
  manual: [
    #show: applied.with(header: head)
    #outline()
    #pagebreak()
    = Safety #unsourced(kind: "estimate")[first]
    #lorem(900)
    = Vehicle
    #lorem(800)
    #pagebreak()
    = Camera
    One page.
    = Reference <depth>
    The rest.
  ],
  // No title on page one: a page before the first section, and one that a section opens.
  untitled: [
    #show: applied.with(title-block: none, header: head)
    Before any section.
    #pagebreak()
    = Safety
    One page.
  ],
  // The same with no meta: the page before the first section has nothing at its head.
  no-meta: [
    #show: applied.with(title-block: none, header: running-head())
    Before any section.
    #pagebreak()
    = Safety
    One page.
  ],
  // Sections drawn by the document's own rule, under no template, on a page rule of its own; one
  // starts a line below another section's last.
  own: [
    #set page(..on, header-ascent: 9pt, margin: (..on.margin, top: 0.8in), header: head)
    #set heading(numbering: "1.")
    #[
      #show heading.where(level: 1): chapter
      = Safety
      One page.
      = Vehicle
      One page.
      #pagebreak()
      One line.
    ]
    = Camera
    #lorem(900)
  ],
).at(sys.inputs.at("case", default: "manual"))
