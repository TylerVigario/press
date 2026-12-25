// letter-number.typ — letters whose pages continued() numbers, for .github/letter-number.sh, which
// says what the header of each page must print. --input case= names the document.
#import "/lib.typ": *

#let pages(n) = range(n).map(i => [Body.]).join(pagebreak())
#let letter = letter.with(title: [Probe], author: "press", date: [1 May 2026])
// A letter of three pages, with what it is given, and one that points at its last page.
#let three(..given) = {
  show: letter.with(..given)
  pages(2)
  pagebreak()
  [= Last <last>
  Reference: #ref(<last>, form: "page").]
}
// A letter composed from the parts, on a page of the document's own.
#let own-page(body, ..given) = {
  set document(title: [Probe], author: "press")
  set page(..reading, header: continued(), footer: none, ..given)
  body
}
#let head(date) = { letterhead(); dateline(date); parbreak() }

#(
  "as-is": () => three(),
  "after": () => three(numbering: (n, ..total) => [#n. oldal]),
  "around": () => three(numbering: (n, ..total) => [\<#n\>]),
  "words": () => three(numbering: "1 of 1"),
  "roman": () => three(numbering: "i"),
  "function": () => three(numbering: (n, ..total) => [Page #numbering("1 of 1", n, ..total)]),
  "total": () => three(numbering: "1 / 1"),
  "footed": () => three(numbering: "1 of 1", footer: footer(edition: [Edition])),
  // An enclosure that counts its own pages, with no header, is no page of the letter.
  "enclosure": () => {
    show: letter.with(numbering: "1 of 1")
    pages(3)
    set page(header: none)
    counter(page).update(1)
    pages(2)
  },
  // Two letters on one page rule, each numbered from its letterhead to the next.
  "letters": () => own-page(numbering: "1 of 1", {
    head[1 May 2026]
    pages(3)
    pagebreak()
    head[2 May 2026]
    pages(2)
  }),
  // The parts alone: with no numbering, and with no letterhead.
  "unnumbered": () => own-page({ head[1 May 2026]; pages(3) }),
  "no-letterhead": () => own-page(numbering: "1 of 1", { dateline[1 May 2026]; parbreak(); pages(3) }),
).at(sys.inputs.at("case", default: "as-is"))()
