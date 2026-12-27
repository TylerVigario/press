// units-notes-alone.typ — a group of units with footnotes in a part, for .github/units-notes.sh,
// which builds it once for each of `cases`, by its input `case`. Each stands alone in its document,
// since press reads the size typst prints notes at from the notes there are, and another group's
// would show it. Compiling asserts that each note is on the page its number is on, and that the
// group takes no more pages than it needs.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 9pt)
#set page(width: 320pt, height: 280pt, margin: 36pt)

#let places = (
  unit: g => unit([Part], "note", [Top], g),
  list: g => [+ One #g],
)
// Where the group is, how far down its page, how many units it has, the words in each and in a
// note, which units have one, and the pages it takes.
#let case(place, down, count, body, words, every: 1, pages: 2) = (
  place: place, down: down, count: count, body: body, words: words, every: every, pages: pages,
)
#let cases = (
  // A unit's text is another size than the page's, and its column narrower.
  case("unit", 96, 7, 3, 10, every: 2, pages: 3),
  case("unit", 45, 13, 25, 10, pages: 7),
  // typst gives a unit its page less the notes there, and first as if the unit were on one page.
  case("unit", 112, 8, 3, 14),
  case("unit", 93, 4, 3, 14, pages: 1),
  case("unit", 64, 5, 3, 22, pages: 3),
  case("unit", 90, 5, 3, 22, pages: 3),
  // No page has two notes.
  case("unit", 45, 14, 3, 22, every: 3, pages: 5),
  case("unit", 109, 14, 3, 22, every: 3, pages: 5),
  // The first unit fits what its page has left, and not with its notes.
  case("unit", 96, 8, 3, 14),
  case("unit", 72, 3, 8, 30),
  case("unit", 70, 2, 3, 22, pages: 1),
  case("list", 100, 6, 8, 6),
)
#metadata(cases.len())<cases>

#let c = cases.at(int(sys.inputs.at("case", default: "0")))
#block(height: c.down * 1pt, below: 0pt)[Words]
#(places.at(c.place))(units(..range(c.count).map(i => unit([Part], "note",
  [One#if calc.rem(i, c.every) == 0 { footnote(lorem(c.words)) }#metadata(i)<unit>],
  lorem(c.body)))))
After.

#context {
  let page(it) = it.location().page()
  for e in query(footnote.entry) {
    assert(page(e) == page(e.note), message: "a note is on page " + str(page(e))
      + ", and its number on page " + str(page(e.note)))
  }
  let on = query(<unit>).map(page).dedup().len()
  assert(on == c.pages, message: "the group is on " + str(on) + " pages, and is to take "
    + str(c.pages))
}
