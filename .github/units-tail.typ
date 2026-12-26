// units-tail.typ — groups under "stacks" with a unit taller than a column, for
// .github/units-tail.sh: each on a page of its own, part way down it, in two to four columns,
// some read right to left, some holding another such group in their tall unit. The tall units take
// more room broken than whole, by their padding, drawn in each piece, and by lines that do not
// fill a column's end.
// Compiling asserts that the units after the last tall one are where they are best, reckoned here
// from where typst put the first of them: each column of a page filled in turn, and the last page
// split where its tallest column is the shortest it can be, and of those most level. Four more
// start in a page's own two columns, in the first and the second, read each way, where the units
// must come in order, with none on a page it does not need.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text)
#set par(spacing: 10pt)
#set page(width: 800pt, height: 400pt, margin: 50pt)

#let u(group, i, h) = block(width: 100%, height: h * 1pt,
  place(left, [#metadata((group, i, h))<unit>]))
// A unit of `n` lines, each `h` tall and kept whole, padded all round.
#let tall(n, h, inset) = block(width: 100%, inset: inset * 1pt,
  stack(..range(n).map(_ => block(width: 100%, height: h * 1pt, breakable: false))))

// Of every way to split `heights` into `n` columns, the first holding `lead` above them, the best:
// the height of its tallest column, and last, the unit each column starts with.
#let best(heights, n, lead) = {
  let ways = ((0,),)
  for _ in range(1, calc.min(n, heights.len())) {
    ways = ways.map(w => range(w.last() + 1, heights.len()).map(i => w + (i,))).join()
  }
  ways.map(w => {
    let ends = w.slice(1) + (heights.len(),)
    let cols = w.zip(ends).map(((i, j)) => {
      heights.slice(i, j).sum() + 6 * (j - i - 1) + if i == 0 { lead } else { 0 }
    })
    (calc.max(..cols), calc.round(cols.map(c => c * c).sum(), digits: 3), w.rev().map(i => -i), w)
  }).sorted(key: s => s.slice(0, 3)).first()
}

// Asserts where the units of `group` that follow its tall one are. A page is 300pt tall and 700pt
// wide, and its columns stand `pad` inside it, on the page the group starts on `down` below that.
#let placed(group, across, gutter, dir, down, pad) = context {
  let start = query(<start>).find(m => m.value == group).location().page()
  let top(page) = pad + if page == start { down } else { 0 }
  let foot = 300.01 - pad
  let pitch = (700 - 2 * pad + gutter) / across
  let got = query(<unit>).filter(m => m.value.at(0) == group and m.value.at(1) >= 0).map(m => {
    let p = m.location().position()
    let col = int(calc.round((p.x.pt() - 50 - pad) / pitch))
    assert(calc.abs(p.x.pt() - 50 - pad - col * pitch) < 0.1, message: "group " + str(group)
      + " in " + str(across) + " columns has a unit out of line, at " + repr(p.x))
    (p.page, if dir == rtl { across - 1 - col } else { col }, p.y.pt() - 50, m.value.at(2))
  })
  // Filling each column in turn, from where the first is.
  let want = (got.first().slice(0, 3),)
  let used = got.first().at(2) + got.first().at(3)
  for (_, _, _, h) in got.slice(1) {
    let (page, col, _) = want.last()
    if used + 6 + h > foot {
      (page, col) = if col + 1 < across { (page, col + 1) } else { (page + 1, 0) }
      used = top(page) - 6
    }
    want.push((page, col, used + 6))
    used += 6 + h
  }
  // The last page's, split.
  let t = want.position(p => p.at(0) == want.last().at(0))
  let (page, from, lead) = want.at(t)
  let hs = got.slice(t).map(g => g.at(3))
  let (tallest, _, _, starts) = best(hs, across - from, lead - top(page))
  if tallest <= foot - top(page) {
    let (col, y) = (from - 1, 0)
    for (i, h) in hs.enumerate() {
      if i in starts { (col, y) = (col + 1, if i == 0 { lead } else { top(page) }) }
      want.at(t + i) = (page, col, y)
      y += h + 6
    }
  }
  assert(got.zip(want).all(((g, w)) => g.at(0) == w.at(0) and g.at(1) == w.at(1)
    and calc.abs(g.at(2) - w.at(2)) < 0.1), message: "group " + str(group) + " in " + str(across)
    + " columns: the units after its tall one are at " + repr(got) + ", not " + repr(want))
}

