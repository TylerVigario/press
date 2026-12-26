// The recipe template: a recipe card.
// A template is composed from tokens, parts and composition, and never from another template, so
// it can be read, or copied, on its own.

#import "tokens.typ": *
#import "parts.typ": *

// A recipe card: the card page, a title block naming the dish with its yield, method and time, and
// a line of introduction under it. The body is the cook and then the reference: the ingredients and
// the method first, then the reference, and writein() for what the cook changed. A card marks where
// its reference starts with typst's own label, <depth>, on the heading that opens it, and recipe
// starts it on a page of its own under `depth`, a line saying page one is the whole cook; none
// prints no line. A pointer into the reference is typst's own page reference,
// #ref(<label>, form: "page"), as in a brief: recipe numbers its pages so that typst can. A section
// is a heading, `= Method`, drawn as a band, heading-band, and `==` is a labelled hairline under
// it, heading-label, which a rule of the card's own draws otherwise, as in a brief; `caps: false`
// keeps the headings' case, which upper() would change. `title-block` is the title block, which
// recipe calls with the yield, method and time as its `meta`: title-block.with(color: …) draws it
// with any of title-block()'s arguments, and none leaves it out. `footer` is the footer: none
// leaves it out. `numbering` is its pages', typst's own, which the footer prints, as in a brief.
// `face` and `size` are the card's, as a brief's are. `preset` is the page, and `calibration` is
// the printer's numbers, which set its margins, inks, tints and rules: tokens.typ's `calibration`
// says how. `shapes` is the shape each state draws: `shapes: (ok: "circle")` changes ok's, and
// parts.typ's `shapes` gives press's. `lang` is the card's language, `"es"` for Spanish: left out,
// it is the document's own, typst's English unless it sets another. `gap`, part-gap, is the gap
// between the title block and the introduction.
//
//   #show: recipe.with(title: [Black beans], yield: [serves 8], method: [stovetop],
//     time: [about 40 min], intro: [A pot of beans for the week.])
#let recipe(
  title: none, author: (), yield: none, method: none, time: none, intro: none,
  title-block: title-block, footer: footer(), numbering: "1 / 1", face: face-text, size: sz.body,
  preset: card, calibration: calibration, shapes: shapes, lang: auto, caps: true,
  depth: [Nothing past this point is needed to cook. Page 1 is the whole job.],
  gap: part-gap, body,
) = {
  let writer = _author(author)
  set page(.._page(preset, calibration), numbering: numbering, footer: footer)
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
  // A section is a heading: = draws it as a band, heading-band, and == as a labelled hairline,
  // heading-label, in the section's colour, slate unless section(color:) says otherwise; a rule of
  // the document's own draws either otherwise. Its gaps are the paragraph gap at the body size,
  // since a heading's own em is its larger size.
  show heading: set block(above: 0.8 * size, below: 0.8 * size)
  show heading.where(level: 1): heading-band.with(caps: caps)
  show heading.where(level: 2): heading-label.with(caps: caps)
  show <depth>: it => {
    pagebreak(weak: true)
    if depth != none {
      text(size: sz.fine, style: "italic", fill: ink-soft, depth)
      v(6pt)
    }
    it
  }

  assert(title-block == none or type(title-block) == function,
    message: "recipe(title-block:) takes title-block, title-block.with(…) or none, which recipe "
      + "calls with its yield, method and time as meta; got " + str(type(title-block)))
  // The title is counted here when nothing in the document prints it.
  _title-start()
  writer.start
  // The head, its title block and intro, is one part, with the part's own gaps inside.
  if title-block != none or intro != none {
    block(width: 100%, {
      set par(spacing: gap)
      if title-block != none {
        let told = (yield, method, time).filter(x => x != none)
        title-block(meta: context told.join(_between([·], ..told)))
      }
      if intro != none {
        if title-block != none { v(3pt) }
        text(size: sz.micro, fill: ink-soft, intro)
      }
    })
    v(7pt)
  }
  body
}
