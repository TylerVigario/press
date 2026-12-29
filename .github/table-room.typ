// table-room.typ — each part press keeps whole, in a cell of a table that repeats a head, a foot or
// both on each page, or both in each of a page's own columns, by its input `hold`, for
// .github/table-room.sh, which builds it once for each part, by its input `only`. A part is set at
// every length from one that fits between them to one taller than the page, or at those its input
// `at` gives. Compiling asserts that no line is past the end of its page, or over another, that a
// part starts on its table's first page, where nothing is above it, and that a part that fits, in
// one with others that is let break, is still kept whole. Held by `brief`, it is a group with notes,
// over a foot on the template's own page, which takes all of typst's passes at some lengths.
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
#let lines(n) = range(n).map(i => [Line #mark()#(i + 1)]).join(linebreak())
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
  nested: n => unit([Outer], "note", [Holds], tall(n - 3)),
  units: n => units(..smalls(0, 3), tall(n), ..smalls(3, 6)),
  units-first: n => units(tall(n), ..smalls(0, 3)),
  units-two: n => units(..smalls(0, 3), tall(n), ..smalls(3, 5), tall(n - 1), small(5)),
  units-list: n => [+ #units(..smalls(0, 3), tall(n), ..smalls(3, 6))],
  units-grid: n => units(pack: "grid", small(0), tall(n), small(1)),
  // Where a note is on another page than its number is for part-notes.sh, units-notes.sh and
  // sheet-notes.sh. In a page's own columns, one sends such a group from one place to another
  // without settling, whatever room a table leaves it, so none is set there.
  ..if across == 1 {
    let smalls = smalls.with(note: footnote[A note.])
    (
      units-notes: n => units(tall(n), ..smalls(0, 3)),
      units-notes-under: n => units(..smalls(0, 3), tall(n), ..smalls(3, 6)),
      sheet-note: n => sheet([Tall#footnote[A note.]], lines(n)),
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
  (units-list: n => [+ #units(..range(5).map(small), tall(n), ..range(5).map(small))])
}
#metadata(parts.keys())<parts>
// Where a row fits and its note does not, typst can send the sheet from one page to another without
// settling, which is no matter of where the row breaks, so those lengths are left out.
#let lengths(name) = if at != none { at.split(",").map(int) } else if name == "sheet-note" { (6, 9, 10, 12, 13, 14, 15, 16) } else { range(6, 20) }
#let only = sys.inputs.at("only", default: none)
#for (name, part) in parts.pairs().filter(((name, _)) => only in (none, name)) {
  for n in lengths(name) {
    [#metadata((name, n))<case>]
    table(columns: 1fr, ..if hold not in ("foot", "brief") { (head,) }, part(n), ..if hold != "head" { (foot,) })
    pagebreak(weak: true)
  }
}

#context {
  let at(m) = m.location().position()
  // The page a place is on, or the page's own column.
  let page(p) = str(p.page) + "." + str(int(p.x > 302pt))
  // Where the text of each page ends: at its foot, above its notes, or at its margin.
  let ends = (:)
  for m in query(<foot>) + query(footnote.entry) {
    let p = at(m)
    ends.insert(page(p), calc.min(p.y, ends.at(page(p), default: bottom)))
  }
  let wrong = (:)
  let all = query(selector.or(<case>, <line>))
  let starts = all.enumerate().filter(((_, m)) => m.label == <case>).map(((i, _)) => i)
  for (i, from) in starts.enumerate() {
    let (name, n) = all.at(from).value
    let own = all.slice(from + 1, starts.at(i + 1, default: all.len()))
    let places = own.map(at)
    let faults = ()
    if places.any(p => p.y > ends.at(page(p), default: bottom) + 0.1pt) { faults.push("past") }
    let late = page(places.first()) != page(at(all.at(from)))
    if late and hold != "brief" { faults.push("late") }
    // In each column, one line's own place is a line below the last's.
    let seen = (:)
    for p in places {
      let key = repr((p.page, calc.round(p.x.pt() / 40)))
      if seen.at(key, default: ()).any(y => calc.abs(y - p.y) < 6pt) { faults.push("over") }
      seen.insert(key, seen.at(key, default: ()) + (p.y,))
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
