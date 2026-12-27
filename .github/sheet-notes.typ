// sheet-notes.typ — sheets whose rows hold footnotes, set down a page in steps past its foot, for
// .github/sheet-notes.sh: every kind of sheet, in one, two and three columns, read each way, with a
// note of their own on the page above them and with none, in the page itself and in what typst
// breaks across pages. Compiling asserts that each row's note is on the row's page, that a heading
// right before a sheet is on its first row's, that a sheet in columns fills them, that one with few
// notes goes on from a page only where it is full, and that a column is as wide on every page. Then
// come sheets whose page's notes typst shares with something beside them, which press leaves to it.
// Of every sheet it asserts that each row is drawn once, on the page and above its notes.
//
// `--input part=0`, 1 or 2 takes a third of the kinds, for the script to build side by side;
// `--input part=one` takes sheets of one note each, in text smaller than the page's, in a document
// where no page has two, so that their size shows only in how far each is above its page's foot;
// and `--input part=lines` draws one sheet alone, whose lines name their rows, for it to count.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 9pt)
#set page(width: 320pt, height: 280pt, margin: 36pt)

#let mark(name, value) = [#metadata(value)#name]
// The rows of a sheet, two cells to each, every other one with a note.
#let rows-of(noted, long: none, note: i => [Note #i.]) = range(24).map(i => (
  [Row #i#mark(<row>, i)#if noted(i) { footnote(note(i)) }#if i == long [, a longer one]],
  [#mark(<second>, i)#(i * i)],
))
#let rows = rows-of(calc.even, long: 17)
#let r = rows.flatten()
// Rows of one height with two notes among them, which typst keeps with their rows by itself.
#let few = rows-of(i => i in (2, 5)).flatten()
#let head = ([Part], [No.])
#let s = sheet.with((1fr, auto), head)
#let kinds = (
  plain: s(..r),
  own-widths: sheet((auto, auto), head, ..r),
  whole-rows: s(breakable: false, ..r),
  two-across: s(across: 2, ..r),
  three-across: s(across: 3, ..r),
  own-widths-across: sheet((auto, auto), head, across: 2, ..r),
  footer: s(..r, table.footer([Total], [9])),
  footer-once: s(across: 2, ..r, table.footer(repeat: false,
    [In all \ and in \ total#footnote[Of all.]], [9])),
  header-note: sheet((1fr, auto), ([Part#footnote[Of the head.]], [No.]), across: 2, ..r),
  short: s(across: 2, ..r.slice(0, 6)),
  spans: s(..rows.enumerate().map(((i, (a, b))) => if calc.rem(i, 4) != 1 { (a, b) } else {
    (table.cell(rowspan: 2, a), b, [#i]) }).flatten()),
  small: text(size: 7pt, s(..r)),
  panel: panel(s(..r)),
  cell: grid(columns: (1fr, 40pt), gutter: 6pt, s(..r), [Beside]),
  item: list([Lead #s(..r)], [Next]),
  steps: steps(([One], s(across: 2, ..r)), ([Two], [Next])),
  few: s(across: 2, ..few),
  few-in-panel: panel(s(across: 2, ..few)),
  // From the page after the one its unit starts on, where little of that is left.
  few-in-unit: unit([Label], "note", [Lead], s(across: 2, ..few)),
  // Under a head on every page, which leaves so little of each that the sheet takes several.
  few-in-cell: table(columns: 1, inset: (x: 5pt, top: 20pt, bottom: 5pt),
    table.header(block(height: 20pt)[Each page]), s(across: 2, ..few)),
)
// One note each, which typst prints at the page's size and width and not at those of the text it is
// in. A long one can go on to the next page, or fit only where its row starts that page.
#let one(row, ..note) = rows-of(i => i == row, ..note).flatten()
#let words(n) = (note: _ => lorem(n))
#let ones = (
  one-in-unit: unit([Label], "note", [Lead], s(across: 2, ..one(2, ..words(40)))),
  first-in-unit: unit([Label], "note", [Lead], s(across: 2, ..one(0, ..words(40)))),
  long-in-unit: unit([Label], "note", [Lead], s(across: 2, ..one(2, ..words(70)))),
  one-small: text(size: 6pt, s(across: 2, ..one(2))),
)
// What typst shares a page's notes between, and so breaks by itself.
#let shared = (
  columns: columns(2, s(..r)),
  side-by-side: grid(columns: (1fr, 1fr), gutter: 6pt, s(..r), s(..r)),
  bottom: align(bottom, s(..r)),
)
#let across = (two-across: 2, three-across: 3, own-widths-across: 2, footer-once: 2, header-note: 2,
  short: 2, steps: 2, few: 2, few-in-panel: 2, few-in-unit: 2,
  few-in-cell: 2, one-in-unit: 2, first-in-unit: 2, long-in-unit: 2, one-small: 2)

#let part = sys.inputs.part
#if part == "lines" {
  // A rule under row 10, one down the sheet, and one beside rows 3 to 11, each a colour of its own.
  s(..r, table.hline(y: 12, stroke: 1pt + rgb("#fe0001")),
    table.vline(x: 1, stroke: 1pt + rgb("#00fe01")),
    table.vline(x: 0, start: 4, end: 13, stroke: 1pt + rgb("#0100fe")))
} else if part == "one" {
  set text(size: 12pt)
  for (name, body) in ones {
    for down in (8, 16, 24, 40) {
      pagebreak(weak: true)
      block(height: down * 1pt, below: 0pt)[#mark(<case>, (name: name, down: down))]
      [== Head #mark(<head>, none)]
      [#body#mark(<foot>, none)]
    }
  }
} else {
  let kinds = (kinds + shared).pairs().enumerate().filter(((k, _)) => str(calc.rem(k, 3)) == part)
  for (k, (name, body)) in kinds {
    // The short one goes down in small steps, to where one of its notes fits and the next does not.
    for j in range(if name == "short" { 12 } else { 6 }) {
      let down = if name == "short" { 100 + j * 4 } else { j * 32 + calc.rem(k * 7, 16) }
      set text(dir: if calc.odd(j) { rtl } else { ltr })
      pagebreak(weak: true)
      block(height: down * 1pt, below: 0pt)[Words#if calc.rem(j, 4) > 1 [#footnote[Above.]]#mark(
        <case>, (name: name, down: down))]
      [== Head #mark(<head>, none)]
      [#body#mark(<foot>, none)]
    }
  }
}

#context if part != "lines" {
  let page-of(it) = it.location().page()
  // The highest note on each page, and the page each is on, by its number's place.
  let (tops, printed) = ((:), (:))
  for e in query(footnote.entry) {
    let at = e.location().position()
    tops.insert(str(at.page), calc.min(at.y, tops.at(str(at.page), default: 280pt - 36pt)))
    printed.insert(repr(e.note.location().position()), at.page)
  }
  for (case, foot) in query(<case>).zip(query(<foot>)) {
    let (name, down) = case.value
    let of(it) = query(selector(it).after(case.location()).before(foot.location()))
    let says(what) = name + ", " + str(down) + "pt down: " + what
    let drawn = of(<row>)
    let held = drawn.map(m => m.value).sorted()
    let twice = if name == "side-by-side" { 2 } else { 1 }
    let all = if name == "short" { 3 } else { 24 }
    assert(held == range(all * twice).map(i => calc.quo(i, twice)),
      message: says("a row is missing, or drawn twice"))
    for m in drawn {
      let at = m.location().position()
      assert(at.y < tops.at(str(at.page), default: 280pt - 36pt), message: says("row "
        + str(m.value) + " is off its page's text, or over its notes"))
    }
    if name not in shared {
      for f in of(footnote) {
        let off = printed.at(repr(f.location().position())) - page-of(f)
        assert(off == 0, message: says("a note is " + str(off) + " pages after its number"))
      }
      // An item's words or a step's come between, and a panel's edge or a table's head.
      assert(name in ("item", "steps") or name.starts-with("few-in") or name.ends-with("in-unit")
          or page-of(of(<head>).first()) == page-of(drawn.first()),
        message: says("its heading is on another page than its first row"))
      let across = across.at(name, default: 1)
      let stood = drawn.map(m => (page-of(m), m.location().position().x)).map(((p, x)) => (p,
        if across == 1 { 0 } else { calc.quo((x - 36pt).pt(), 248 / across) })).dedup()
      for p in stood.map(((p, _)) => p).dedup() {
        let n = drawn.filter(m => page-of(m) == p).len()
        assert(stood.filter(((q, _)) => q == p).len() == calc.min(n, across),
          message: says("a page's columns are not all filled"))
      }
      // A page of few notes has no room, above them, for the row that starts the next.
      if name.starts-with("few") {
        let at = drawn.map(m => m.location().position())
        let tall = calc.min(..at.windows(2).map(((a, b)) => b.y - a.y).filter(d => d > 0pt))
        let below = (few: 0pt, few-in-panel: 10pt, few-in-unit: 6.5pt,
          few-in-cell: 5pt).at(name)
        for (i, (a, b)) in at.zip(at.slice(1)).enumerate() {
          if a.page == b.page { continue }
          let row = drawn.at(i + 1).value
          // The rule over the notes and the space round it, and a note of one line under its gap.
          let (own, held) = (row in (2, 5), str(a.page) in tops)
          let notes = if own { 1.5em } + if own or held { 1em + 0.5pt } + if held { 0.5em }
          let foot = (tops.at(str(a.page), default: 280pt - 36pt)
            - (0pt + notes).to-absolute() - below)
          let last = calc.max(a.y + tall, ..at.filter(c => c.page == a.page).map(c => c.y))
          assert(last - 4pt + tall > foot, message: says("row " + str(row)
            + " starts a page, where the one before has room for it"))
        }
      }
      assert(of(<second>).map(m => calc.round(m.location().position().x.pt(), digits: 1)).dedup()
        .len() <= across, message: says("a column is wider on one page than on another"))
    }
  }
}
