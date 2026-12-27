// part-heading.typ — a heading right before a part that holds a footnote, for
// .github/part-heading.sh: each part press keeps whole, and groups of units that fit a page and
// that run past one, set at small steps down a page past its foot, read each way, under one heading
// and under two. Compiling asserts that the last heading, the part's first words and its first note
// are on one page, the part as far under the heading wherever they are, and that what comes after
// the part is as far under it as with no note in it.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)
#set page(width: 500pt, height: 260pt, margin: 40pt)

#let u(note, n: 18) = unit([Part], "note", [One#note], lorem(n))
// Each part at the page's own level, by its name, its first note given it.
#let parts = (
  unit: u,
  several: note => {
    set block(spacing: 21pt)
    u(note + [#footnote[More.]], n: 6)
  },
  never-broken: note => unit([Part], "note", [One#note], lorem(18), breakable: false),
  decision: note => decision(1, [Which#note?], lorem(18)),
  item: note => item(1, [First#note], lorem(18)),
  safety-message: note => safety-message("warning")[Mind#note this. #lorem(18)],
  code: note => code[#raw("first line")#note \ #raw("second line")],
  one-column: note => units(across: 1, u(note), u([])),
  rows: note => units(pack: "grid", u(note, n: 9), u([], n: 9)),
  pair: note => units(u(note, n: 9), u([], n: 9)),
  long: note => units(..range(12).map(i => u(if i == 0 { note } else { footnote[More.] }))),
)
#let cases = parts.pairs().map(((name, part)) => range(0, 180, step: 6).map(down =>
  (name, part, down))).join()

#for (k, (name, part, down)) in cases.enumerate() {
  set text(dir: if calc.rem(k, 3) == 0 { rtl } else { ltr })
  pagebreak(weak: true)
  block(height: down * 1pt, below: 0pt)[Words#metadata(name + ", " + str(down) + "pt down")<case>]
  if calc.odd(k) [= First]
  [== Head#metadata(k)<head>]
  part([#metadata(k)<part>#footnote[Note.]])
}
#context {
  let page(of) = of.location().page()
  let entries = query(footnote.entry)
  let (stayed, moved, under) = ((), (), (:))
  for (case, head, part) in query(<case>).zip(query(<head>), query(<part>)) {
    let note = query(selector(footnote).after(part.location())).first()
    let pages = (head, part, entries.find(e => e.note.location() == note.location())).map(page)
    assert(pages.dedup().len() == 1, message: case.value
      + ": the heading, its part and the part's note are on pages " + repr(pages))
    let name = case.value.split(",").first()
    let gap = part.location().position().y - head.location().position().y
    under.insert(name, under.at(name, default: ()) + (gap,))
    assert(calc.abs(gap - under.at(name).first()) < 0.01pt, message: case.value + ": the part is "
      + repr(gap) + " under its heading, and otherwise " + repr(under.at(name).first()))
    if pages.first() == page(case) { stayed.push(name) } else { moved.push(name) }
  }
  // The page's foot is crossed: each part stays with some of its steps, and goes on with others.
  for name in parts.keys() {
    assert(name in stayed and name in moved, message: name + " never crosses the page's foot")
  }
}

// What comes after a part is as far under it whether the part holds a note or a number that is
// raised like one's, in a document that sets its blocks further apart too.
#let spaced(apart) = for (name, part) in parts.pairs().filter(((name, _)) => name != "long") {
  for note in (super[1], footnote[Note.]) {
    pagebreak(weak: true)
    [#metadata(name)<top>]
    part(note)
    [#metadata(name + ", " + apart + ",")<under>After.]
  }
}
#set page(height: 500pt)
#spaced("as it is")
#[
  #set block(spacing: 21pt)
  #spaced("blocks 21pt apart")
]
#context {
  let y(m) = m.location().position().y
  for ((a, b), (c, d)) in query(<under>).zip(query(<top>)).chunks(2, exact: true) {
    let (bare, noted) = (y(a) - y(b), y(c) - y(d))
    assert(calc.abs(bare - noted) < 0.01pt, message: a.value + " puts what is under it "
      + repr(noted - bare) + " further down with a note than without")
  }
}

// A part told never to break that is taller than its page, at the end of a list with a note after
// it: as sticky as a heading, it stops the build, with a tag that typst would split up
// (typst/typst#8915).
#for note in (none, footnote[Note.]) {
  pagebreak(weak: true)
  [+ #unit([Part], "note", [One#note], lorem(500), breakable: false)]
  [After#footnote[Note.].]
}
