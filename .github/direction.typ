// Every part and template of press's, for .github/direction.sh, which draws it in a document read
// left to right and in one read right to left, and holds the one to be the mirror of the other.
// --input lang= is the document's language, en, he or ar; --input letters= the script its words are
// in, latin, hebrew or arabic, so each direction also holds words read the other way; and --input
// set= what it draws: the parts, one to a page, each page named by a <direction> mark, one of the
// templates, a form, a figure or a stamp. A word is one letter, so where it stands does not hang on
// how its letters run, a letter the same from either side; and a body is boxes of several widths,
// which read in the document's direction whatever it is.
#import "/lib.typ": *

#let lang = sys.inputs.at("lang", default: "en")
#let (a, b, c, d) = (latin: ("H", "I", "O", "X"), hebrew: ("ם", "ס", "ט", "ח"),
  arabic: ("ا", "د", "ر", "و")).at(sys.inputs.at("letters", default: "latin"))
#let run(n) = range(n).map(i => box(width: (9 + calc.rem(i * 7, 13)) * 1pt, height: 5pt,
  fill: ink)).join([ ])
#let (word, body) = (run(1), run(60))
// Sides given by the line's own names, each its own size, for a part that takes them.
#let sides = (stroke: (start: 4pt, end: 1pt), inset: (start: 21pt, end: 5pt, y: 4pt))

