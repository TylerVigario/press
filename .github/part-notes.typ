// part-notes.typ — parts that hold footnotes, set down a page in steps past its foot, for
// .github/part-notes.sh: each part press keeps whole, with one note and with several, alone, in a
// part that breaks and in text smaller than the page's, and groups of units that fit a page and
// that run past one, in one, two and three columns; read each way, with notes of their own on the
// page above them and with none. Compiling asserts that each note is on the page its number is on.
// Then come lists that fit a page only without their notes, and it asserts that each starts where
// it is, its first note with it: where typst's own table breaks, it can leave a row's note on the
// page before the row. The input `half`, 0 or 1, sets every other part: each looks for its own notes
// among all in its document, and all of the parts in one took typst 16 GB.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)
#set page(width: 800pt, height: 400pt, margin: 50pt)

#let note(i) = footnote[Note #i.]
// A unit() of about `n` words, its one note in its first line, or `notes` of them.
#let u(i, n: 40, notes: 1) = unit([Part #i], "note", [One#range(notes).map(note).join[, two]],
  lorem(n + calc.rem(i * 7, 20)))
// Each part at the page's own level, by its name.
#let parts = (
  unit: u(0),
  decision: decision(1, [Which#note(1)?], lorem(60)),
  item: item(1, [First#note(1)], lorem(60)),
  safety-message: safety-message("warning")[Mind#note(1) this. #lorem(60)],
  code: code[#raw("first line") #note(1) \ #raw("second line") \ #raw("third line")],
  one-column: units(across: 1, u(1), u(2)),
  rows: units(pack: "grid", ..range(4).map(i => u(i, n: 20))),
  pair: units(u(1), u(2)),
  three-across: units(across: 3, ..range(5).map(i => u(i))),
  long: units(..range(14).map(i => u(i))),
  long-three-across: units(across: 3, ..range(20).map(i => u(i))),
  many-notes: units(..range(8).map(i => u(i, notes: 3))),
  several: u(0, notes: 4),
  several-pair: units(u(1, notes: 3), u(2)),
  in-callout: callout(label: "Note", u(0)),
  in-list: list([Words], u(0, notes: 3), [Words]),
  steps: steps(..range(3).map(i => ([Step], [One#note(i) #lorem(40)]))),
  steps-tall: steps(([Step], [One#range(9).map(note).join[, two]]), ([Step], [One#note(9)
    #lorem(280)])),
  small: text(size: 6pt, u(0, n: 80, notes: 4)),
  // Under what is taller until typst has laid the document out, as a list of its headings can be.
  settling: context block(height: if query(<case>) == () { 40pt } else { 22pt }) + u(0),
)
#let half = int(sys.inputs.half)
#let parts = parts.pairs().chunks(2).map(two => two.slice(half, count: 1)).join().to-dict()
#let long = ("long", "long-three-across", "many-notes")
// One no page holds whole, down to where its first step no longer fits with its notes.
#let halves = "steps-tall"
#let cases = parts.keys().map(name => range(60, if name == halves { 130 } else { 300 },
  step: if name in long { 40 } else { 10 }).map(down => (name, down))).join()

#for (k, (name, down)) in cases.enumerate() {
  set text(dir: if calc.rem(k, 3) == 0 { rtl } else { ltr })
  pagebreak(weak: true)
  // Every other page has a note of its own above the part.
  block(height: down * 1pt, below: 0pt)[Words#if calc.odd(k) { note(0) }#metadata(name + ", "
    + str(down) + "pt down")<case>]
  [#parts.at(name)#metadata(name)<foot>]
}
#context {
  let page(of) = of.location().page()
  let entry(f) = query(footnote.entry).find(e => e.note.location() == f.location())
  for f in query(selector(footnote).before(<lists>)) {
    let case = query(selector(<case>).before(f.location())).last().value
    let after = page(entry(f)) - page(f)
    assert(after == 0, message: case + ": a note is " + str(after) + " pages after its number")
  }
  // The pages' feet are crossed: each part ends on the page it starts down for some, and past it
  // for others.
  for name in parts.keys().filter(name => name != halves) {
    let moved = query(<foot>).zip(query(<case>)).filter(((m, _)) => m.value == name)
      .map(((m, c)) => page(m) - page(c))
    assert(moved.dedup().len() > 1, message: name + " never crosses a page's foot")
  }
}

// Lists that fit a page without their notes, and do not with them.
#[#metadata(none)<lists>]
#for (k, made) in (
  l => unit([Prices], "note", [For one], l),
  l => units(l, [For one.], [By the box.]),
).enumerate() {
  for rows in (15, 16, 17) {
    pagebreak(weak: true)
    [#metadata(str(rows) + " rows")<list>]
    made(sheet((1fr, auto), ([Part], [Price]), ..range(rows).map(i =>
      ([Part #i#if calc.rem(i, 3) == 0 { note(i) }], [12])).flatten()))
  }
}
#context for list in query(<list>) {
  let first = query(selector(footnote).after(list.location())).first()
  let pages = (list, first, query(footnote.entry).find(e => e.note.location() == first.location()))
    .map(m => m.location().page())
  assert(pages.dedup().len() == 1, message: "a list of " + list.value + ", its first row and that "
    + "row's note are on pages " + repr(pages))
}
