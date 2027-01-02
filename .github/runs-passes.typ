// runs-passes.typ — parts in columns, one after another, that each run past their page, for
// .github/units-settle.sh: its input `kind` says what they are. Their lengths vary, so each ends,
// and the next starts, at another height.
#import "../lib.typ": *
#show: brief.with(title: [Parts that run on])

#let kind = sys.inputs.kind
// A number from `least` up to `most`, another for each `k` and `i`.
#let some(k, i, least, most) = least + calc.rem(k * 7919 + i * 3571 + 13, most - least)
#let words(k, i, least, most) = lorem(some(k, i, least, most))
#let one(body) = unit([Part], "note", [One], body)
#let group(k, least: 30, most: 110, across: 2, ..more) = units(across: across,
  ..range(some(k, 0, 7, 12)).map(i => one(words(k, i, least, most))), ..more)
#let list(k) = sheet((auto, 1fr), ([No.], [Part]), across: 2,
  ..range(some(k, 0, 70, 120)).map(i => ([#i], words(k, i, 1, 9))).flatten())
// What stands between two: text, a list, and parts of press's that break and that are kept whole.
#let between(k) = (
  words(k, 1, 10, 90),
  callout(words(k, 1, 20, 90)),
  one(words(k, 1, 20, 90)),
  enum(..range(9).map(i => words(k, i, 3, 20))),
  sheet((auto, 1fr), ([No.], [Part]), ..range(12).map(i => ([#i], words(k, i, 1, 9))).flatten()),
).at(calc.rem(k, 5))

#let parts = (
  groups: k => words(k, 1, 10, 50) + parbreak() + group(k),
  lists: list,
  mixed: k => between(k) + parbreak() + between(k + 2) + if calc.odd(k) { list(k) } else {
    group(k, across: 2 + calc.quo(calc.rem(k, 4), 2))
  },
  // One of every six groups holds a unit taller than a page.
  tall: k => words(k, 1, 10, 50) + parbreak() + group(k,
    ..if calc.rem(k, 6) == 1 { (one(words(k, 1, 500, 700)), one(words(k, 2, 30, 110))) }),
)
#let all(kind, n) = for k in range(n) [
  == Step #k
  #parts.at(kind)(k)
]

#if kind in parts { all(kind, 12) } else if kind == "cell" {
  table(columns: 100%, table.header[Head], all("groups", 6), table.footer[Foot])
}
// Groups whose last unit has a footnote, and one with none that starts on the page such a one ends
// on, where the note takes room that the pages after it have: its words, and its units'.
#if kind == "noted" {
  for (k, (above, units-of, note)) in (
    (49, (54, 22, 89, 82, 29, 93, 66), true),
    (17, (93, 35, 26, 52, 30, 45, 32), true),
    (13, (72, 93, 68, 60, 51, 80, 86, 23, 46, 63), false),
    (39, (100, 93, 98, 74, 77, 82, 50, 53, 32, 27, 34, 67), false),
  ).enumerate() [
    == Step #k
    #lorem(above)

    #units(across: 2, ..units-of.map(n => one(lorem(n))) + if note {
      (one[#lorem(30)#footnote(lorem(12)) #lorem(20)],)
    })
  ]
}
// Two units side by side, the second the taller, after groups that run past their page. They fit a
// page, so they are to be on one, whatever page they passed on the way there. The input `down` sets
// how far down that is.
#if kind == "pair" {
  let down = int(sys.inputs.down)
  for k in range(3) [
    == Step #k
    #group(k + down)
  ]
  [== Both]
  let mark(i) = [#metadata(i)<both>]
  units(across: 2, one(mark(1) + lorem(50)), one(mark(2) + lorem(130)))
  context {
    let on = query(<both>).map(m => m.location().page())
    assert(on.first() == on.last(), message: "two units side by side are on pages " + repr(on))
  }
}
