// units-across.typ — groups of units in one to five columns, for .github/units-across.sh. Each
// unit is a block of a known height that marks where it is, and compiling asserts that each group's
// columns are the best there are: of every way to split its units, in the order given, one whose
// tallest column is the shortest, and of those the most level, its columns' heights squared coming
// to the least, and of those the one whose later columns start later. The page is taller than each
// group. --input case= names what else is drawn: rows under "grid" (grid); a unit taller than a
// column that starts and ends on its page, with units after it (tall); what follows a group whose
// last page starts one unit, on that page (after); or a pack units() has not (single).
#import "/lib.typ": *

#let case = sys.inputs.at("case", default: "split")
#set document(title: [Probe], author: "press")
#set text(font: face-text)
#set page(width: 800pt, margin: 50pt,
  height: if case in ("tall", "after") { 400pt } else { 2000pt })

#let u(group, i, h) = block(width: 100%, height: h * 1pt)[#metadata((group, i, h))<unit>]
#let set-in(group, across, heights, ..more) = units(across: across, ..more,
  ..heights.enumerate().map(((i, h)) => u(group, i, h)))
#let at(group) = query(<unit>).filter(m => m.value.at(0) == group).map(m => {
  let p = m.location().position()
  (x: calc.round(p.x.pt(), digits: 1), y: p.y.pt(), page: p.page, h: m.value.at(2))
})

#if case == "split" {
  // Heights a fixed rule draws, so each run sets the same groups; and three of their own: five
  // units in four columns whose best split does not begin with the best split of the first four,
  // seven alike, whose splits are level three ways, and fewer units than columns.
  let groups = ((4, (60, 50, 100, 20, 150)), (3, (40,) * 7), (4, (30, 60)))
  let seed = 7
  for t in range(60) {
    let across = 1 + calc.rem(t, 5)
    let heights = ()
    for _ in range(across + calc.rem(t, 7)) {
      seed = calc.rem(seed * 16807, 2147483647)
      heights.push(20 + 10 * calc.rem(seed, 16))
    }
    groups.push((across, heights))
  }
  let tall(col) = col.sum() + 6 * (col.len() - 1)
  for (group, (across, heights)) in groups.enumerate() {
    set-in(group, across, heights)
    block(above: 10pt)[#metadata(group)<after>]
    context {
      let placed = at(group)
      let xs = placed.map(p => p.x).dedup()
      // How many units each column holds, by where they are.
      let got = xs.map(x => placed.filter(p => p.x == x).len())
      let n = calc.min(across, heights.len())
      // Every way to split them, as the unit each column starts with.
      let ways = ((0,),)
      for _ in range(1, n) {
        ways = ways.map(w => range(w.last() + 1, heights.len()).map(i => w + (i,))).join()
      }
      let scored = ways.map(w => {
        let ends = w.slice(1) + (heights.len(),)
        let cols = w.zip(ends).map(((i, j)) => tall(heights.slice(i, j)))
        (calc.max(..cols), cols.map(c => c * c).sum(), w.rev().map(i => -i),
          w.zip(ends).map(((i, j)) => j - i))
      })
      let want = scored.sorted().first().last()
      assert(got == want, message: "units of " + repr(heights) + " in " + str(across)
        + " columns are split " + repr(got) + ", not " + repr(want))
      // What follows the group starts under its tallest column.
      let after = query(<after>).find(m => m.value == group).location().position()
      assert(after.page == placed.first().page
        and calc.abs(after.y.pt() - placed.first().y - scored.sorted().first().first() - 10) < 0.01,
        message: "what follows units of " + repr(heights) + " in " + str(across)
          + " columns is not under the tallest")
      // Each column begins at the group's top, in the order given, its units 6pt apart.
      let top = placed.first().y
      let i = 0
      for (k, count) in got.enumerate() {
        let y = top
        for p in placed.slice(i, i + count) {
          assert(p.x == xs.at(k) and calc.abs(p.y - y) < 0.01, message: "a unit of "
            + repr(heights) + " in " + str(across) + " columns is out of its place")
          y += p.h + 6
        }
        i += count
      }
      // The columns are as wide as each other, 9pt apart, and fill the line between them.
      let pitch = (700 + 9) / across
      assert(xs.enumerate().all(((k, x)) => calc.abs(x - 50 - k * pitch) < 0.11),
        message: str(across) + " columns start at " + repr(xs))
    }
    pagebreak(weak: true)
  }
} else if case == "grid" {
  set-in(0, 3, (40, 90, 20, 50, 30), pack: "grid")
  context {
    let p = at(0)
    assert(p.slice(0, 3).map(c => c.y).dedup().len() == 1 and p.at(3).y == p.at(4).y
      and calc.abs(p.at(3).y - p.at(0).y - 96) < 0.01 and p.at(3).x == p.at(0).x
      and p.at(4).x == p.at(1).x, message: "\"grid\" in three columns sets no rows of three")
  }
} else if case == "tall" {
  // A column is 300pt: the tall unit fills one and 100pt of the next, and what follows it is split
  // between the rest of that column and the ones after it, one unit, then two and one, since the
  // tall unit's tail counts: were it not to, the two would go under it.
  units(across: 4, block(width: 100%, height: 400pt, stroke: 1pt), u(0, 1, 60), u(0, 2, 60),
    u(0, 3, 60), u(0, 4, 60))
  context {
    let p = at(0)
    let held = p.map(c => c.x).dedup().map(x => p.filter(c => c.x == x).len())
    assert(p.all(c => c.page == 1) and held == (1, 2, 1)
      and p.at(0).x > 200 and p.at(0).y > 140, message: "units after one taller than a column are "
      + "not split between the columns left: " + repr(p))
  }
} else if case == "after" {
  // A column is 300pt. The first unit is taller, and broken over two it takes its padding in each,
  // 40pt more than it measures whole, so the second does not fit under it and starts page two, and
  // the third that page's second column. Reckoned by what the first measures whole, the third would
  // be the only unit to start there, and a column with no unit in it, set after it, would run on to
  // page three and take what follows the group with it.
  units(block(width: 100%, inset: 20pt, stack(..(block(height: 20pt),) * 15)), u(0, 1, 230),
    u(0, 2, 100))
  block(height: 30pt, breakable: false)[#metadata(0)<after>]
  context {
    let (second, third) = at(0)
    let p = query(<after>).first().location().position()
    assert(second.page == 2 and third.page == 2 and third.x > second.x and p.page == 2,
      message: "what follows a group on page two starts at " + repr(p))
  }
} else { units(pack: case, u(0, 0, 40)) }
