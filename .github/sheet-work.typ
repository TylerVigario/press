// sheet-work.typ — four sheets of 12 rows in two columns, for .github/sheet-work.sh, each `where`
// its input says: on the page, in a unit(), or in a unit() in a group of them.

#import "../lib.typ": *
#show: brief.with(title: [A sheet's work], author: "press")

#let where = sys.inputs.at("where", default: "page")
#let sheets = range(4).map(i => sheet((1fr, auto), ([Part], [Price]), across: 2,
  ..range(12).map(r => ([Part #i.#r], [#(r + 1)])).flatten()))
#let held = sheets.map(s => unit([Parts], "note", [Lead], s))
#if where == "page" { sheets.join() } else if where == "unit" { held.join() } else {
  units(..held)
}
