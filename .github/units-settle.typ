// units-settle.typ — groups of units part way down a page, for .github/units-settle.sh: prose, a
// list, a sheet and a panel, each of which can break, and a sheet and a group in columns of their
// own, in two and three columns, read each way, with a heading above them and with none. Every
// group fits a page, and the first unit of some does not fit what is left of theirs. Compiling
// asserts that a group starts on the page its first unit fits on, whole, and that a heading goes
// with it. One kind has most of its words only from typst's second pass on. Then come groups that
// run past their page, of units that hold a sheet or a group in columns, and a unit() that holds
// one with no group round it, and compiling asserts that each unit holds all of what is in it. Last
// is a callout whose label runs on from one page to the next, over a unit.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)
#set page(width: 800pt, height: 400pt, margin: 50pt)

// What a unit of about `n` words is.
#let kinds = (
  prose: n => lorem(n),
  list: n => enum(..range(calc.quo(n, 10)).map(_ => lorem(10))),
  sheet: n => sheet((1fr, auto), ([Part], [Price]),
    ..range(calc.quo(n, 10)).map(i => ([Part #i], [12])).flatten()),
  panel: n => panel(lorem(n)),
  sheets: n => unit([Note], "note", [Lead], sheet((1fr, auto), ([Part], [Price]), across: 2,
    ..range(calc.quo(n, 6)).map(i => ([Part #i], [12])).flatten())),
  // All but its first word comes on typst's second pass, as the entries of a contents list do.
  late: n => [Late. #context if query(<start>) != () { lorem(n) }],
  groups: n => panel(units(..range(calc.quo(n, 6)).map(i =>
    block(width: 100%, height: 8pt + i * 1pt)))),
)
// Each kind, how many columns, how far down its page of 300pt, and whether a heading is above it;
// fewer of those that hold a sheet in columns, which typst is slow to set.
#let groups = kinds.keys().map(kind => (2, 3).map(across =>
  (if kind == "sheets" { (150, 230) } else { (0, 90, 150, 190, 230) }).map(down =>
    (false, true).map(headed => (kind, across, down, headed))).join()).join()).join()

#for (k, (kind, across, down, headed)) in groups.enumerate() {
  set text(dir: if calc.rem(k, 3) == 0 { rtl } else { ltr })
  pagebreak(weak: true)
  block(height: down * 1pt, below: 0pt)[#metadata(k)<start>]
  if headed { heading[Head #metadata(k)<head>] }
  let make = kinds.at(kind)
  let first = make(if across == 2 { 100 } else { 70 })
  units(across: across, [#metadata(k)<first>] + first, [#metadata(k)<second>] + make(60), make(40))
  context {
    let at(name) = query(name).find(m => m.value == k).location().position()
    let page(name) = at(name).page
    let moved = page(<first>) - page(<start>)
    let name = str(across) + " columns of " + kind + ", " + str(down) + "pt down,"
    if headed {
      assert(page(<head>) == page(<first>), message: name + " leave their heading behind")
    } else {
      let tall = measure(box(width: (700pt - 9pt * (across - 1)) / across, first)).height
      assert(moved == int(tall > 300pt - down * 1pt), message: name + " start " + str(moved)
        + " pages on, their first unit " + repr(tall) + " tall")
    }
    // A first unit let break would have the second under its end.
    assert(page(<second>) > page(<first>) or at(<second>).y == at(<first>).y,
      message: name + " break their first unit, which fits a page")
    [#metadata((headed, moved))<moved>]
  }
}
// The groups tell the two apart: some start where they are and some on the next page.
#context for headed in (false, true) {
  let moved = query(<moved>).map(m => m.value).filter(m => m.at(0) == headed).map(m => m.at(1))
  assert(moved.contains(0) and moved.contains(1) and moved.all(m => m in (0, 1)),
    message: "the groups all start on one page: " + repr(moved))
}

// A unit that holds a sheet or a group in columns, each row of it marked: a sheet's on the line
// its text stands on, and a group's at its top, the first 9pt tall and each a point taller than
// the one before.
#let made(k, kind, i, rows) = {
  let mark(r) = [#metadata((k, i, r))<row>]
  block(width: 100%, inset: 8pt, if kind == "sheet" {
    sheet((1fr, auto), ([Part], [Price]), across: 2,
      ..range(rows).map(r => ([Part #mark(r)], [12])).flatten())
  } else {
    units(..range(rows).map(r => block(width: 100%, height: 9pt + r * 1pt,
      place(left, mark(r)))))
  })
}
#let rows-of(k, i) = {
  query(<row>).filter(m => m.value.slice(0, 2) == (k, i))
    .map(m => (m.value.last(), m.location().position()))
}

// Groups of them: some run past their page, and some, where `down` is auto, end 4pt above its foot,
// less than the units' padding. Each unit holds every row of what is in it, to its padding.
#for (k, (kind, across, down, rows)) in (
  ("sheet", 2, 130, (12, 7, 18, 9, 13)),
  ("sheet", 2, auto, (18, 7)),
  ("sheet", 2, auto, (7, 18)),
  ("units", 2, 0, (12, 7, 22, 16, 14, 18, 9)),
  ("units", 2, 200, (12, 7, 22, 16, 14, 18, 9)),
  ("units", 3, 130, (12, 7, 22, 16, 14, 18, 9)),
  ("units", 2, auto, (18, 7)),
  ("units", 2, auto, (7, 18)),
).enumerate(start: 1000) {
  set text(dir: if calc.rem(k, 3) == 0 { rtl } else { ltr })
  pagebreak(weak: true)
  let group = units(across: across,
    ..rows.enumerate().map(((i, n)) => [#metadata((k, i))<unit>] + made(k, kind, i, n)))
  context block(below: 0pt, height: if down != auto { down * 1pt } else {
    300pt - 4pt - measure(block(width: 700pt, group)).height
  })
  group
  context for (i, n) in rows.enumerate() {
    let top = query(<unit>).find(m => m.value == (k, i)).location().position()
    let width = (700pt - 9pt * (across - 1)) / across
    let tall = measure(box(width: width, made(k, kind, i, n))).height
    let held = rows-of(k, i)
    let foot = top.y + tall - 8pt + 0.01pt
    assert(held.len() == n and held.all(((r, p)) => p.page == top.page and p.y > top.y
      and p.y + if kind == "units" { 9pt + r * 1pt } else { 0pt } < foot), message: kind + " in "
      + str(across) + " columns, " + repr(down) + " down: unit " + str(i) + ", " + repr(tall)
      + " tall at " + repr(top) + ", has its rows at " + repr(held.map(((_, p)) => p.y)))
  }
}
// The same in a unit() of its own, no group round it, that ends as near its page's foot: it starts
// where it is, since it fits there, and holds every row.
#for (k, (kind, left)) in (("sheet", 2pt), ("sheet", 5pt), ("units", 2pt), ("units", 5pt),
  ("units", 9pt)).enumerate(start: 1500) {
  pagebreak(weak: true)
  let lone = unit([Note #metadata(k)<unit>], "note", [Lead], made(k, kind, 0, 11))
  context block(below: 0pt, height: 300pt - left - measure(block(width: 700pt, lone)).height)[
    #metadata(k)<start>]
  lone
  context {
    let start = query(<start>).find(m => m.value == k).location().page()
    let held = rows-of(k, 0)
    assert(held.len() == 11 and held.all(((_, p)) => p.page == start and p.y < 350pt - left - 8pt),
      message: "a unit() holding a " + kind + ", ending " + repr(left) + " above page "
        + str(start) + "'s foot, has its rows at " + repr(held.map(((_, p)) => (p.page, p.y))))
  }
}
// A group in a unit taller than a column, or in a unit() taller than a page, runs on from one to
// the next, its rows in order.
#for k in (2000, 2001) {
  pagebreak(weak: true)
  let held = made(k, "units", 0, 40)
  if k == 2000 { units(held, [After]) } else { unit([Note], "note", [Lead], held) }
  context {
    let rows = rows-of(k, 0).map(((r, p)) => (p.page, calc.round(p.x.pt()), p.y.pt()))
    assert(rows.len() == 40 and rows == rows.sorted() and rows.last().at(0) > rows.first().at(0),
      message: "a group in a unit taller than its column is out of order: " + repr(rows))
  }
}
#pagebreak(weak: true)
#callout(label: range(30).map(i => [Line #i]).join(linebreak()),
  unit([Note], "note", [Lead], [One]))
