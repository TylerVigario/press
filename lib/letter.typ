// The letter template, and the parts only a letter uses.
// A template is composed from tokens, parts and composition, and never from another template, so
// it can be read, or copied, on its own.

#import "tokens.typ": *
#import "parts.typ": *

// A letter's own parts: letter() sets the letterhead, the date and continued(), and a letter takes
// the rest as it needs.
// The writer is the document's author, set once with `set document(author: "…")` or a
// template's `author`, which takes a name marked with unsourced(), and the date is written once,
// with dateline(), where the letter prints it; no part takes either again. The
// date is never the build stamp: a letter is dated the day it goes out, and its reader is
// outside, with no shelf copy to compare.


// The writer's name, a line of contact details, and a rule beneath. A contact item is text or
// a link; a link that shows its own address (link("mailto:…"), or link(url)[example.com])
// reads the same on paper as on screen, so link-note adds no footnote to it. `face` sets a
// letter in the face of the résumé it goes with, and align(center, letterhead(…)) centres the
// name and contact line to match a résumé's centred header; the rule stays full width.
#let letterhead(..contact, face: face-text) = block(width: 100%, above: 0pt, below: 22pt, context {
  // Where a letter starts, for continued().
  [#metadata(none)<press-letterhead>]
  set text(font: face)
  let items = _positional("letterhead", contact)
  stack(spacing: 7pt,
    text(size: sz.head, weight: 700, fill: ink, _writer()),
    ..if items.len() > 0 {
      (text(size: sz.small, fill: ink-soft,
        items.join(_between(text(fill: ink-faint, sym.dot.c), ..items))),)
    },
    line(length: 100%, stroke: _stroke(0.75pt, rule-mid)),
  )
})

// The letter's date, written once, where it prints. continued() reads it from here: each page
// takes the last one printed on it or before it, so a document of several letters dates each
// page by the letter it is a page of.
#let dateline(date) = [#metadata(date)<press-dateline>#date]

// The subject line. Each reference is kept whole, so an account number never breaks across a
// line, and stays text a reader can copy.
#let re(..refs, words: (re: [Re:])) = {
  let refs = _positional("re", refs)
  block(above: 1.2em, below: 1.2em,
    [#text(weight: 700, _words("re", words, "re").re) #refs.map(r => box(r)).join([; ])])
}

// What goes with the letter, one item to a line, under the singular word for one item and the
// plural for more.
#let enclosures(..items, words: (singular: [Enclosure], plural: [Enclosures])) = {
  let items = _positional("enclosures", items)
  assert(items.len() > 0, message: "enclosures() needs at least one item")
  let w = _words("enclosures", words, "singular", "plural")
  let label = if items.len() == 1 { w.singular } else { w.plural }
  block(above: 2em, breakable: false, {
    text(weight: 700, label)
    context pad(.._sided((start: 1.2em, top: 2pt)), items.join(linebreak()))
  })
}

// A header for page two onward: the writer, the date and the page number, so a page parted
// from the first still says whose letter it is, each kept apart from the next by `gutter`,
// sides-gap, however long the writer's name. The date is centred, and where the name is too long
// to stand beside it there on one line, the date stands beside the page number instead, since a
// header prints nearer the paper's edge by each line it wraps to. Page one is left to the
// letterhead. In a document of several letters, each letter's first page is the one its
// letterhead is on, left to it, and its pages are numbered from there, to the page before the next
// letterhead; with no letterhead, as the page's own count numbers them. The number is set as the
// page's own `numbering` sets it, as in a footer, so its words are the numbering's, before it or
// after: `(n, ..total) => [#n. oldal]` prints 2. oldal, and "1 of 1" prints 2 of 3. typst prints a
// numbered page's number at its foot too, but for a page whose `footer` is none or its own.
//
// It prints 0.5in or more from the edge on a page with room for it, as reading has; letter()
// makes the room on any.
//
//   #set page(..reading, numbering: "1 of 1", header: continued(), footer: none)
#let continued(gutter: sides-gap) = context {
  // Which pages have this header, for the last of a letter's.
  [#metadata(none)<press-continued>]
  let pages(mark) = query(mark).map(m => m.location().page())
  let (here-page, letters) = (here().page(), pages(<press-letterhead>))
  let first = letters.filter(q => q <= here-page).at(-1, default: none)
  let (n, total) = if first == none { (counter(page).get().first(), _page-total) } else {
    // A letter ends before the next letterhead, or on the last page with this header.
    (here-page - first + 1, () => {
      let next = letters.find(q => q > here-page)
      if next == none { pages(<press-continued>).last() - first + 1 } else { next - first }
    })
  }
  if first != here-page and n > 1 {
    set text(size: sz.fine, fill: _cal(ink-soft))
    let dates = query(<press-dateline>).filter(m => m.location().page() <= here-page)
    let date = if dates.len() > 0 { _again(dates.last().value) }
    let (writer, number) = (_writer(), _numbered(n, total))
    layout(region => {
      let side = (region.width - measure(date).width - 2 * gutter) / 2
      let (columns, align) = if measure(writer).width <= side {
        ((1fr, auto, 1fr), (start, center, end))
      } else { ((1fr, auto, auto), start) }
      grid(columns: columns, column-gutter: gutter, align: align, writer, date, number)
    })
  }
}


