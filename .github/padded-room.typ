// padded-room.typ — groups of units and sheets in columns where a page has less room for them than
// typst says, for .github/padded-room.sh: in a block padded above, below or both, press's own
// panel, one in the other, and a table's cell under a head, over a foot or between the two, which
// typst repeats on each page, and a panel in such a cell; in two and three columns, read each way,
// from the top of a page and from part way down it, on one page and over several, and with units
// and rows that break. Each is set again alone, on a page shorter by as much, where every unit and
// row must stand in the same place. So is each under words with a footnote, on the page itself, in
// a list, and on a page set in columns, in the words' own column and in the next, and again with no
// note, further down its page by the room the note takes. In all of them the last page's columns
// come out level, which both of a pair could get wrong alike. Then a group in a block of a fixed
// height, part way down its page, stands as it does at the top. With the input `notes`, the
// document is of the parts with footnotes and under one, and without it, of the rest: each part of
// a document with notes looks for its own, which takes time.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)

// Heights that no two columns share evenly, so a place more or less in a column shows.
#let heights(n, low, high) = range(n).map(i => low + calc.rem(i * 37 + 11, high - low))
// Where a unit or a row starts, its number and its height.
#let piece(i, h) = [#metadata((i, h))<piece>]
// Units, every sixth as tall as `tall`, where it says so.
#let stack(tall: none) = (across, n) => units(across: across,
  ..heights(n, 20, 90).enumerate().map(((i, h)) => {
    let h = if tall != none and calc.rem(i, 6) == 4 { tall } else { h * 1pt }
    block(width: 100%, height: h)[#piece(i, h)]
  }))
