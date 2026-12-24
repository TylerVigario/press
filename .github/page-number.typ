// page-number.typ — documents whose pages footer() numbers, for .github/page-number.sh, which says
// what each page's footer must print. --input case= names the document. Its pages are runs, each
// numbered as its `numbering` says and from `start`, the first run as its template numbers it, and
// the last `bare` of a run's pages have no footer. Every footer prints "Edition" before its number,
// which is how page-number.sh finds it.
#import "/lib.typ": *

#let run(pages, numbering: none, start: 1, bare: 0) = (pages: pages, numbering: numbering,
  start: start, bare: bare)
#let worded(n, ..total) = [Page #numbering("1 of 1", n, ..total)]
// A document's own footer under no template, as a document that lays out its own page places it.
#let own-page(numbering: none, header: none, footer: none, title: none, author: none, body) = {
  set page(..card, numbering: numbering, header: header, footer: footer)
  body
}

#let (template, given, ..runs) = (
  // Each template as it is, with no numbering given it, and a page with none.
  "brief": (brief, (:), run(3)),
  "recipe": (recipe, (:), run(3)),
  "none": (own-page, (:), run(2)),
  // The number as the page's numbering sets it: alone, with its total, in words and by a function.
  "roman": (brief, (numbering: "i"), run(2)),
  "roman-recipe": (recipe, (numbering: "i"), run(2)),
  "dashes": (own-page, (numbering: "— 1 —"), run(2)),
  "words": (own-page, (numbering: "1 of 1"), run(2)),
  "function": (own-page, (numbering: worded), run(2)),
  // A manual: its contents, its chapters, the last page of which has no footer, and an appendix.
  "manual": (brief, (numbering: "i"), run(2), run(4, numbering: "1 of 1", bare: 1),
    run(3, numbering: "A / A")),
  // Counts that start again under one numbering, the first a page long, the last ending bare.
  "restarts": (brief, (:), run(1), run(3, numbering: "1 / 1"), run(3, numbering: "1 / 1", bare: 1)),
  // A count that goes on from its last page, under another numbering, and one that skips ahead.
  "goes-on": (brief, (numbering: "i / i"), run(2), run(2, numbering: "1 / 1", start: 3)),
  "skips": (brief, (:), run(2), run(2, numbering: "1 / 1", start: 9), run(1, numbering: "1 / 1")),
  // Counts that start again at 0, after a page with no footer, and at 3.
  "from-0": (brief, (:), run(3, bare: 1), run(2, numbering: "1 / 1", start: 0)),
  "from-3": (brief, (:), run(5), run(2, numbering: "1 / 1", start: 3)),
  // A page that prints its number at its head as well as its foot.
  "twice": (own-page, (header: footer(edition: [Edition])), run(3)),
).at(sys.inputs.at("case", default: "manual"))

#show: template.with(title: [Probe], author: "press", footer: footer(edition: [Edition]), ..given)
#for (i, r) in runs.enumerate() {
  let body = {
    if i > 0 { counter(page).update(r.start) }
    range(r.pages - r.bare).map(n => [Body.]).join(pagebreak())
    if r.bare > 0 {
      set page(footer: none)
      range(r.bare).map(n => [Bare.]).join(pagebreak())
    }
  }
  if i == 0 { body } else {
    set page(numbering: r.numbering)
    body
  }
}
// A reference to a page prints its number alone, whatever total its footer prints. typst makes none
// to a page with no numbering.
#context if runs.len() == 1 and page.numbering != none [= Last <last>
  Reference: #ref(<last>, form: "page").]