// A letter: the reading page, the letterhead, and the date once; page two onward carries
// continued()'s header. The body is the letter from the recipient on, ending with signature() and,
// where it has them, enclosures(). `face` sets the letter, letterhead included, in the face of a
// résumé it goes with, and `centred` centres the letterhead to match a centred head. `header` is
// the header for page two onward, and none leaves it out. `numbering` is its pages', typst's own,
// which the header prints, "Page 2". typst gives a contents list or a page reference the number
// with no total, and there it is the number alone. `footer` is a footer, which a letter has none
// of: its reader is outside, with no shelf copy to compare. The page has room for one line of it,
// 0.5in or more from the paper's edge: a top margin under 0.8in, as card's is, is 0.8in where
// there is a header. `contact` is a list of items, or one item alone. `preset` is the page,
// reading by default: `preset: (..reading, paper: "a4")` sets the letter on A4. `calibration` is
// the printer's numbers, which set its margins, inks, tints and rules: tokens.typ's `calibration`
// says how. `shapes` is the shape each state draws: `shapes: (ok: "circle")` changes ok's, and
// parts.typ's `shapes` gives press's. `lang` is the letter's language, `"es"` for Spanish: left
// out, it is the document's own, typst's English unless it sets another.
//
//   #show: letter.with(title: [Letter to the county], author: "Your Name",
//     contact: ([Town, ST], link("mailto:you@example.com")), date: [15 October 2026])
#let letter(
  title: none, author: (), contact: (), date: none, face: face-text, centred: false,
  header: continued(), footer: none,
  numbering: (n, ..total) => if total.pos() == () [#n] else [Page #n],
  preset: reading, calibration: calibration, shapes: shapes, lang: auto, body,
) = {
  let writer = _author(author)
  // The header is above the body by 30% of the top margin, typst's own, or by as much less as keeps
  // its foot 0.63in from the paper's edge, and so a line's capitals, accents and all, 0.5in.
  let ascent(top) = if top == none { 30% } else { calc.min(0.3 * top, top - 0.63in) }
  let preset = if header == none { preset } else { _headed(preset, ascent: ascent) }
  set page(.._page(preset, calibration), numbering: numbering, header: header, footer: footer)
  // press's rules for all a template sets, the same in each: its title and author, the
  // calibration, the shape each state draws, and how it sets code, equations, quotes, links and
  // the paragraph before a signature. _house, in parts.typ, says how.
  show: _house.with(title: title, author: writer.meta, calibration: calibration,
    shapes: shapes)
  set text(font: face, size: sz.body, fill: ink, ..if lang != auto { (lang: lang) })
  set par(leading: 0.6em, spacing: 1.05em)
  // A list's items are further apart than the lines within one, so a wrapped item reads as one,
  // and nearer than paragraphs, so the paragraph after a list is not its last item.
  set list(spacing: 0.8em)
  set enum(spacing: 0.8em)

  // The title is counted here when nothing in the document prints it.
  _title-start()
  writer.start
  let head = letterhead(..if type(contact) == array { contact } else { (contact,) }, face: face)
  if centred { align(center, head) } else { head }
  if date != none { dateline(date); parbreak() }
  body
}
