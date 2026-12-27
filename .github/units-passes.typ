// units-passes.typ — a price list in a group of units, for .github/units-settle.sh, which reads how
// many of typst's passes it takes for everything to stand where it will. --input rows= is how many
// rows the list has, across= its columns, links= that every so many rows hold a link, whose address
// is a footnote, and down= how far down its page, in points, the group starts. --input above=noted
// stands a unit with a footnote before it.
#import "/lib.typ": *

#let (rows, across, links, down) = ("rows", "across", "links", "down").map(k =>
  int(sys.inputs.at(k)))
// Where what it stands beside is on each pass, each read on the pass after: this holds what it held
// on the pass before, and one place more.
#let places(name) = context place({
  let mark = label("places-" + name)
  let before = query(mark).map(m => m.value).at(0, default: ())
  [#metadata(before + (here().position(),))#mark]
})
#let row(i) = ([Bracket #i#if calc.rem(i, links) == 0 [, from
  #link("https://example.com/parts")[the maker]]#places("row-" + str(i))], [\$12.00])

#show: brief.with(title: [Parts], author: "press")
#v(down * 1pt)
#if sys.inputs.at("above", default: none) == "noted" {
  unit([Before], "note", [From #link("https://example.com")[the yard]], [Read this first.])
}
#units(
  sheet((1fr, auto), ([Part], [Price]), across: across, ..range(rows).map(row).flatten()),
  [Prices are for one.#places("after")],
  panel[Order by the box.],
)
#places("end")

// The last pass that moved anything: 1 is the first, which gives everything its first place.
#context [#metadata(calc.max(..query(metadata).filter(m =>
  m.at("label", default: none) != none and str(m.label).starts-with("places-")).map(m =>
    range(1, m.value.len()).filter(i => m.value.at(i) != m.value.at(i - 1)).last(default: 0)
  )))<last>]
