// sheet-notes-short.typ — sheets that go on to the next page whole, for .github/sheet-notes.sh: one
// row with a note, one with a long note, and a few rows, each in what typst breaks across pages, at
// steps down a page past its foot. Compiling asserts that each note is on its row's page, that a
// list item's number, a label or a title goes on with the sheet it leads, that a sheet stays where
// it has room and is drawn once, that it stands on the next page alike from every step, and that
// what comes after it is on the page it ends on.
//
// `--input part=0` to 23 takes a part of them, for the script to build some side by side: typst
// takes far more memory for one long document of them than for many short ones.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)
#set page(width: 320pt, margin: 36pt)

#let mark(name, value) = [#metadata(value)#name]
#let lead = mark(<lead>, none)
// The first item's number, which goes with the sheet that starts the item.
#let numbered = enum.with(numbering: n => [#n.#if n == 1 { lead }])
#let after = [After it.#mark(<after>, none)]
#let over = [O#mark(<over>, none)ver it.]
#let head = ([Part], [No.])
#let row(i, ..note) = ([Row#mark(<row>, i)#for n in note.pos() { footnote(n) }], [#i])
#let words = [Note.]
#let sheets = (
  one: sheet((1fr, auto), head, ..row(0, words)),
  long: sheet((1fr, auto), head, ..row(0, lorem(40))),
  footer: sheet((1fr, auto), head, ..row(0, words), ..row(1), ..row(2, words),
    table.footer([Total], [3])),
  across: sheet((1fr, auto), head, across: 2, ..row(0, words), ..row(1, words)),
  rows: sheet((1fr, auto), head, ..range(6).map(i => row(i, words)).flatten()),
)
#let rows = (one: 1, long: 1, footer: 3, across: 2, rows: 6)
// How far down the page each can go wrong from, and how far apart to set it there.
#let steps = (one: (84, 5), long: (28, 8), footer: (28, 5), across: (64, 6), rows: (16, 8))
#let holds = (
  number: s => numbered(s, after),
  number-inside: s => enum([#over #numbered(s, after)]),
  words: s => enum([#over \ #s], after),
  heading: s => enum([=== Head #lead
    #s], after),
  cell: s => table(columns: (20pt, 1fr), [1.#lead], s, [2.], after),
  under-head: s => table(columns: 1fr, table.header[Each page], s, after),
  over-foot: s => table(columns: 1fr, s, after, table.footer[Each page]),
  label: s => callout(label: [Label#lead], s) + after,
  title: s => unit([Label], "note", [Title#lead], s) + after,
  panel: s => numbered(panel(s), after),
  panel-in-cell: s => table(columns: 1fr, panel(s), after),
  heading-in-cell: s => table(columns: 1fr, [=== Head #lead
    #s], after),
  label-in-cell: s => table(columns: 1fr, callout(label: [Label#lead], s), after),
  words-in-panel: s => table(columns: 1fr, table.header[Each page], panel[#over \ #s], after),
  padded: s => table(columns: 1fr, table.header[Each page], block(inset: 12pt, s), after),
  padded-over: s => table(columns: 1fr, table.header[Each page],
    block(inset: (top: 14pt, bottom: 3pt), s), after),
  padded-under: s => table(columns: 1fr, table.header[Each page],
    block(inset: (top: 2pt, bottom: 16pt))[#over \ #s], after),
  item-in-cell: s => table(columns: 1fr, table.header[Each page], item(1, [Title#lead], s), after),
)

// Not set here: a title over rows with a note to each, which can end a page, as _title-goes in
// lib/parts.typ says; a heading over them in a cell, or over a long note, where the next page has
// less room above the note than the heading's page had left; a part first in a cell under a table's
// head, which can leave a long note as it moves on with the head; and most sheets in a block in a
// cell padded more on one side, since nothing typst gives shows how much is above.
#let left-out = (heading: ("long",), title: ("rows",), item-in-cell: ("rows", "long"),
  heading-in-cell: ("rows", "long"), label-in-cell: ("long",),
  padded-over: ("rows", "long"), padded-under: ("rows", "long", "footer", "across"))
#let cases = holds.pairs().map(((hold, set-in)) => sheets.pairs()
  .filter(((name, _)) => name not in left-out.at(hold, default: ()))
  .map(sheet => ((hold, set-in), sheet))).join()
#for (k, ((hold, set-in), (name, sheet))) in cases.enumerate() {
  if str(calc.rem(k, 24)) != sys.inputs.part { continue }
  for j in range(20) {
    let (from, by) = steps.at(name)
    let down = if j in (0, 19) { (16, 190).at(int(j > 0)) } else {
      from + (j - 1) * by + calc.rem(k, by)
    }
    set text(dir: if calc.odd(j) { rtl } else { ltr })
    // Two heights of page, since a few rows with their notes all but fill the lower.
    set page(height: if calc.rem(j, 4) < 2 { 272pt } else { 280pt })
    block(height: down * 1pt, below: 6pt)[Words.#mark(<case>, (hold: hold, sheet: name, step: j,
      down: down))]
    [#set-in(sheet)#mark(<foot>, none)]
  }
}

#context {
  let page-of(it) = it.location().page()
  let printed = (:)
  for e in query(footnote.entry) { printed.insert(repr(e.note.location().position()), page-of(e)) }
  let stands = (:)
  for (case, foot) in query(<case>).zip(query(<foot>)) {
    let (hold, sheet, step, down) = case.value
    let of(it) = query(selector(it).after(case.location()).before(foot.location()))
    let says(what) = hold + ", " + sheet + ", " + str(down) + "pt down: " + what
    let drawn = of(<row>)
    assert(drawn.map(m => m.value) == range(rows.at(sheet)),
      message: says("a row is missing, or drawn twice"))
    for f in of(footnote) {
      let off = printed.at(repr(f.location().position())) - page-of(f)
      assert(off == 0, message: says("a note is " + str(off) + " pages after its number"))
    }
    let first = page-of(drawn.first())
    assert(of(<lead>).all(m => page-of(m) == first), message: says("what leads it is left alone"))
    if first > page-of(case) {
      // With the words over it, where there are any, or without.
      let along = of(<over>).filter(m => page-of(m) == first).len()
      let (way, y) = (hold + sheet + str(along), drawn.first().location().position().y)
      assert(calc.abs(stands.at(way, default: y) - y) < 0.1pt, message: says("it stands lower"))
      stands.insert(way, y)
    }
    assert(step > 0 or first == page-of(case), message: says("it goes on from where it has room"))
    assert(step < 19 or first == page-of(case) + 1, message: says("it is not on the next page"))
    assert(page-of(of(<after>).first()) - page-of(drawn.last()) in (0, 1),
      message: says("a page is left empty after it"))
  }
}
