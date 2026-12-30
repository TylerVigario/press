// part-notes-foot.typ — a callout, a panel and an addendum() that a page holds with their
// footnotes, set down a page in steps to its foot, for .github/part-notes.sh: in the page, right
// under a heading, first in a list's item, in a cell under a header its table repeats, and in the
// first of a page's own columns, first in a panel there too; and a callout round one tall thing
// typst cannot break, first in a panel, further down a unit() and under words that shrink while
// typst settles too; read each way, with a footnote on the page above it and with none. Compiling
// asserts that each note is in the column its number is in; that a part goes on to the next only
// where its own has no room for it and its notes, and then whole, to its top; that the heading or
// the item's number right before it is with it; that a callout whose note is in another inside it,
// or in a sheet(), is not sent on for that one; and that one under words that shrank stands where
// it does under words that did not.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)
#set page(width: 300pt, height: 300pt, margin: 50pt)

#let mark(name) = [#metadata(name)<at>]
#let notes(n) = range(n).map(i => footnote[Note #i.]).join[, two]
#let words(n) = [Check#mark("from")#notes(n) the valve, then the gauge, and read it twice before the
  pump starts.#mark("to")]
// A callout round one thing typst cannot break.
#let boxed(tall, n) = callout[#box(height: tall, width: 50%, fill: gray)#mark("from")#notes(
  n)#mark("to")]
