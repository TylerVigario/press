// units-notes.typ — groups of units that run past their page, a footnote in each unit, for
// .github/units-notes.sh: in a list, in steps(), in a panel, in a box as tall as it is given, and
// in a grid or a table with a head or a foot on each page, or under a row of its own, part way down
// a page and at its foot, read each way. Each note's words are its own, for the script to count.
// Compiling asserts that each note is on its unit's page, and that each page of a group holds as
// many units as fit it above their notes.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 9pt)
#set page(width: 320pt, height: 280pt, margin: 36pt)

#let places = (
  list: g => [+ One
    + Two #g],
  steps: g => steps(([One], [First.]), ([Two], g)),
  panel: g => panel[+ One #g],
  box: g => block(height: 340pt, breakable: true)[+ One #g],
  grid: g => grid(grid.header(block(height: 20pt)[Head]), [Top #g]),
  head: g => grid(grid.header(block(height: 20pt)[Head]), g),
  foot: g => grid(g, grid.footer(block(height: 20pt)[Foot])),
  table: g => table(inset: 4pt, table.header[Head], g, table.footer[Foot]),
  second: g => grid(grid.header[Head], block(height: 90pt)[First], g),
)
#let cases = places.keys().map(name => ((name, 9, 60), (name, 7, 160))).join()

#for (k, (name, count, down)) in cases.enumerate() {
  set text(dir: if calc.rem(k, 3) == 0 { rtl } else { ltr })
  pagebreak(weak: true)
  block(height: down * 1pt, below: 0pt)[Words]
  (places.at(name))(units(..range(count).map(i => unit([Part], "note",
    [One#footnote[Note #(k)x#(i).]#metadata(k)<unit>], [Its words.]))))
  [After.]
}
// Units of uneven heights, down a page to where the group goes from page to page until it knows how
// tall the page is without its notes.
#let uneven = (((9, 16, 3), 100), ((25, 9, 3), 40), ((3, 9, 16, 3), 120))
#for (k, (words, down)) in uneven.enumerate(start: cases.len()) {
  pagebreak(weak: true)
  block(height: down * 1pt, below: 0pt)[Words]
  (places.list)(units(..words.enumerate().map(((i, n)) => unit([Part], "note",
    [One#footnote[Note #(k)x#(i).]#metadata(k)<unit>], lorem(n)))))
  [After.]
}
#metadata(cases.map(((_, count, _)) => count).sum()
  + uneven.map(((words, _)) => words.len()).sum())<notes>

// Each note is on its unit's page.
#context for e in query(footnote.entry) {
  let page(it) = it.location().page()
  let k = query(selector(<unit>).after(e.note.location())).first().value
  assert(page(e) == page(e.note), message: "group " + str(k) + if k < cases.len() {
    ", in " + cases.at(k).first() } + ": a note is on page "
    + str(page(e)) + ", and its number on page " + str(page(e.note)))
}

// Four units fit a page above their notes, wherever the group is, under a head and over a foot too.
// In `second`, 60pt down, three fill the first column, and their notes leave none beside it.
#context for (k, (name, count, down)) in cases.enumerate() {
  if name == "second" and down == 60 { continue }
  let on = query(<unit>).filter(m => m.value == k).map(m => m.location().page())
  let held = on.dedup().map(p => on.filter(q => q == p).len())
  assert(held == if down == 60 { (2, 4, 3) } else { (4, 3) }, message: "in " + name + ", "
    + str(down) + "pt down, the group's pages hold " + repr(held) + " units, where four fit one")
}
