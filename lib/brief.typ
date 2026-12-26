// The brief template: the general-purpose document.
// A template is composed from tokens, parts and composition, and never from another template, so
// it can be read, or copied, on its own.

#import "tokens.typ": *
#import "parts.typ": *

// The general-purpose document: a sheet, a guide, a brief. The title names the document once,
// in the PDF's metadata and in title-block(), and footer() prints it beside the status, the stamp
// and the page. `meta` sits where the title's line ends; `legend` is the line under it that
// says what its colours mean: none, or the note and then the chips for the states its pages
// carry, legend: ([Colour is state.], chip([SETTLED], "ok"), chip([DECIDE], "bad")), the note
// kept apart from the chips by `gutter`, sides-gap, however long it is. `gap`, part-gap, is the
// gap between the title block and the legend.
// `title-block` is the title block, which brief calls with `meta`: title-block.with(color: …) draws
// it with any of title-block()'s arguments, and none leaves it out.
// `footer` is the footer: none leaves it out, footer(status: [draft]) gives it a status, and
// footer(edition: …) other words. `numbering` is its pages', typst's own, which the footer prints:
// "1 / 1" is the page of the total, "1 of 1" says it in words, and "i" is the number alone.
// `header` is the head of its pages, typst's own: running-head() says which section each page after
// the first opens in, for a document read or opened anywhere. brief widens the top margin where the
// preset has no room for it. none, the default, sets none, and leaves one the document set before
// it. Each is passed here because a set page rule after the title block would start a new page.
// `face` sets all the document prints but its code and equations, its title and its pages' heads
// and feet among it: `face: ("Libre Franklin", ..face-text)` sets one press does not carry, with
// press's after it for the characters it lacks. `size` is the body's, which each part set at the
// body's size takes, callout's among them; a label, a table, a unit and a page's head and foot
// keep sizes of their own. `preset` is the page, and `calibration` is the printer's numbers, which
// set its margins, inks, tints and rules: tokens.typ's `calibration` says how. `shapes` is the
// shape each state draws: `shapes: (ok: "circle")` changes ok's, and parts.typ's `shapes` gives
// press's. `lang` is the document's language, `"es"` for Spanish: left out, it is the document's
// own, typst's English unless it sets another. A section is a heading, `= How it works`, drawn as
// a band, heading-band, and `==` is a labelled hairline under it, heading-label, which a rule of
// the document's own draws otherwise: #show heading.where(level: 1): heading-band.with(fill:
// navy). `caps: false` keeps the headings' case, which upper() would change.
//
//   #show: brief.with(title: [Rack power], author: "Your name", meta: [Site A · October 2026])
//
// The act layer comes first and the depth layer after it. A document marks where its depth
// layer starts with typst's own label, <depth>, on the heading that opens it, and brief starts
// it on a page of its own under `depth`, a line saying nothing past it is needed; none prints
// no line. A pointer into the depth layer is typst's own page reference,
// #ref(<label>, form: "page"), which prints "page 2" and links there: brief numbers its pages
// so that typst can.
//
//   = Reference — skip unless you need it <depth>
#let brief(
  title: none, author: (), meta: none, legend: none, title-block: title-block,
  header: none, footer: footer(), numbering: "1 / 1", face: face-text, size: sz.body, preset: card,
  calibration: calibration, shapes: shapes, lang: auto, caps: true,
  depth: [Nothing past this point is needed: what comes before it is the whole job.],
  gap: part-gap, gutter: sides-gap, body,
) = {
  let writer = _author(author)
  assert(type(header) != function,
    message: "brief(header:) takes the head of its pages, running-head(…), called, or none; got a "
      + "function")
  set page(.._page(if header == none { preset } else { _headed(preset) }, calibration),
    numbering: numbering, footer: footer, ..if header != none { (header: header) })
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

  assert(legend == none or (type(legend) == array and legend.len() > 1),
    message: "brief(legend:) takes none, its default, or the note and then its chips: "
      + "legend: ([Colour is state.], chip([DONE], \"ok\"))")
  assert(title-block == none or type(title-block) == function,
    message: "brief(title-block:) takes title-block, title-block.with(…) or none, which brief "
      + "calls with meta; got " + str(type(title-block)))
  // The title is counted here when nothing in the document prints it.
  _title-start()
  writer.start
  // The head, its title block and legend, is one part, with the part's own gaps inside.
  if title-block != none or legend != none {
    block(width: 100%, {
      set par(spacing: gap)
      if title-block != none {
        title-block(meta: meta)
        v(4pt)
      }
      if legend != none {
        let (note, ..chips) = legend
        grid(columns: (1fr, auto), column-gutter: gutter,
          align: (start + horizon, end + horizon),
          text(size: sz.micro, fill: ink-faint, note),
          context chips.join([ #h(3pt)#_hold(..chips)]))
        v(7pt)
      }
    })
  }
  body
}
