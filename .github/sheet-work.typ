// sheet-work.typ — four sheets of 12 rows in two columns, for .github/sheet-work.sh, each `where`
// its input says: on the page, in a unit(), in a callout(), or in a unit() in a group. Or one
// sheet of 48 rows in one column, each with a note, in three parts, each in the one before.

#import "../lib.typ": *
#show: brief.with(title: [A sheet's work], author: "press")

#let where = sys.inputs.at("where", default: "page")
#let sheets = range(4).map(i => sheet((1fr, auto), ([Part], [Price]), across: 2,
  ..range(12).map(r => ([Part #i.#r], [#(r + 1)])).flatten()))
#let held = sheets.map(s => unit([Parts], "note", [Lead], s))
#let nested = range(3).fold(sheet((1fr, auto), ([Part], [Price]),
  ..range(48).map(r => ([Part #r#footnote[Note.]], [#(r + 1)])).flatten()),
  (body, _) => unit([Parts], "note", [Lead], body))
#if where == "page" { sheets.join() } else if where == "unit" { held.join() } else if (
  where == "callout") { sheets.map(s => callout(label: [Parts], s)).join() } else if (
  where == "group") { units(..held) } else { nested }
