// nested-memory.typ — one part, or a group of units, with others round it three or four deep, by
// its input `case`, for .github/nested-memory.sh, which builds each in a gigabyte. What is inside
// fits a page, but not under all the titles over it. Each is a document of its own: what one
// shows typst of its first pass, another would hide.
#import "/lib.typ": *

#show: brief.with(title: [Round], author: "press")
#let one(words) = unit([Part], "note", [One], lorem(words))
#let three(words) = units(..range(3).map(_ => one(words)))
#let around = (
  unit: it => unit([Shed], "note", [Fit], it),
  decision: it => decision([1], [Fit], it),
  item: it => item([1], [Fit], it),
  steps: it => steps(([Fit], it)),
  callout: it => callout(label: [Mind], it),
)
#let within(it, ..names) = names.pos().rev().fold(it, (it, name) => (around.at(name))(it))
#let cases = (
  decisions: within(one(640), "decision", "decision", "decision"),
  units: within(one(600), "unit", "unit", "unit", "unit"),
  steps: within(one(660), "steps", "steps", "steps", "steps"),
  mixed: within(one(620), "unit", "steps", "decision", "unit"),
  group-decisions: within(three(280), "decision", "decision", "decision"),
  group-units: within(three(290), "unit", "unit", "unit"),
  group-callouts: within(three(250), "callout", "decision", "callout", "decision"),
  group-items: within(three(330), "item", "item", "item", "item"),
  // With notes above it and after it, on a later pass of typst's than the first as well.
  noted: {
    block(height: 471pt)[Words.#footnote[A note of theirs.]]
    within(units(across: 3, one(169), one(189)), "unit", "item", "unit", "steps")
    [#footnote[One more.]#lorem(64)]
  },
)
#metadata(cases.keys())<cases>
#cases.at(sys.inputs.at("case", default: "units"))
