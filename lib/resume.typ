// The résumé template, and the part only a résumé uses.
// A template is composed from tokens, parts and composition, and never from another template, so
// it can be read, or copied, on its own.

#import "tokens.typ": *
#import "parts.typ": *

// A résumé is read first by an applicant-tracking parser, which takes its text in the order the
// page gives it, and then by a person. So it keeps to one column: a section is a heading, and a
// role is one paragraph, read in the order it is printed.

// One role: the role in bold, the organisation after it and then its dates, in one paragraph and
// in that order on the line, so a parser reads the three in order however it reads a page. A
// parser that groups a page's text by where it stands reads dates set apart at the end of the
// line after every role, and a role read beside another role's dates is a wrong work history.
// The dates are kept whole with the dot before them, so a line that cannot hold them carries
// them onto the next. `stacked` puts the organisation and its dates on a line of their own,
// under the role, for organisations that carry a place. `flush: true` sets the dates at the
// end of the line instead, on a role's last line, where a parser that reads a page's text in
// the order it is written still reads them in order. A page never ends on a role: the entry
// stays with what follows it, which it sets `gap`, part-gap, below it. `weight` is the role's, and
// `dates-fill` the dates'.
//
//   #entry([Network technician], [Valley Broadband], [2021 – present])
#let entry(role, org, dates, stacked: false, flush: false, weight: 700, dates-fill: ink-soft,
  above: 1em, gap: part-gap) = block(width: 100%, above: above, below: gap, sticky: true, {
  let role = strong(delta: 0, text(weight: weight, role))
  let dash = context _between([—], role, org)
  if flush {
    // The dates, pushed to the line's end. Joined to an empty box, so dates that do not fit on
    // the line go to the next one whole and still at its end: a line drops space that starts it,
    // not a box.
    let when = [#box(width: 0pt)#sym.wj#h(1fr)#sym.wj#box(text(fill: dates-fill, dates))]
    if stacked { [#role #when \ #org] } else { [#role#dash#org #when] }
  } else {
    let when = box(text(fill: dates-fill)[#sym.dot.c #dates])
    if stacked { [#role \ #org #when] } else { [#role#dash#org #when] }
  }
  // It leads what follows it, as a heading does.
  [#metadata(none)<press-leads>]
})


// A résumé: one column to a page, with no footer. The head is the writer's name, from the
// document's author, with the headline and a line of contact details under it; `centred` centres
// it, and a letter that goes with it passes centred: true and the same face. A section is a
// heading, `= Experience`, in the accent and ruled beneath, and a role is an entry(). `size` is
// the body text, and the headline and the contact line are sized from it, 1.1 and 0.95 times
// `size`, where `headline-size` and `contact-size` are auto. A heading is set at `heading-size`,
// 1.1 times `size` where it is auto, in `heading-weight`, its letters `heading-tracking` apart,
// over a rule `rule-stroke` draws, and the name at `name-size` in `name-weight`. `caps: false`
// keeps the headings' case, which upper() would change.
// A set rule after the show rule changes a heading's gaps: `#show heading: set block(above: 8pt)`
// for the space above, `below:` for the space under the rule, and `inset: (bottom: 2pt)` for the
// space between the title and its rule. `contact` is a list of items, or one item alone.
// `preset` is the page, plain by default: `preset: (..plain, paper: "a4")`. `calibration` is the
// printer's numbers, which set its margins, inks, tints and rules: tokens.typ's `calibration` says
// how. `shapes` is the shape each state draws: `shapes: (ok: "circle")` changes ok's, and
// parts.typ's `shapes` gives press's. `lang` is the résumé's language, `"es"` for Spanish: left
// out, it is the document's own, typst's English unless it sets another.
//
//   #show: resume.with(title: [Your Name — Résumé], author: "Your Name",
//     headline: [Network and systems], contact: ([Town, ST], link("mailto:you@example.com")))
#let resume(
  title: none, author: (), headline: none, contact: (), face: face-text, centred: false,
  size: sz.body, accent: slate, caps: true, heading-size: auto, heading-weight: 700,
  heading-tracking: 0.5pt, rule-stroke: 0.5pt, name-size: sz.title, name-weight: 700,
  headline-size: auto, contact-size: auto, contact-fill: ink-soft, dot-fill: ink-faint,
  preset: plain, calibration: calibration, shapes: shapes, lang: auto, body,
) = {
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
  let contact = if type(contact) == array { contact } else { (contact,) }
  // The rule's width is found in context, as one given in em needs.
  show: it => context {
    show heading: set block(above: 1.1em, below: 0.6em, inset: (bottom: 0.3em),
      stroke: (bottom: _stroked-in(calibrated(calibration), rule-stroke, rule-mid)), sticky: true)
    it
  }
  let heading-size = if heading-size == auto { 1.1 * size } else { heading-size }
  show heading: it => context {
    let style = text.with(size: heading-size, weight: heading-weight, fill: accent,
      tracking: heading-tracking)
    let (number, words) = _heading(it, caps)
    block(width: 100%, style(_hanging(it, number, style(number), number + words)))
  }

  let headline-size = if headline-size == auto { 1.1 * size } else { headline-size }
  let contact-size = if contact-size == auto { 0.95 * size } else { contact-size }
  // The name's box ends at its descenders, not its baseline, so the gap under it clears a g or
  // a y at any body size.
  let head = block(width: 100%, above: 0pt, below: 1.2em, context stack(spacing: 0.6em,
    text(size: name-size, weight: name-weight, bottom-edge: "descender",
      _writer(what: "a résumé")),
    ..if headline != none { (text(size: headline-size, fill: accent, headline),) },
    ..if contact.len() > 0 {
      (text(size: contact-size, fill: contact-fill,
        contact.join(_between(text(fill: dot-fill, sym.dot.c), ..contact))),)
    },
  ))
  // The title is counted here when nothing in the document prints it.
  _title-start()
  writer.start
  if centred { align(center, head) } else { head }
  body
}
