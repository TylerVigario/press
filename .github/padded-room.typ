// padded-room.typ — groups of units and sheets in columns in a block with padding, for
// .github/padded-room.sh: a block padded above, below or both, press's own panel, one in the other,
// and one with words above and below the part, in two and three columns, read each way, from the
// top of a page and from part way down it, on one page and over several. Each is set again with no
// padding, on a page shorter by as much, where every unit and row must stand in the same place.
// Then a group in a block of a fixed height, part way down its page, stands as it does at the top.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)

// Heights that no two columns share evenly, so a place more or less in a column shows.
#let heights(n, low, high) = range(n).map(i => low + calc.rem(i * 37 + 11, high - low))
#let parts = (
  units: (across, n) => units(across: across, ..heights(n, 20, 90).enumerate().map(((i, h)) =>
    block(width: 100%, height: h * 1pt)[#metadata(i)<piece>])),
  sheet: (across, n) => sheet((1fr, auto), ([Part], [No]), across: across,
    ..heights(n, 6, 30).enumerate().map(((i, h)) =>
      (block(height: h * 1pt)[#metadata(i)<piece>], [#i])).flatten()),
)
// What holds a part: its padding above and below, how much narrower it is, and what draws it.
#let holds(top, bottom) = (top, bottom, 0pt, it => block(width: 100%, inset: (top: top,
  bottom: bottom), it))
#let holders = (
  above: holds(40pt, 0pt),
  below: holds(0pt, 40pt),
  both: holds(12pt, 30pt),
  panel: (10pt, 10pt, 20pt, it => panel(it)),
  nested: (30pt, 15pt, 20pt, it => block(width: 100%, inset: (top: 20pt, bottom: 5pt), panel(it))),
)
#let cases = for (h, holder) in holders.keys().enumerate() {
  for (p, part) in parts.keys().enumerate() {
    for (k, (across, n, down)) in ((2, 7, 0), (2, 12, 90), (2, 25, 30), (3, 11, 60),
        (3, 30, 0)).enumerate() {
      ((holder, part, across, if part == "sheet" { n * 2 } else { n }, down,
        if calc.rem(h + p + k, 3) == 0 { rtl } else { ltr }),)
    }
  }
}

#let set-in(k, kind, height, width, down, dir, body) = {
  set page(width: width, height: height, margin: 30pt)
  set text(dir: dir)
  [#metadata((k, kind))<start>]
  v(down * 1pt)
  body
}
#for (k, (holder, part, across, n, down, dir)) in cases.enumerate() {
  let (top, bottom, narrower, hold) = holders.at(holder)
  let made = (parts.at(part))(across, n)
  set-in(k, "padded", 360pt, 400pt, down, dir, hold(made))
  set-in(k, "plain", 360pt - top - bottom, 400pt - narrower, down, dir, block(width: 100%, made))
}
#let fixed = block(height: 200pt, width: 100%, units(
  ..heights(6, 20, 70).enumerate().map(((i, h)) =>
    block(width: 100%, height: h * 1pt)[#metadata(i)<piece>])))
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
    found.map(m => (m.value, m.location().page() - from.page(), m.location().position()))
  }
  let near(a, b) = calc.abs((a - b).pt()) < 0.05
  let over = 0
  for i in range(0, starts.len(), step: 2) {
    let (k, _) = starts.at(i).value
    let (padded, plain) = (places(i), places(i + 1))
    let (name, top, side, down) = if k == cases.len() {
      ("a group in a block of a fixed height", 0pt, 0pt, 100pt)
    } else {
      let (holder, part, across, n, down, dir) = cases.at(k)
      let (top, _, narrower, _) = holders.at(holder)
      ("a " + part + " in " + str(across) + " columns, " + str(down) + "pt down, held by "
        + holder, top, narrower / 2, 0pt)
    }
    assert(padded.len() == plain.len() and plain.len() > 0, message: name + " has lost a piece")
    if plain.last().at(1) > 0 { over += 1 }
    for ((n, page, at), (_, there, place)) in padded.zip(plain) {
      assert(page == there and near(at.x, place.x + side) and near(at.y, place.y + top + down),
        message: name + ": piece " + str(n) + " is on page " + str(page + 1) + " at " + repr(at.x)
          + ", " + repr(at.y) + ", where with no padding it is on page " + str(there + 1) + " at "
          + repr(place.x + side) + ", " + repr(place.y + top + down))
    }
  }
  assert(over in range(10, cases.len()), message: "the parts run past a page " + str(over)
    + " times, where some should and some should not")
}
