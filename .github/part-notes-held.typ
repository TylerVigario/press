// part-notes-held.typ — what a part that can break holds, with footnotes in its first lines, set
// down a page in steps from its top, for .github/part-notes.sh: words, a part nearly as tall as a
// page and tall parts in a group, in a callout, a panel, an addendum(), a callout round a panel,
// and a unit() and an item() taller than a page; read each way, with a note of its own on the page
// above it and with none. Compiling asserts that each note is on the page its number is on, and the
// part's label on the page of the first words under it; that a part stays where it has room,
// however tall what is above it was while typst laid the page out; and that a heading, on one line
// or on more, and a résumé's entry() stay with the part they lead.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)
#set page(width: 800pt, height: 400pt, margin: 50pt)

#let note(i) = footnote[Note #i.]
#let numbers(n) = range(n).map(note).join[, two]
#let u(n, notes: 7) = unit([Part], "note", [One#numbers(notes)], lorem(n))
#let label = [Label#[#metadata("label")<label>]]
#let first = [#metadata("first")<first>]
#let many = [Check#first#numbers(6) #lorem(150)]
#let tall = first + u(180)
#let group-tall = first + units(..range(4).map(i => u(120, notes: 3)))
// Units that fill the page they start on, and go on to the next.
#let group = first + units(..range(6).map(i => u(30, notes: 1)))
// Each by its name.
#let parts = (
  callout: callout(label: label, many),
  callout-tall: callout(label: label, tall),
  callout-group-tall: callout(label: label, group-tall),
  panel: panel(label: label, many),
  panel-tall: panel(label: label, tall),
  addendum: addendum([2026], label: label, many),
  nested: callout(label: label, panel(many)),
  unit: unit(label, "note", [Whole], many + lorem(200)),
  item-tall: item(1, label, tall + lorem(200)),
)
#let all = parts + (group: callout(label: label, group))
// The words above are as tall as they are on typst's first two passes, then shorter; or as tall,
// and with notes that go.
#let pass = context {
  let last = query(<pass>).at(0, default: none)
  [#metadata(if last == none { 1 } else { calc.min(last.value + 1, 3) })<pass>]
}
#let early() = {
  let last = query(<pass>).at(0, default: none)
  last == none or last.value < 2
}
#let settling = (
  shrinks: down => context block(below: 0pt,
    height: if early() { down * 1pt } else { 10pt })[Words],
  loses-notes: down => context block(below: 0pt, height: 100pt)[Words#if early() { numbers(8) }],
)
// What leads a part, over one of them.
#let led = (
  heading: [== Head#label],
  long-heading: [== Head#label #lorem(60)],
  entry: entry([Role#label], [Where], [2026]),
)
#let cases = (all.keys() + led.keys() + settling.keys()).map(name =>
  range(10, 250, step: 20).map(down => (name, down))).join()

#pass
#for (k, (name, down)) in cases.enumerate() {
  set text(dir: if calc.rem(k, 3) == 0 { rtl } else { ltr })
  pagebreak(weak: true)
  if name in settling { (settling.at(name))(down) } else {
    // Every other page has a note of its own above the part.
    block(height: down * 1pt, below: 0pt)[Words#if calc.odd(k) { note(0) }]
  }
  [#metadata((name, down))<case>]
  if name in led {
    led.at(name)
    callout(many)
  } else if name in settling { parts.callout } else { all.at(name) }
}
#[#metadata(none)<end>]
#context {
  let page(of) = of.location().page()
  let entries = query(footnote.entry)
  let (stays, goes) = ((), ())
  for (case, label, first) in query(<case>).zip(query(<label>), query(<first>)) {
    let (name, down) = case.value
    let at = name + ", " + str(down) + "pt down: "
    // The title of a part taller than a page can part from its words, with notes or none.
    if name not in ("unit", "item-tall") {
      assert(page(label) == page(first), message: at + "its label is on page "
        + str(page(label)) + ", and the words under it on page " + str(page(first)))
    }
    if page(first) == page(case) { stays.push(name) } else { goes.push(name) }
    if name in settling or (name == "group" and down <= 130) {
      assert(page(first) == page(case), message: at + "it goes on, and has room")
    }
  }
  for f in query(selector(footnote).before(<end>)) {
    let (name, down) = query(selector(<case>).before(f.location())).last().value
    if name in led { continue }
    let after = page(entries.find(e => e.note.location() == f.location())) - page(f)
    assert(after == 0, message: name + ", " + str(down) + "pt down: a note is " + str(after)
      + " pages after its number")
  }
  // The page's foot is crossed: each part stays with some of its steps, and goes on with others.
  for name in parts.keys() {
    assert(name in stays and name in goes, message: name + " never crosses the page's foot")
  }
}

// On a smaller page, units let break, with notes in their titles, which stay with them where the
// words under them go on.
#set page(width: 420pt, height: 420pt, margin: 40pt)
#[#metadata(none)<small>]
#for down in range(0, 30, step: 5) {
  pagebreak(weak: true)
  block(height: down * 1pt, below: 0pt)[Words]
  callout(label: [Label], units(..range(4).map(i =>
    unit([Part], "note", [One#if i < 2 { footnote(lorem(15)) }], lorem(110)))))
}
#context for e in query(selector(footnote.entry).after(<small>)) {
  assert(e.location().page() == e.note.location().page(),
    message: "a note in a title is on another page than its number")
}