#let parts = (
  eyebrow: eyebrow(a),
  title-block: title-block(meta: b),
  running-head: [= #a
    #running-head(meta: b)],
  heading-band: section(color: bad, { show heading: heading-band; heading(a) }),
  heading-band-sides: { show heading: heading-band.with(inset: sides.inset); heading(a) },
  heading-label: section(color: ok, { show heading: heading-label; heading(a) }),
  // Numbered by a letter, which typst would set with the words, whichever way they are read.
  heading-band-numbered: { show heading: heading-band; heading(numbering: n => a, b) },
  heading-label-numbered: section(color: ok, { show heading: heading-label
    heading(numbering: n => a, [#b #body]) }),
  callout: callout(tone: "warn", label: a, body),
  callout-bare: callout(tone: "ok", body),
  callout-sides: callout(..sides, body),
  panel: panel(label: a, body),
  panel-sides: panel(..sides, body),
  banner: banner(body),
  safety-message: safety-message("warning", body, words: (danger: a, warning: a, caution: a,
    notice: a)),
  safety-message-sides: safety-message("notice", body, ..sides, label-inset: sides.inset,
    words: (danger: a, warning: a, caution: a, notice: a)),
  code: code(body),
  code-sides: code(body, ..sides),
  link-note: { show link: link-note; link("https://X", word) },
  item: item(1, a, body),
  steps: steps((a, body), (b, body)),
  flow: flow(a, b, c),
  flow-sides: flow(a, b, ..sides),
  colophon: colophon(body),
  addendum: addendum(b, body, label: a),
  addendum-sides: addendum(b, body, label: a, ..sides),
  src: [#word #src("one", "two")],
  sources: sources(("one", a, "https://X"), ("two", b, "https://O"), label: c),
  unsourced: [#unsourced(a)

    #unsourced(kind: "estimate", words: (estimate: b), word)

    #unsourced(kind: "estimate", words: (estimate: b), a)],
  updated: updated(words: (updated: a, unstamped: a)),
  scan: scan(body),
  unit: unit(a, "ok", b, body),
  unit-sides: unit(a, "ok", b, body, ..sides),
  units: units(unit(a, "ok", b, body), unit(b, "bad", c, body), unit(c, "warn", d, body)),
  units-grid: units(pack: "grid", unit(a, "ok", b, body), unit(b, "bad", c, body)),
  units-three: units(across: 3, unit(a, "ok", b, body), unit(b, "bad", c, body),
    unit(c, "warn", a, body), unit(a, "note", c, body)),
  chip: chip(a, "ok"),
  chip-bare: chip(a, "bad", boxed: false),
  chip-sides: chip(a, "ok", ..sides),
  decision: decision(1, a, body),
  decision-sides: decision(1, a, body, badge-inset: sides.inset),
  sheet: sheet((auto, 1fr, auto), (a, b, c), word, body, d, d, word, a, blank: 1),
  sheet-sides: sheet((auto, 1fr), (a, b), word, body, inset: sides.inset, blank: 1,
    stroke: (start: 4pt, end: 1pt, y: 1pt), blank-stroke: (start: 1pt, end: 3pt, y: 1pt)),
  // Parts in parts, a cell of a sheet among them.
  nested: [
    #callout(label: a)[#unit(b, "bad", c, addendum(a, body, label: b)) #flow(a, b)]
    #sheet((1fr, 1fr), (a, b), callout(tone: "ok", body), decision(2, a, word),
      addendum(a, enclosures(b, words: (singular: c, plural: c)), label: d), num(5))
    #units(unit(a, "ok", b, decision(1, c, body)), unit(b, "warn", c, flow(a, b, c)))
  ],
  // A direction the document gives by hand, whatever its language's.
  dir-given: {
    set text(lang: "en", dir: if lang == "he" { rtl } else { ltr })
    callout(label: a, body)
  },
  sheet-across: sheet((auto, 1fr), (a, b), across: 2,
    ..range(5).map(i => (c, run(i + 1))).flatten()),
  writein: writein(2, label: a),
  checkbox: [#checkbox(checked: true) #a],
  checkbox-sides: [#checkbox(stroke: (start: 2pt, end: 1pt, y: 1pt)) #a],
  signature: signature(name: a, closing: b, words: (date: c)),
  signature-below: signature(name: a, dated: "below", words: (date: c)),
  letterhead: letterhead(a, b, c),
  dateline: dateline(a),
  re: re(a, b, words: (re: word)),
  enclosures: enclosures(a, b, words: (singular: c, plural: c)),
  entry: [#entry(a, b, c) #body],
  entry-flush: [#entry(a, b, c, flush: true) #body],
  entry-stacked: [#entry(a, b, c, flush: true, stacked: true) #body],
)

// press's own list of the languages read right to left against typst's reading: each two-letter
// code sets a box where its lines start, and _dir() says where that is.
#let reads-as-typst = {
  let letters = "abcdefghijklmnopqrstuvwxyz".clusters()
  for code in letters.map(x => letters.map(y => x + y)).flatten() {
    place(top + left, block(width: 20pt, text(lang: code, context align(start,
      box(width: 1pt, height: 1pt)[#metadata((code: code, right: _dir() == rtl))<reads>]))))
  }
  context for m in query(<reads>) {
    let right = m.location().position().x > here().position().x + 10pt
    assert(right == m.value.right, message: "typst reads " + m.value.code + " from the "
      + if right { "right" } else { "left" } + ", and press's _rtl says otherwise")
  }
}

// A sheet's own reckoning of its insets takes the line's sides: 9pt of words, 21pt and 5pt.
#let sheet-insets = context {
  let width = measure(sheet((auto,), (word,), word, inset: sides.inset)).width
  assert(calc.abs(width.pt() - 35) < 0.01, message: "sheet(inset: (start: 21pt, end: 5pt)) is "
    + repr(width) + " wide round 9pt, not 35pt")
}

#let told = (title: a, author: b, lang: lang)
#let set-name = sys.inputs.at("set", default: "parts")
#if set-name == "parts" [
  #show: base.with(..told)
  #for (name, part) in parts { page[#metadata(name)<direction>#part] }
  #page[#metadata("languages")<direction>#reads-as-typst#sheet-insets]
] else if set-name == "form" [
  // A form is measured from its page's top-left corner in either direction. An answer starts at
  // the point it is given, and a tick is centred on its own.
  #set text(lang: lang)
  #form(rect(width: 300pt, height: 200pt, stroke: none), {
    place(dx: 100pt, dy: 40pt, a)
    tick(60pt, 120pt)
  })
] else if set-name == "number" [
  // A figure is read left to right in every language.
  #set text(lang: lang)
  #num(-1234.5)
] else if set-name == "stamp" [
  // A stamp is too, after its word as the page is read.
  #set text(lang: lang)
  #updated(words: (updated: a, unstamped: a))
] else if set-name == "brief" [
  #show: brief.with(..told, meta: c, legend: (d,
    chip(a, "ok", boxed: false), chip(b, "bad", boxed: false), chip(c, "warn")),
    footer: footer(status: c, edition: d), header: running-head(meta: d))
  = #a
  == #b
  #body
  #pagebreak()
  #body
] else if set-name == "letter" [
  #show: letter.with(..told, contact: (a, c, d), date: c,
    header: continued(), numbering: (n, ..total) => [#word #n], footer: footer(status: c, edition: d))
  #body
  #pagebreak()
  #body
] else if set-name == "recipe" [
  #show: recipe.with(..told, yield: b, method: c, time: d, intro: body,
    footer: footer(edition: updated(words: (updated: c, unstamped: c))))
  = #a
  #body
] else if set-name == "resume" [
  #show: resume.with(..told, headline: c, contact: (a, c, d))
  = #a
  #entry(a, b, c)
  #body
]