#let parts = (
  units: stack(),
  // Taller than a cell has room for under a head, and not than the page.
  tall: stack(tall: 280pt),
  // Taller than the page.
  over: stack(tall: 330pt),
  sheet: (across, n) => sheet((1fr, auto), ([Part], [No]), across: across,
    ..heights(n * 2, 6, 30).enumerate().map(((i, h)) =>
      (block(height: h * 1pt)[#piece(i, h * 1pt)], [#i])).flatten()),
  // Rows that can break, of one line, which does not.
  lines: (across, n) => sheet((1fr, auto), ([Part], [No]), across: across, breakable: true,
    ..range(n * 2).map(i => ([Part#piece(i, 10pt)], [#i])).flatten()),
  // And of several, which does.
  split: (across, n) => sheet((1fr, auto), ([Part], [No]), across: across, breakable: true,
    ..heights(n, 1, 12).enumerate().map(((i, h)) => ([#piece(i, h * 10pt)#range(h).map(_ =>
      block(height: 10pt, spacing: 0pt)[Part]).join()], [#i])).flatten()),
  // Rows with footnotes.
  noted: (across, n) => sheet((1fr, auto), ([Part], [No]), across: across,
    ..heights(n * 2, 6, 30).enumerate().map(((i, h)) =>
      (block(height: h * 1pt)[#piece(i, h * 1pt)],
        [#i#if calc.rem(i, 9) == 0 { footnote[Note] }])).flatten()),
)
// What holds a part: its padding above and below, how much narrower it is, and what draws it.
#let bar(height) = block(width: 100%, height: height)
#let cell(..cells) = table(columns: 1fr, inset: 4pt, stroke: none, ..cells)
#let holds(top, bottom) = (top, bottom, 0pt, it => block(width: 100%, inset: (top: top,
  bottom: bottom), it))
#let holders = (
  above: holds(40pt, 0pt),
  below: holds(0pt, 40pt),
  both: holds(12pt, 30pt),
  panel: (10pt, 10pt, 20pt, it => panel(it)),
  nested: (30pt, 15pt, 20pt, it => block(width: 100%, inset: (top: 20pt, bottom: 5pt), panel(it))),
  head: (31pt, 4pt, 8pt, it => cell(table.header(bar(19pt)), it)),
  foot: (4pt, 41pt, 8pt, it => cell(it, table.footer(bar(29pt)))),
  ends: (25pt, 18pt, 8pt, it => cell(table.header(bar(13pt)), it, table.footer(bar(6pt)))),
  within: (35pt, 28pt, 28pt, it =>
    cell(table.header(bar(13pt)), panel(it), table.footer(bar(6pt)))),
)
// What holds a part under words with a footnote: how far in it sets the part, how many columns the
// page is in, and whether the part is under the note's room, in the column the words are in.
#let under = (
  page: (0pt, 1, true, it => it),
  list: (20pt, 1, true, it => enum(indent: 0pt, body-indent: 0pt, numbering: _ => box(width: 20pt),
    it)),
  columns: (0pt, 2, true, it => it),
  next: (0pt, 2, false, it => colbreak() + it),
)
#let note-h = 45pt
#let sizes = ((2, 7, 0), (2, 12, 90), (2, 25, 30), (3, 11, 60), (3, 30, 0))
#let way(n) = if calc.rem(n, 3) == 0 { rtl } else { ltr }
#let cases = if "notes" not in sys.inputs {
  for (h, holder) in holders.keys().enumerate() {
    for (p, part) in ("units", "sheet").enumerate() {
      for (k, (across, n, down)) in sizes.enumerate() {
        ((holder, part, across, n, down, way(h + p + k)),)
      }
    }
  }
  for holder in ("head", "foot", "ends") {
    for (part, n) in (tall: 20, lines: 40) { ((holder, part, 2, n, 40, ltr),) }
  }
  (("head", "split", 2, 25, 40, ltr), ("foot", "split", 2, 20, 120, ltr))
  (("ends", "tall", 3, 18, 20, rtl), ("within", "sheet", 2, 25, 30, rtl))
  (("within", "over", 2, 14, 150, ltr),)
} else {
  for holder in under.keys() {
    for (p, part) in ("units", "sheet").enumerate() {
      for (k, (across, n, down)) in sizes.enumerate() {
        let dir = if under.at(holder).at(1) > 1 { ltr } else { way(p + k) }
        ((holder, part, across, n, down + 20, dir),)
      }
    }
  }
  (("foot", "noted", 2, 30, 40, ltr), ("ends", "noted", 2, 36, 90, ltr))
}

#let set-in(k, kind, height, width, down, dir, columns: 1, body) = {
  set page(width: width, height: height, margin: 30pt, columns: columns)
  set text(dir: dir)
  [#metadata((k, kind))<start>]
  v(down * 1pt)
  body
}
// A note as tall as it is said to be, with the gaps above it.
#set footnote.entry(separator: [], clearance: 9pt, gap: 6pt)
#show footnote.entry: it => block(height: 30pt, it.note.body)
#for (k, (holder, part, across, n, down, dir)) in cases.enumerate() {
  let made = (parts.at(part))(across, n)
  if holder in under {
    let (aside, columns, _, hold) = under.at(holder)
    let set-in = set-in.with(columns: columns)
    let width = 60pt + 340pt * columns
    let words(height, body) = block(height: height, spacing: 0pt, body)
    set-in(k, "padded", 360pt, width, 0, dir, words(down * 1pt)[#footnote[Note]] + hold(made))
    set-in(k, "plain", 360pt, width - aside, 0, dir,
      words(down * 1pt + note-h)[] + if holder == "next" { colbreak() } + made)
    continue
  }
  let (top, bottom, narrower, hold) = holders.at(holder)
  set-in(k, "padded", 360pt, 400pt, down, dir, hold(made))
  set-in(k, "plain", 360pt - top - bottom, 400pt - narrower, down, dir, block(width: 100%, made))
}
#let fixed = block(height: 200pt, width: 100%, units(
  ..heights(6, 20, 70).enumerate().map(((i, h)) =>
    block(width: 100%, height: h * 1pt)[#piece(i, h * 1pt)])))
#set-in(cases.len(), "padded", 360pt, 400pt, 100, ltr, fixed)
#set-in(cases.len(), "plain", 360pt, 400pt, 0, ltr, fixed)

// Where each piece of each part stands: the page after the part's first, and the place on it.
#context {
  let starts = query(<start>)
  let places(i) = {
    let from = starts.at(i).location()
    let found = query(if i + 1 < starts.len() {
      selector(<piece>).after(from).before(starts.at(i + 1).location())
    } else { selector(<piece>).after(from) })
    found.map(m => (..m.value, m.location().page() - from.page(), m.location().position()))
  }
  // Whether the page a part ends on, or the page's own column, shares its pieces between `across`
  // columns, none longer than another by more than a piece. Of rows that break, one can be there
  // only in part.
  let level(found, across, breaks) = {
    let half(at) = int(at.x > 365pt)
    let (.., page, at) = found.last()
    let on = found.filter(((.., p, q)) => p == page and half(q) == half(at))
    let sums = (:)
    for (_, h, _, q) in on {
      let x = str(calc.round(q.x.pt()))
      sums.insert(x, sums.at(x, default: 0pt) + h)
    }
    let sums = sums.values()
    (on.len() < across or sums.len() == across and (breaks
      or calc.max(..sums) - calc.min(..sums) <= calc.max(..on.map(((_, h, ..)) => h)) + 20pt))
  }
  let near(a, b) = calc.abs((a - b).pt()) < 0.05
  let over = 0
  for i in range(0, starts.len(), step: 2) {
    let (k, _) = starts.at(i).value
    let (padded, plain) = (places(i), places(i + 1))
    let (name, top, side, down) = if k == cases.len() {
      ("a group in a block of a fixed height", 0pt, 0pt, 100pt)
    } else if cases.at(k).first() in under {
      let (holder, part, across, n, down, dir) = cases.at(k)
      let (aside, ..) = under.at(holder)
      ("a " + part + " in " + str(across) + " columns under a note, " + str(down)
        + "pt down, held by " + holder, 0pt, if dir == ltr { aside } else { 0pt }, 0pt)
    } else {
      let (holder, part, across, n, down, dir) = cases.at(k)
      let (top, _, narrower, _) = holders.at(holder)
      ("a " + part + " in " + str(across) + " columns, " + str(down) + "pt down, held by "
        + holder, top, narrower / 2, 0pt)
    }
    assert(padded.len() == plain.len() and plain.len() > 0, message: name + " has lost a piece")
    if plain.last().at(2) > 0 { over += 1 }
    let (_, part, across, ..) = cases.at(k, default: (none, none, 2))
    // The end of a unit that breaks can have a column to itself.
    assert(part in ("tall", "over") or level(padded, across, part == "split"),
      message: name + ": its last columns are not level")
    for ((n, _, page, at), (.., there, place)) in padded.zip(plain) {
      // The one with no note is further down the first page, or its first column.
      let (holder, ..) = cases.at(k, default: ("",))
      let (_, columns, lower, _) = under.at(holder, default: (0pt, 1, false, none))
      if lower and there == 0 and (columns == 1 or place.x < 360pt) { place.y -= note-h }
      assert(page == there and near(at.x, place.x + side) and near(at.y, place.y + top + down),
        message: name + ": piece " + str(n) + " is on page " + str(page + 1) + " at " + repr(at.x)
          + ", " + repr(at.y) + ", where with no padding it is on page " + str(there + 1) + " at "
          + repr(place.x + side) + ", " + repr(place.y + top + down))
    }
  }
  assert(over in range(10, cases.len()), message: "the parts run past a page " + str(over)
    + " times, where some should and some should not")
}
