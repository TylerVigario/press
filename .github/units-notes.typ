// units-notes.typ — groups of units that run past their page, a footnote in each unit, for
// .github/units-notes.sh: in a list, in steps(), in a panel, in a box as tall as it is given, and
// in a grid with a head on each page, part way down a page and at its foot, read each way. Each
// note's words are its own, for the script to count. Compiling asserts that each note is on its
// unit's page, and that a page of a group in a list holds as many units as fit it above their
// notes.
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

// Each note is on its unit's page, but in a box as tall as it is given and under a grid's head,
// where one goes on without its unit.
#context for e in query(footnote.entry) {
  let page(it) = it.location().page()
  let k = query(selector(<unit>).after(e.note.location())).first().value
  if k < cases.len() and cases.at(k).first() in ("box", "grid") { continue }
  assert(page(e) == page(e.note), message: "group " + str(k) + ": a note is on page "
    + str(page(e)) + ", and its number on page " + str(page(e.note)))
}

// Four units fit a page above their notes, in a list as at the page's own level.
#context for (k, (name, count, down)) in cases.enumerate() {
  if name not in ("list", "steps") { continue }
  let on = query(<unit>).filter(m => m.value == k).map(m => m.location().page())
  let held = on.dedup().map(p => on.filter(q => q == p).len())
  assert(held == if down == 60 { (2, 4, 3) } else { (4, 3) }, message: "in " + name + ", "
    + str(down) + "pt down, the group's pages hold " + repr(held) + " units, where four fit one")
}
