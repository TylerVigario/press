// part-notes-tall.typ — parts that hold several footnotes and are nearly as tall as a page with
// them, set down a page in steps from its top, for .github/part-notes.sh: alone, in a part that
// breaks, under words in one, in a list and in a panel; read each way, with a note of its own on
// the page above it and with none, and under a heading and a résumé's entry(). Compiling asserts
// that each note is on the page its number is on, but for a part under a heading or an entry, which
// is never parted from it, and that no panel is left empty on the page before what it holds.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)
#set page(width: 800pt, height: 400pt, margin: 50pt)

#let note(i) = footnote[Note #i.]
#let u(n, notes: 7) = unit([Part], "note", [One#range(notes).map(note).join[, two]], lorem(n))
#let words = [Words before it.]
// Each by its name.
#let parts = (
  unit: u(200),
  item: item(1, [First#range(7).map(note).join[, two]], lorem(200)),
  in-unit: unit([Whole], "note", [Two], u(180)),
  // The unit that holds it is taller than a page with the notes, so its words stay.
  under-words-parted: unit([Whole], "note", [Two], [#words #u(200)]),
  under-words: unit([Whole], "note", [Two], [#words #u(120)]),
  in-list: list([#words #u(180)]),
  in-panel: panel[#words #u(160)],
)
// One under what is taller until typst has laid the document out twice: it fits, and stays.
#let pass = context {
  let last = query(<pass>).at(0, default: none)
  [#metadata(if last == none { 1 } else { calc.min(last.value + 1, 3) })<pass>]
}
#let settling = "settling"
#let shrinks(down) = context block(below: 0pt, height: {
  let last = query(<pass>).at(0, default: none)
  if last == none or last.value < 2 { down * 1pt } else { 10pt }
})[Words]
// What leads a part, over one of them.
#let led = (
  heading: [== Head#[#metadata("head")<lead>]] + u(200),
  entry: entry([Role#[#metadata("head")<lead>]], [Where], [2026]) + u(200),
)
#let all = parts + led + ((settling): u(200))
// The room a list or a panel leaves is told from what a part needs by less than 10pt.
#let cases = all.keys().map(name => range(10, 150,
  step: if name in ("in-list", "in-panel") { 5 } else { 10 }).map(down => (name, down))).join()

#pass
#for (k, (name, down)) in cases.enumerate() {
  set text(dir: if calc.rem(k, 3) == 0 { rtl } else { ltr })
  pagebreak(weak: true)
  // Every other page has a note of its own above the part.
  if name == settling { shrinks(down) } else {
    block(height: down * 1pt, below: 0pt)[Words#if calc.odd(k) { note(0) }]
  }
  [#metadata((name, down))<case>]
  all.at(name)
  [#metadata(name)<foot>]
}
#context {
  let page(of) = of.location().page()
  let entries = query(footnote.entry)
  let feet = query(<foot>)
  for (k, case) in query(<case>).enumerate() {
    let (name, down) = case.value
    let at = name + ", " + str(down) + "pt down: "
    let held = query(selector(footnote).after(case.location()).before(feet.at(k).location()))
    // The page's own note comes before the mark, so all of these are the part's.
    assert(held.len() == 7, message: at + "it holds " + str(held.len()) + " notes")
    if name in led {
      let lead = query(selector(<lead>).after(case.location())).first()
      assert(page(lead) == page(held.first()), message: at + "it is parted from what leads it")
    } else {
      for f in held {
        let after = page(entries.find(e => e.note.location() == f.location())) - page(f)
        assert(after == 0, message: at + "a note is " + str(after) + " pages after its number")
      }
    }
  }
  // The page's foot is crossed: each part stays with some of its steps, and goes on with others.
  let moved(name) = query(<case>).zip(feet).filter(((c, _)) => c.value.first() == name)
    .map(((c, f)) => page(f) - page(c))
  for name in parts.keys().filter(name => name != "under-words-parted") {
    assert(moved(name).dedup().len() > 1, message: name + " never crosses the page's foot")
  }
  assert(moved(settling).all(m => m == 0), message: settling + ": it goes on, and has room")
}

// A panel whose first thing is a part with notes, after parts that move while typst lays the pages
// out: it goes on whole, and is not left empty at the foot of the page before.
#[#metadata(none)<panels>]
#set page(width: 420pt, height: 420pt, margin: 40pt)
#let noted(count, words) = [Check#range(count).map(i => footnote(lorem(words))).join[, two]]
#for down in range(100, 260, step: 8) {
  pagebreak(weak: true)
  block(height: down * 1pt)[Words]
  item(1, [First], [#noted(4, 15) and #lorem(25)])
  callout(label: "Note", unit([Part], "note", [One], [#noted(4, 1) and #lorem(70)]))
  panel({
    [#metadata(str(down) + "pt down")<panel>]
    decision(2, [What?], [#noted(2, 1) and #lorem(25)])
  })
}
#context {
  let page(of) = of.location().page()
  let entries = query(footnote.entry)
  for f in query(selector(footnote).after(<panels>)) {
    assert(page(entries.find(e => e.note.location() == f.location())) == page(f),
      message: "a note in a row of panels is on another page than its number")
  }
  // press marks where a part's body starts, which is where the panel does.
  for panel in query(<panel>) {
    let body = query(selector(<press-body>).before(panel.location())).last()
    let number = query(selector(footnote).after(panel.location())).first()
    assert(page(body) == page(number), message: "a panel, " + panel.value
      + ", is left empty on the page before what it holds")
  }
}
