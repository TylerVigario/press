// The base template: press's defaults for a page a document lays out itself.
// A template is composed from tokens, parts and composition, and never from another template, so
// it can be read, or copied, on its own.

#import "tokens.typ": *
#import "parts.typ": *

// The bare setup, for a document that lays out its own page: press's defaults for the page, the
// type and the rules for code and links, and the document's title and author, with nothing
// drawn. Like every template it keeps its own lines, so it can be read, or copied, on its own.
// A set rule written after it changes any of these for the document it is in: `#set par(leading:
// 0.58em)` after the show rule wins over base's own. `face` sets all the document prints but its
// code and equations, its title and its pages' heads and feet among it: `face: ("Libre Franklin",
// ..face-text)` sets one press does not carry, with press's after it for the characters it lacks.
// `size` is the body's, which each part set at the body's size takes, callout's among them; a
// label, a table, a unit and a page's head and foot keep sizes of their own. `preset` is the page,
// and `calibration` is the printer's numbers, which set its margins, inks, tints and rules:
// tokens.typ's `calibration` says how. `shapes` is the shape each state draws: `shapes: (ok:
// "circle")` changes ok's, and parts.typ's `shapes` gives press's. `lang` is the document's
// language, `"es"` for Spanish, set where the template sets its type: left out, the language is
// the document's own, typst's English unless it sets another.
//
//   #show: base.with(title: [Rack power], author: "Your name", preset: reading)
#let base(title: none, author: (), face: face-text, size: sz.body, preset: card,
  calibration: calibration, shapes: shapes, lang: auto, body) = {
  let writer = _author(author)
  set page(.._page(preset, calibration))
  // press's rules for all a template sets, the same in each: its title and author, the
  // calibration, the shape each state draws, and how it sets code, equations, quotes, links and
  // the paragraph before a signature. _house, in parts.typ, says how.
  show: _house.with(title: title, author: writer.meta, calibration: calibration,
    shapes: shapes)
  set text(font: face, size: size, fill: ink, ..if lang != auto { (lang: lang) })
  // Paragraphs further apart than a list's items, and items than lines, so each reads as one:
  // a paragraph ends where its gap shows, and the one after a list is not its last item's.
  set par(leading: 0.52em, spacing: 0.8em)
  // A list's items are further apart than the lines within one, so a wrapped item reads as one.
  set list(indent: 0.65em, body-indent: 0.34em, spacing: 0.65em)
  set enum(spacing: 0.65em)
  // The title is counted here when nothing in the document prints it.
  _title-start()
  writer.start
  body
}