// Numbers a fixed rule draws, so each run sets the same groups.
#let draws = {
  let (seed, out) = (11, ())
  for _ in range(2000) {
    seed = calc.rem(seed * 16807, 2147483647)
    out.push(seed)
  }
  out
}
#let pick(k, i, from, to, step: 1) = {
  from + step * calc.rem(draws.at(k * 20 + i), calc.quo(to - from, step) + 1)
}
// The groups, a hundred of them drawn: how many columns, the way they are read, how far down the
// page and how far inside a padded block they start, what is between the columns, 9pt or 2% of the
// width they are set in, the units before the tall one, the tall one's lines, and those after it.
#let groups = range(100).map(k => (
  across: pick(k, 0, 2, 4),
  dir: if calc.rem(k, 3) == 2 { rtl } else { ltr },
  down: pick(k, 17, 0, 280, step: 20),
  pad: if calc.rem(k, 7) == 4 { 10 } else { 0 },
  gutter: if calc.rem(k, 5) == 1 { 2% } else { 9pt },
  before: range(pick(k, 1, 0, 3)).map(i => pick(k, 2 + i, 20, 120, step: 10)),
  tall: (pick(k, 5, 13, 40), pick(k, 6, 23, 31), pick(k, 7, 0, 20, step: 5)),
  after: range(pick(k, 8, 1, 7)).map(i => pick(k, 9 + i, 20, 170, step: 10)),
))
// And two in a padded block: one whose last page is split wrong where the padding above its units
// is taken for the tall one's tail, and one whose first unit after the tall one ends so near the
// page's foot that, reckoned with the padding, it would not fit there.
#let padded = (dir: ltr, pad: 10, gutter: 9pt)
#groups.push((..padded, across: 3, down: 40, before: (20, 40, 30), tall: (34, 26, 20),
  after: (110, 120, 30, 170, 20, 100, 70)))
#groups.push((..padded, across: 2, down: 40, before: (), tall: (13, 25, 5),
  after: (120, 40, 120, 100, 80, 120)))

#for (k, (across, dir, down, pad, gutter, before, tall: lines, after)) in groups.enumerate() {
  set text(dir: dir)
  pagebreak(weak: true)
  block(height: down * 1pt, below: 0pt)[#metadata(k)<start>]
  block(width: 100%, inset: pad * 1pt, units(across: across, gutter: gutter,
    ..before.enumerate().map(((i, h)) => u(k, -1 - i, h)),
    // The tall one, which in every fourth group holds a group with a tall unit of its own.
    tall(..lines) + if calc.rem(k, 4) == 3 {
      units(u(k + 1000, -1, 40), tall(14, 25, 5), u(k + 1000, -2, 30), u(k + 1000, -3, 50))
    },
    ..after.enumerate().map(((i, h)) => u(k, i, h))))
  let gutter = if type(gutter) == ratio { gutter / 100% * (700 - 2 * pad) } else { gutter.pt() }
  placed(k, across, gutter, dir, down, pad)
}

// In a page's own columns, one of them is a page to the group, and its units run on in the next.
#for (k, (dir, second)) in ((ltr, false), (ltr, true), (rtl, false), (rtl, true)).enumerate() {
  let k = 2000 + k
  set text(dir: dir)
  page(columns: 2, {
    if second { colbreak() }
    block(height: 120pt, below: 0pt)
    units(u(k, 0, 50), tall(14, 25, 10), ..range(1, 5).map(i => u(k, i, 90)))
  })
  context {
    let at = query(<unit>).filter(m => m.value.at(0) == k).map(m => {
      let p = m.location().position()
      (p.page, if dir == rtl { -p.x.pt() } else { p.x.pt() }, p.y.pt())
    })
    let pages = at.last().at(0) - at.first().at(0)
    assert(at.len() == 5 and at == at.sorted() and pages == int(second),
      message: "a group in a page's columns, read " + repr(dir) + ", is out of place: " + repr(at))
  }
}
