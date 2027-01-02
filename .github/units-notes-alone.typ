// units-notes-alone.typ — a group of units with footnotes in a part, for .github/units-notes.sh,
// which builds it once for each of `cases`, by its input `case`. Each stands alone in its document,
// since press reads the size typst prints notes at from the notes there are, and another group's
// would show it. Compiling asserts that each note is on the page its number is on, and that the
// group takes no more pages than it needs. The last cases are of a title that holds a note, or that
// no page has room for with what is under it and its notes: each note is with its number there too.
// The very last are of a unit that gains a line on typst's second pass.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 9pt)
#set page(width: 320pt, height: 280pt, margin: 36pt)

#let head = block(height: 20pt)[Head]
#let places = (
  page: g => g,
  unit: g => unit([Part], "note", [Top], g),
  list: g => [+ One #g],
  rtl: g => { set text(dir: rtl); g },
  // In a cell, under a head or over a foot that typst repeats on each page.
  callout: g => grid(grid.header(head), callout(g)),
  nested: g => grid(grid.header(head), unit([Part], "note", [Top], g)),
  second: g => grid(grid.header(head), block(height: 90pt)[First], g),
  table: g => table(inset: 8pt, table.header(head), g),
  both: g => grid(grid.header(head), g, grid.footer(head)),
)
#let long = [#parbreak()#lorem(150)]
#let titled = (
  // A note in the title itself, over words that go on.
  (130, unit([Part], "note", [Top#footnote(lorem(10))], long, breakable: true)),
  // One in an item, which no page has room for with the title and the note.
  (80, unit([Part], "note", [Top], [#item(1, [One#footnote(lorem(40))], lorem(60))#long])),
  // One in the first of a group's, which are not parts of press's.
  (40, item(1, [Top], units(..range(8).map(_ => [#lorem(40)#footnote(lorem(20))])))),
)
// typst sets every note's number one digit wide on its first pass, so a unit whose numbers have
// more can gain a line on the second. Where its group ended on the first is no sign that no page
// has room for it: its units stay side by side. The notes are typed out one by one, since typst
// measures those that one line made by one number.
#let grown(body) = counter(footnote).update(99) + units(
  unit([Part], "note", [One#metadata(0)<unit>], body),
  unit([Part], "note", [Two#metadata(1)<unit>], lorem(20)),
)
#let grown = (
  (0, grown[#lorem(12) word#footnote[Note.] #lorem(8)]),
  (60, grown[#lorem(18) word#footnote[Note.] #lorem(8)]),
  (0, callout(grown[#lorem(8) word#footnote[Note.] word#footnote[Note.] word#footnote[Note.]
    #lorem(8)])),
)
// Where the group is, how far down its page, how many units it has, the words in each and in a
// note, which units have one, the pages it takes, the words of a note above it, and how tall a page
// is. `body` is a list where the units are not as tall as each other, and `words` where their notes
// are not, 0 for a unit with none. `across` is how many columns they are in.
#let case(place, down, count, body, words, every: 1, pages: 2, above: 0, page: 280pt, across: 2) = (
  place: place, down: down, count: count, body: body, words: words, every: every, pages: pages,
  above: above, page: page, across: across,
)
#let cases = (
  // A unit's text is another size than the page's, and its column narrower.
  case("unit", 96, 7, 3, 10, every: 2, pages: 3),
  case("unit", 45, 13, 25, 10, pages: 7),
  // typst gives a unit its page less the notes there, and first as if the unit were on one page.
  case("unit", 112, 8, 3, 14, pages: 3),
  case("unit", 93, 4, 3, 14),
  case("unit", 64, 5, 3, 22, pages: 3),
  case("unit", 90, 5, 3, 22, pages: 3),
  // No page has two notes.
  case("unit", 45, 17, 3, 22, every: 5, pages: 4),
  case("unit", 109, 17, 3, 22, every: 5, pages: 4),
  // The first unit fits what its page has left, and not with its notes.
  case("unit", 96, 8, 3, 14, pages: 3),
  case("unit", 72, 3, 8, 30),
  case("unit", 70, 2, 3, 22, pages: 1),
  case("list", 100, 6, 8, 6),
  // Its page is less by a head that the group is not told of.
  case("callout", 42, 2, 25, 10),
  // A unit that fits a page and not under its head, with its note or without: it breaks.
  case("table", 12, 2, 25, 10, pages: 1),
  case("table", 36, 2, 25, 22),
  case("both", 30, 3, 25, 3),
  // What is at the foot of the group's own page says nothing of where the next ends.
  case("nested", 90, 4, 16, 22, pages: 4),
  case("nested", 18, 3, 16, 3),
  case("second", 42, 4, 10, 22),
  // A first column that took all it could hold above its own notes left none for one beside it.
  case("page", 10, 9, 3, 3, pages: 3),
  case("page", 60, 9, 3, 10, pages: 3),
  // The next page has nothing of a note on the first.
  case("unit", 0, 8, 0, 1, pages: 3, above: 80),
  // A unit taller than its page has left above the notes goes under none beside it either.
  case("list", 96, 5, (3, 10, 10, 10, 25), 3, pages: 3),
  // The height typst gives the group on one pass is less the notes of that pass, not of another.
  case("list", 300, 13, 3, 8, pages: 3, page: 460pt),
  // The first unit goes on to a page that ends above a foot.
  case("both", 90, 4, 10, 10),
  // After a unit taller than a column, the next goes under it only where its note fits too, and
  // such a unit starts only where its own does: first in the group, or after another.
  case("list", 144, 3, (120, 10, 3), 10),
  case("list", 108, 2, (90, 120), 3),
  case("both", 18, 3, (90, 3, 90), 10, pages: 3),
  // A page is split level from where the first unit after it goes, and not from under it.
  case("both", 6, 7, (3, 120, 10, 10, 10, 10, 10), 3, pages: 4),
  // The unit before it still ends in its column above the notes of those that go beside it.
  case("list", 54, 7, (3, 10, 60, 10, 90, 10, 10), 10, every: 2, pages: 5),
  // Its last lines go on to the next page only for the notes of the page before, its own or the
  // next unit's: that one is not to leave its note there.
  case("page", 68, 2, (102, 3), 22),
  case("page", 100, 5, (50, 106, 3, 3, 3), (60, 1, 1, 1, 1), pages: 3),
  // Where no note would be left there, the units after go under those lines, and take no page more.
  case("table", 42, 7, (10, 3, 90, 90, 3, 3, 10), 10, pages: 4),
  case("page", 8, 5, (62, 3, 3, 3, 3), (40, 10, 10, 10, 10), pages: 2),
  // A unit that fits a page, but not with its note, breaks where it starts, and the units after it
  // go on from there, in a cell too.
  case("page", 40, 4, (3, 34, 3, 3), (0, 10, 0, 0)),
  case("table", 12, 4, (3, 30, 3, 3), (0, 10, 0, 0)),
  // It still breaks where all of the group then fits one page, which shows nothing of the head on
  // the next.
  case("table", 12, 4, (3, 58, 3, 3), (0, 10, 0, 0), pages: 1, page: 460pt),
  // A cell's padding is not in what its page has left for the first unit and its note.
  case("table", 18, 3, (17, 3, 3), (10, 0, 0), pages: 1),
  // A group that moved on for its notes goes back with as many units as fit there with theirs.
  case("page", 40, 5, (3, 3, 10, 3, 3), (4, 4, 10, 4, 4), across: 3),
  // Its column is counted from the right where the page is read so.
  case("rtl", 66, 3, (3, 90, 10), 3),
  // A group sent on to the next page is laid out by the room there.
  case("unit", 288, 8, (3, 230, 3, 3, 3, 3, 3, 280), 20, page: 460pt),
)
#let titled = titled + grown
#metadata(cases.len() + titled.len())<cases>

#let at = int(sys.inputs.at("case", default: "0"))
#let c = cases.at(at, default: none)
#let (down, body) = if c == none { titled.at(at - cases.len()) } else { (c.down, none) }
#set page(height: if c == none { 280pt } else { c.page })
#block(height: down * 1pt, below: 0pt)[Words#if c != none and c.above > 0 {
  footnote(lorem(c.above))
}]
#let at-unit(value, i) = if type(value) == array { value.at(i) } else { value }
#let one(i) = {
  let words = if calc.rem(i, c.every) == 0 { at-unit(c.words, i) } else { 0 }
  unit([Part], "note", [One#if words > 0 { footnote(lorem(words)) }#metadata(i)<unit>],
    lorem(at-unit(c.body, i)))
}
#if c == none { body } else {
  (places.at(c.place))(units(across: c.across, ..range(c.count).map(one)))
}
After.

#context {
  let page(it) = it.location().page()
  for e in query(footnote.entry) {
    assert(page(e) == page(e.note), message: "a note is on page " + str(page(e))
      + ", and its number on page " + str(page(e.note)))
  }
  let on = query(<unit>).map(page).dedup().len()
  if c == none { assert(on < 2, message: "a group that fits one page is on " + str(on)) } else {
    assert(on == c.pages, message: "the group is on " + str(on) + " pages, and is to take "
      + str(c.pages))
    // Where its units are as tall as each other, a page's two columns hold as many, or one more.
    let at = if type(c.body) == array { () } else {
      query(<unit>).map(m => m.location().position())
    }
    for p in at.map(p => p.page).dedup() {
      let on = at.filter(q => q.page == p)
      let first = on.filter(q => q.x == on.first().x).len()
      assert(first - (on.len() - first) in (0, 1), message: "page " + str(p) + " holds "
        + str(first) + " units beside " + str(on.len() - first))
    }
  }
}
