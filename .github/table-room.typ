// table-room.typ — each part press keeps whole, in a cell of a table that repeats a head, a foot or
// both on each page, or both in each of a page's own columns, by its input `hold`, for
// .github/table-room.sh, which builds it once for each part, by its input `only`. A part is set at
// every length from one that fits between them to one taller than the page, or at those its input
// `at` gives. Compiling asserts that no line is past the end of its page, or over another, that a
// part starts on its table's first page, where nothing is above it, and that a part that fits, in
// one with others that is let break, is still kept whole. With its input `note`, the part holds a
// footnote, words stand above the table, and each note is on its number's page: a part starts the
// table's second page only where it is whole there. With `note` as `next`, a small part with the
// note comes right after it instead. Held by `bare`, it is in a table that repeats nothing, and by
// `list` or `page`, in no table. Held by `brief`, it is a group with notes, over a foot on the
// template's own page, which takes all of typst's passes at some lengths.
#import "/lib.typ": *

#set document(title: [Probe], author: "press") if sys.inputs.at("hold", default: "") != "brief"
#let hold = sys.inputs.at("hold", default: "both")
#let across = if hold == "columns" { 2 } else { 1 }
#show: it => if hold == "brief" { brief(title: [Probe], author: "press", it) } else {
  set text(font: face-text, size: 9pt)
  set par(spacing: 6pt)
  set page(width: 36pt + 284pt * across, height: 280pt, margin: 36pt, columns: across)
  set columns(gutter: 36pt)
  it
}
// Where a page's text ends. In `brief`, a table's foot is always above it.
#let bottom = if hold == "brief" { calc.inf * 1pt } else { 244pt }
#let mark(..it) = [#metadata(it.pos())<line>]
// Lines a part is as tall as, each saying where it stands.
#let next = sys.inputs.at("note", default: none) == "next"
#let noted = sys.inputs.at("note", default: none) != none and not next
#let lines(n) = range(n).map(i => {
  [Line #mark(..if i == n - 1 { ("last",) })#(i + 1)]
  if noted and i == 1 { footnote[Its note.] }
}).join(linebreak())
#let tall(n, ..args) = unit([Tall], "note", [Check], lines(n), ..args)
// One that fits, which says where it starts and ends.
#let small(i, note: none, rows: 0) = unit([Small], "note", [Check#mark(i, "from")],
  [One#note\ #range(rows).map(_ => [One\ ]).join()End#mark(i, "to")])
#let smalls(from, to, ..args) = range(from, to).map(small.with(..args))
#let rows(from, to) = range(from, to).map(i => ([Small#mark(i, "from")], [End#mark(i, "to")])).flatten()
#let sheet = sheet.with((1fr, 1fr), ([Part], [Work]))

#let parts = (
  unit: n => tall(n),
  decision: n => decision([1], [Which?], lines(n)),
  item: n => item([1], [Tall], lines(n)),
  steps: n => steps(([Tall], lines(n)), ([Next], [One])),
  safety: n => safety-message("warning", lines(n)),
  code: n => code(lines(n)),
  list: n => [+ #tall(n)],
  several: n => { tall(n); small(0); tall(n - 1); small(1) },
  // A part in another, which is taller than its page has room for and is let break as well.
  nested: n => unit([Outer], "note", [Holds#mark("title")], tall(n - 3)),
  nested-item: n => item([1], [Tall#mark("title")], tall(n - 3)),
  // And in one that always breaks.
  nested-callout: n => callout(label: [Holds#mark("title")], tall(n - 2)),
  nested-panel: n => panel(label: [Holds#mark("title")], tall(n - 2)),
  nested-addendum: n => addendum([2026#mark("title")], tall(n - 2)),
  nested-breaks: n => unit([Outer], "note", [Holds#mark("title")], tall(n - 3), breakable: true),
  // Between a head and a foot a page has room for the titles of three and one line, and typst ends
  // no page on a paragraph's first.
  ..if hold not in ("both", "columns") {
    let deep(n, body) = item([1], [Tall#mark("title")],
      unit([Outer], "note", [Holds#mark("title")], { tall(n - 5); body }))
    (
      nested-deep: n => deep(n, none),
      nested-deep-under: n => deep(n, [Under it]),
      nested-deep-callout: n => unit([Outer], "note", [Holds#mark("title")],
        callout(label: [Holds#mark("title")], tall(n - 4))),
      // A label that typst sets on more lines than one as wide as the page would take.
      nested-callout-long: n => pad(right: 40%, callout(
        label: [Holds#mark("title") more words than it has room for on a line, or on two],
        tall(n - 4))),
      nested-deep-labels: n => addendum([2026#mark("title")],
        panel(label: [Holds#mark("title")], tall(n - 4))),
      nested-units-labels: n => addendum([2026#mark("title")],
        panel(label: [Holds#mark("title")], units(tall(n - 4), tall(n - 4)))),
      nested-deep-unlabelled: n => callout(panel(label: [Holds#mark("title")], tall(n - 3))),
      nested-units-callout: n => unit([Outer], "note", [Holds#mark("title")], breakable: true,
        callout(label: [Holds#mark("title")], units(tall(n - 6), small(0), small(1)))),
      // One that fits a page under the title, in a part the words after it make too tall for one.
      nested-small: n => {
        lines(n)
        unit([Outer], "note", [Holds#mark("title")], { small(0, rows: 3); lines(16) })
      },
    )
  },
  // A group in columns opens the other's body. Only its first unit is let break: the next can be as
  // tall, out of a table, and is whole.
  nested-units: n => unit([Outer], "note", [Holds#mark("title")], units(tall(n - 3),
    small(0, rows: if hold in ("page", "list") { calc.min(n - 5, 9) } else { 0 }))),
  nested-units-same: n => unit([Outer], "note", [Holds#mark("title")],
    units(..range(3).map(_ => tall(n - 3)))),
  nested-under: n => unit([Outer], "note", [Holds#mark("title")], { tall(n - 5); [Under it] }),
  ..if noted {
    (
      nested-sheet: n => unit([Outer], "note", [Holds], sheet([Tall], lines(n - 3))),
      // The row after a tall one has notes of its own, which take their room on its page too.
      units-grid-notes: n => {
        let small = small.with(note: footnote[A note.])
        units(pack: "grid", small(0), tall(n), small(1), small(2))
      },
    )
  },
  units: n => units(..smalls(0, 3), tall(n), ..smalls(3, 6)),
  units-one: n => units(tall(n)),
  units-first: n => units(tall(n), ..smalls(0, 3)),
  units-two: n => units(..smalls(0, 3), tall(n), ..smalls(3, 5), tall(n - 1), small(5)),
  units-list: n => [+ #units(..smalls(0, 3), tall(n), ..smalls(3, 6))],
  units-grid: n => units(pack: "grid", small(0), tall(n), small(1)),
  units-grid-two: n => units(pack: "grid", tall(n), tall(n - 1), small(0), small(1)),
  // Where a note is on another page than its number is for part-notes.sh, units-notes.sh and
  // sheet-notes.sh. In a page's own columns, one sends such a group from one place to another
  // without settling, whatever room a table leaves it, so none is set there.
  ..if across == 1 {
    let smalls = smalls.with(note: footnote[A note.])
    (
      units-notes: n => units(tall(n), ..smalls(0, 3)),
      units-notes-under: n => units(..smalls(0, 3), tall(n), ..smalls(3, 6)),
    )
  },
  // A unit of words with units among them is let break, and those are not.
  units-words: n => units(small(0), [#lines(n - 7)#smalls(1, 4, rows: 4).join()], small(4)),
  sheet: n => sheet([Tall], lines(n)),
  sheet-rows: n => sheet(..rows(0, 3), [Tall], lines(n), ..rows(3, 6)),
  sheet-several: n => sheet(..range(5).map(i => ([Tall], lines(n - i))).flatten(), ..rows(0, 2)),
  sheet-foot: n => sheet(..rows(0, 1), [Tall], lines(n), table.footer([Sum], [One#mark()])),
  sheet-across: n => sheet(across: 2, ..rows(0, 3), [Tall], lines(n), ..rows(3, 6)),
)

#let head = table.header[*Head* \ Row \ Row]
#let foot = table.footer[#metadata(none)<foot>*Foot* \ Row \ Row#if hold == "brief" [ \ Row \ Row]]
#let at = sys.inputs.at("at", default: none)
#let parts = if hold != "brief" { parts } else {
  let small(i) = unit([Small], "note", [Check], [One#footnote[A note.]])
  let tall(n) = unit([Tall], "note", [Check], [One#footnote[A note.] \ #lines(n - 1)])
  (
    units-list: n => [+ #units(..range(5).map(small), unit([Tall], "note", [Check], lines(n)),
      ..range(5).map(small))],
    // The row after the tall one fits under it, but not with the notes of both.
    units-grid: n => units(pack: "grid", small(0),
      tall(n), small(1), small(2)),
    // The title fits where the first part ends, and the one under it, with its note, does not.
    nested: n => { tall(36); unit([Outer], "note", [Holds], tall(n)) },
  )
}
// With a note, each part that keeps it with its number at any length. A row of a sheet that splits
// under others, or a unit after others in a group, can leave it on another page than its number,
// and a group between a head and a foot can go back and forth. In the page itself, only sheets are
// set: part-notes.sh sets the rest there.
#let sheets = ("sheet", "sheet-foot", "sheet-across")
// A part in another that is let break can go on to the next page with its own note and break there,
// and leave the title, so with one, where these start is not looked at.
#let nested = ("nested", "nested-item", "nested-sheet")
#let titled = parts.keys().filter(name => name.starts-with("nested") and name != "nested-sheet")
#let parts = if noted {
  for name in sheets + if hold != "page" {
    ("unit", "decision", "item", "steps", "safety", "code", "list", "several", "units-grid",
      "units-grid-two", "units-grid-notes")
  } + if hold in ("head", "foot") { ("units-first",) } + if hold == "foot" { nested } {
    ((name): parts.at(name))
  }
} else if next {
  for name in ("unit", "decision", "item", "code", "units-one", "units-grid", ..titled) {
    ((name): n => { parts.at(name)(n); small(9, note: footnote[A note.]) })
  }
  // The part with the note is in the other too, after the tall one or as the tall one.
  let small = small.with(note: footnote[A note.])
  (
    nested-two: n => { small(0, rows: 4); item([1], [Tall], { tall(n); small(1) }) },
    nested-noted: n => steps(([One], unit([First], "note", [Check#mark()], [One])),
      ([Two], unit([Tall], "note", [Check], [One#footnote[A note.] \ #lines(n - 1)]))),
    // A group whose first unit breaks under one title or two, and a later one has the note.
    nested-units-noted: n => unit([Outer], "note", [Holds#mark("title")],
      units(tall(n - 3), small(1))),
    nested-units-deep: n => unit([Outer], "note", [Holds#mark("title")],
      unit([Inner], "note", [Holds#mark("title")], units(tall(n - 5), small(1)))),
  )
} else if hold in ("page", "list", "bare") {
  for name in titled { ((name): parts.at(name)) }
} else { parts }
#metadata(parts.keys())<parts>
#let lengths = if at != none { at.split(",").map(int) } else { range(6, 20) }
// Where typst still leaves a note behind: those of what comes after a tall unit in a grid, and that
// of a part that fits a page under a title but for its note. And where a title is still left alone
// in a table's cell, over a group of units with a note in a later one.
#let unset = (units-grid-notes: (9, 10), nested-noted: (7,),
  nested-units-noted: (list: (), bare: (11, 12)).at(hold, default: (8, 9)),
  nested-units-deep: (list: (), bare: range(10, 15)).at(hold, default: range(6, 11)))
#let only = sys.inputs.at("only", default: none)
#for (name, part) in parts.pairs().filter(((name, _)) => only in (none, name)) {
  for n in lengths.filter(n => n not in unset.at(name, default: ())) {
    [#metadata((name, n))<case>]
    if noted [Words \ above it]
    if hold == "page" { part(n) } else if hold == "list" [+ #part(n)] else {
      table(columns: 1fr, ..if hold not in ("foot", "brief", "bare") { (head,) }, part(n),
        ..if hold not in ("head", "bare") { (foot,) })
    }
    pagebreak(weak: true)
  }
}

#context {
  let at(m) = m.location().position()
  let entries = query(footnote.entry)
  // The page a place is on, or the page's own column.
  let page(p) = str(p.page) + "." + str(int(p.x > 302pt))
  // Where the text of each page ends: at its foot, above its notes, or at its margin.
  let ends = (:)
  for m in query(<foot>) + entries {
    let p = at(m)
    ends.insert(page(p), calc.min(p.y, ends.at(page(p), default: bottom)))
  }
  let wrong = (:)
  let all = query(selector.or(<case>, <line>, footnote))
  let starts = all.enumerate().filter(((_, m)) => m.at("label", default: none) == <case>)
    .map(((i, _)) => i)
  for (i, from) in starts.enumerate() {
    let (name, n) = all.at(from).value
    let own = all.slice(from + 1, starts.at(i + 1, default: all.len()))
    let numbers = own.filter(m => (noted or next or hold == "brief") and m.func() == footnote)
    let own = own.filter(m => m.func() != footnote)
    let places = own.map(at)
    let faults = ()
    if places.any(p => p.y > ends.at(page(p), default: bottom) + 0.1pt) { faults.push("past") }
    let late = page(places.first()) != page(at(all.at(from)))
    // One with a note starts the next page where it fits there with its note, and not here.
    let last = own.position(m => m.value == ("last",))
    let whole = noted and last != none and page(places.first()) == page(places.at(last))
    if late and not whole and hold != "brief" and not (noted and name in nested) {
      faults.push("late")
    }
    for m in numbers {
      let entry = entries.find(e => e.note.location() == m.location())
      if entry.location().page() != m.location().page() { faults.push("note") }
    }
    // In each column, one line's own place is a line below the last's.
    let seen = (:)
    for p in places {
      let key = repr((p.page, calc.round(p.x.pt() / 40)))
      if seen.at(key, default: ()).any(y => calc.abs(y - p.y) < 6pt) { faults.push("over") }
      seen.insert(key, seen.at(key, default: ()) + (p.y,))
    }
    for (i, m) in own.enumerate().filter(((_, m)) => not noted and m.value == ("title",)) {
      if page(places.at(i)) != page(places.at(i + 1)) { faults.push("alone") }
    }
    for (m, p) in own.zip(places).filter(((m, _)) => m.value.at(1, default: "") == "from") {
      let to = at(own.find(t => t.value == (m.value.first(), "to")))
      if page(to) != page(p) or to.y < p.y { faults.push("split") }
    }
    if faults != () {
      wrong.insert(name, wrong.at(name, default: ()) + (str(n) + " " + faults.dedup().join("+"),))
    }
  }
  if wrong != (:) {
    panic(wrong.pairs().map(((name, at)) => name + ": " + at.join(", ")).join("; "))
  }
}