#let parts = (
  callout: callout(words(1)),
  callout-notes: callout(label: [Mind], words(3)),
  panel: panel(words(1)),
  addendum: addendum([2026], words(1)),
  nested: callout[Outer#mark("outer") \ One \ Two \ Three #callout(words(1))],
  lines: callout[Check#mark("from") \ One \ Two \ Three \ Four#notes(1) \ Five \ Six#mark("to")],
  sheeted: callout[Outer#mark("outer")#notes(1) \ One #sheet((1fr, 1fr), ([A], [B]), [c], [d],
    [e#mark("from")#footnote[Note 1.]], [f])],
  low: boxed(30pt, 3), mid: boxed(75pt, 3), tall: boxed(90pt, 3), taller: boxed(105pt, 3),
  tallest: boxed(118pt, 1),
)
#let usual = ("callout", "callout-notes", "panel", "addendum", "nested", "lines")
// The words above are taller on typst's first pass, on which nothing has a place.
#let early() = query(<case>) == ()
#let holds = (
  page: (above, part) => above() + part,
  heading: (above, part) => above() + [== Head#mark("lead")] + part,
  item: (above, part) => above() + enum(numbering: _ => [1.#mark("lead")], part),
  head: (above, part) => table(columns: 1fr, table.header[*Head*],
    above(more: -15pt) + part),
  shrinks: (above, part) => context above(more: if early() { 45pt } else { 0pt }) + part,
  shrinks-less: (above, part) => context above(more: if early() { 14pt } else { 0pt }) + part,
  panel: (above, part) => above() + panel(part),
  unit: (above, part) => above() + unit([Part], "note", [Check], [Over it. #part]),
)
#let cases(within, names, downs: range(10, 140, step: 10)) = for hold in within {
  for (i, name) in names.enumerate() {
    // The first has nothing above it.
    for (k, down) in (none, ..downs).enumerate() {
      set text(dir: if calc.rem(i + k, 3) == 0 { rtl } else { ltr })
      [#metadata((hold + ", " + name, down))<case>]
      let above(more: 0pt) = if down != none {
        block(height: down * 1pt + more)[Words#if calc.even(i + k) {
          footnote(lorem(20))
        }#place(bottom, mark("above"))]
      }
      holds.at(hold)(above, parts.at(name))
      pagebreak(weak: true)
    }
  }
}
// typst takes several GB for them all at once, so part-notes.sh builds them in halves.
#let half = sys.inputs.at("half", default: none)
#if half != "1" { cases(("page", "heading", "item", "head"), usual) }
#if half != "0" {
  cases(("page", "shrinks-less"), ("tall", "tallest"))
  cases(("item", "panel", "unit", "shrinks"), ("tall",))
  cases(("page",), ("sheeted",))
  cases(("item",), ("mid",))
  cases(("heading",), ("taller",))
  // typst sets the item lower than it laid it out, by less than a point, for its number.
  cases(("item",), ("addendum",), downs: range(110, 126))
}
#set page(width: 520pt, columns: 2)
#[#metadata("columns")<columns>]
#if half != "0" {
  cases(("page", "heading", "panel"), usual)
  cases(("page", "shrinks"), ("low", "tall"))
}

#context {
  let foot = 250pt
  let at(m) = m.location().position()
  // The page a place is on, and which of the page's own columns.
  let columns = at(query(<columns>).first()).page
  let column(m) = (at(m).page, at(m).x > 260pt and at(m).page >= columns)
  let entries = query(footnote.entry)
  let entry(f) = entries.find(e => e.note.location() == f.location())
  let all = query(selector.or(<case>, <at>, footnote))
  let starts = all.enumerate().filter(((_, m)) => m.at("label", default: none) == <case>)
    .map(((i, _)) => i)
  let (stays, goes, tops, went) = ((), (), (:), (:))
  let wrong = ()
  for (i, start) in starts.enumerate() {
    let own = all.slice(start + 1, starts.at(i + 1, default: all.len()))
    let (name, down) = all.at(start).value
    let told(fault) = name + ", " + str(down) + "pt down: " + fault
    let of(value) = own.find(m => m.func() == metadata and m.value == value)
    let (above, from, to, lead, outer) = ("above", "from", "to", "lead", "outer").map(of)
    if down == none { tops.insert(name, at(from).y); continue }
    let notes = own.filter(m => m.func() == footnote)
    let first = if outer != none { outer } else { from }
    if lead != none and column(lead) != column(first) {
      wrong.push(told("it leaves what leads it behind"))
    }
    // Right under a heading no page has room for this one and its notes twice, and so for a push.
    if name == "heading, taller" { continue }
    if notes.any(f => column(entry(f)) != column(f)) {
      wrong.push(told("a note is not with its number"))
    }
    // Under words that shrink it stands where it does under as many that do not.
    let (hold, part) = name.split(", ")
    let same = repr((part, down, at(above).page >= columns))
    if hold == "page" { went.insert(same, column(first) != column(above)) }
    if hold.starts-with("shrinks") and went.at(same) != (column(first) != column(above)) {
      wrong.push(told("it stands elsewhere than under words that never shrank"))
    }
    let left = foot - at(above).y
    if column(first) == column(above) { stays.push(name) } else {
      goes.push(name)
      if outer != none {
        let has-room = left > if part == "nested" { 125pt } else { 100pt }
        if has-room { wrong.push(told("it goes on for the note of one inside it")) }
        continue
      }
      if column(to) != column(from) { wrong.push(told("it goes on, and breaks")) }
      // From under the words over it in the unit it goes to the padding's edge.
      if name == "unit, tall" { continue }
      // An item's number, which typst sets beside its first line, can move it by less than that.
      if calc.abs(at(from).y - tops.at(name)) > 1pt {
        wrong.push(told("it starts " + repr(at(from).y - tops.at(name)) + " from the top"))
      }
      // What it takes with its notes, the note above it, and the padding of the panel it is in.
      let own = notes.filter(f => column(f) == column(from))
      let takes = at(to).y - 50pt + foot - at(entry(own.first())).y + 70pt
      if hold == "panel" { takes += 20pt }
      if left >= takes { wrong.push(told("it goes on, and has room")) }
    }
  }
  // The panel and the unit have no room for it under any words.
  let never = ("panel, tall", "unit, tall", "heading, taller")
  for name in tops.keys().filter(name => name not in never) {
    if name not in stays or name not in goes { wrong.push(name + " never crosses the page's foot") }
  }
  if wrong != () { panic(wrong.join("; ")) }
}
