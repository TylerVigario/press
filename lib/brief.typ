// The brief template: the general-purpose document.
// A template is composed from tokens, parts and composition, and never from another template, so
// it can be read, or copied, on its own.

#import "tokens.typ": *
#import "parts.typ": *

// The general-purpose document: a sheet, a guide, a brief. The title names the document once,
// in the PDF's metadata and in header(), and footer() prints it beside the status, the stamp
// and the page. `meta` sits at the right of the header; `legend` is the line under it that
// says what its colours mean: none, or the note and then the chips for the states its pages
// carry, legend: ([Colour is state.], chip([SETTLED], "ok"), chip([DECIDE], "bad")), the note
// kept apart from the chips however long it is.
// `header` is the header, which brief calls with `meta`: header.with(color: …) draws it with any
// of header()'s arguments, and none leaves it out.
// `footer` is the footer: none leaves it out, footer(status: [draft]) gives it a status, and
// footer(edition: …) other words. It is passed here because a set page rule after the header
// would start a new page.
// `preset` is the page, and `calibration` is the printer's numbers, which set its margins, inks,
// tints and rules: tokens.typ's `calibration` says how. `lang` is the document's language, `"es"`
// for Spanish: left out, it is the document's own, typst's English unless it sets another. A
// section is a heading, `= How it works`, drawn as a band, heading-band, and `==` is a labelled
// hairline under it, heading-label, which a rule of the document's own draws otherwise:
// #show heading.where(level: 1): heading-band.with(fill: navy). `caps: false` keeps the headings'
// case, which upper() would change.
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
  title: none, author: (), meta: none, legend: none, header: header, footer: footer(),
  preset: card, calibration: calibration, lang: auto, caps: true,
  depth: [Nothing past this point is needed: what comes before it is the whole job.],
  body,
) = {
  let writer = _author(author)
  set document(title: title, author: writer.meta)
  set page(.._page(preset, calibration), numbering: "1", footer: footer)
  // The calibration, applied to all the template sets: its inks, its strokes and its bands.
  show: _calibrate.with(calibration)
  // The paragraph before a signature, kept on its page.
  show par: _signed
  set text(font: face-text, size: sz.small, fill: ink, ..if lang != auto { (lang: lang) })
  // Paragraphs further apart than a list's items, and items than lines, so each reads as one:
  // a paragraph ends where its gap shows, and the one after a list is not its last item's.
  set par(leading: 0.52em, spacing: 0.8em)
  // A list's items are further apart than the lines within one, so a wrapped item reads as one.
  set list(indent: 0.65em, body-indent: 0.34em, spacing: 0.65em)
  set enum(spacing: 0.65em)
  // Code is set a step below the text around it, as sz.fine is to sz.small; typst's own rule for
  // raw sets it at 0.8em first, which this is relative to.
  show raw: set text(font: face-mono, size: sz.fine / sz.small / 0.8 * 1em)
  // Equations in the math face that sits with the text, not typst's own serif one.
  show math.equation: set text(font: face-math)
  // typst curls a quote typed in markup and prints one in a string as it is, so a string read
  // from data, or a title given as one, would print straight beside curled prose. This curls a
  // string's quotes by typst's own rules, so a page has one form whichever way its text came.
  // Code and math keep theirs straight, and so does an address link-note prints.
  show text: _curl
  show raw: set smartquote(enabled: false)
  show math.equation: set smartquote(enabled: false)
  show raw.where(block: true): code
  show link: link-note
  // A section is a heading: = draws it as a band, heading-band, and == as a labelled hairline,
  // heading-label, in the section's colour, slate unless section(color:) says otherwise; a rule of
  // the document's own draws either otherwise. Its gaps are the paragraph gap at the body size,
  // since a heading's own em is its larger size.
  show heading: set block(above: 0.8 * sz.small, below: 0.8 * sz.small)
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
  assert(header == none or type(header) == function,
    message: "brief(header:) takes header, header.with(…) or none, which brief calls with meta; "
      + "got " + str(type(header)))
  // The title is counted here when nothing in the document prints it.
  _title-start()
  writer.start
  // The head, its header and legend, is one part, with the part's own gaps inside.
  if header != none or legend != none {
    block(width: 100%, {
      set par(spacing: _part-gap)
      if header != none {
        header(meta: meta)
        v(4pt)
      }
      if legend != none {
        let (note, ..chips) = legend
        grid(columns: (1fr, auto), column-gutter: _sides-gap,
          align: (left + horizon, right + horizon),
          text(size: sz.micro, fill: ink-faint, note),
          chips.join([ #h(3pt) ]))
        v(7pt)
      }
    })
  }
  body
}
