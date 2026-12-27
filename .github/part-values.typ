// part-values.typ — each value a part draws with, given as an argument, for .github/part-values.sh.
// Each case is a part drawn twice, on a page of its own: with its defaults, and with one argument
// given, a colour in #e4007c, named for where the part draws it: as text, as a fill or as a stroke.
// A line is given twice more, as none and as no side, which draw none.
// The pages after them draw parts given press's colours, which the calibration --input calibration=
// names sets, press's own (own), an ink of 6 (ink-6), a fill of 1.5 (fill-1.5) or rules of 1pt
// (rule-1); colours of the document's own, drawn as given; a heading part in a section's colour;
// lines thinner than the calibration's floor; a value given two ways, which must draw the same; a
// link under a template that installs link-note, with and without a link-note of the document's
// own; and fills of the document's own, on which every glyph reads 4.5:1. Each page records what
// it draws as <part-value>, its page and what part-values.sh checks there. A sheet's blank row is
// measured last, and compiling asserts it is its blank-height tall.
#import "/lib.typ": *

#let given = ((own: calibration, "ink-6": (ink: 6), "fill-1.5": (fill: 1.5),
  "rule-1": (rule: (rule-hair: 1pt, rule-mid: 1pt, slate: 1pt, ink: 1pt)))
  .at(sys.inputs.at("calibration", default: "own")))
#let c = calibrated(given)
#let hex(colour) = rgb(colour).to-hex().slice(1)
#let mag = rgb("#e4007c")

#let code-with(..a) = {
  show raw.where(block: true): code.with(..a)
  raw("let s = \"a string\"; // a comment", block: true, lang: "rust")
}
// Each part, given its arguments, a: what part-values.sh sets it on a page with.
#let parts = (
  eyebrow: a => eyebrow([Label], ..a),
  title-block: a => title-block(meta: [Meta], ..a),
  // The section it names is the last to start before it.
  running-head: a => [
    = A section of some length
    #running-head(meta: [Meta], ..a)
  ],
  callout: a => callout(label: [Label], ..a)[Body],
  callout-ok: a => callout(label: [Label], tone: "ok", ..a)[Body],
  panel: a => panel(label: [Label], ..a)[Body],
  banner: a => [#banner(..(height: 3in) + a)[Body] After it.],
  safety-message: a => safety-message("warning", ..a)[Body],
  unit: a => unit([Label], "ok", [Lead], [Body], ..a),
  code: a => code-with(..a),
  item: a => item(1, [Title], [Body], ..a),
  steps: a => steps(([One], [Body]), ([Two], [Body]), ..a),
  addendum: a => addendum([May 2026], [Body], ..a),
  flow: a => flow([One], [Two], ..a),
  chip: a => chip([Label], "ok", ..a),
  chip-unboxed: a => chip([Label], "ok", boxed: false, ..a),
  decision: a => decision(1, [Question], [Note], ..a),
  colophon: a => colophon([Colophon], ..a),
  src: a => src("k", ..a),
  footer: a => footer(status: [draft], ..a),
  writein: a => writein(2, label: [Label], ..a),
  checkbox: a => [#checkbox(..a) Tick],
  link-note: a => { show link: link-note.with(..a); link("https://example.org/a")[A link] },
  heading-band: a => { show heading.where(level: 1): heading-band.with(..a); heading[Band] },
  heading-label: a => {
    show heading.where(level: 2): heading-label.with(..a)
    heading(level: 2)[Label]
  },
  sheet: a => sheet((1fr, auto), ([Item], [Count]), [Bolts], [1,200], [Nuts], [800], blank: 1,
    ..a),
  sheet-paragraphs: a => sheet((1fr,), ([Note],), [One.#parbreak()Two.], ..a),
  signature: a => signature(name: [Pat Example], closing: [Yours,], signed: false, ..a),
  // Signed in ink, its date line beside the name's, and under it.
  signature-ink: a => signature(name: [Pat Example], closing: [Yours,], ..a),
  signature-below: a => signature(name: [Pat Example], dated: "below", ..a),
  // Each between lines of text, so the gaps around it are drawn.
  entry: a => [Before. #entry([Role], [Organisation], [2021 – present], ..a) What the role did.],
  re: a => [Before. #re([Account 1], [Visit 2], ..a) After.],
  enclosures: a => [Before. #enclosures([One], [Two], ..a)],
  letterhead: a => [#letterhead([Town], [555-0100], ..a) After.],
  tick: a => block(width: 40pt, height: 40pt, tick(20pt, 20pt, ..a)),
  // Page two of a letter whose pages are numbered from the first.
  continued: a => { counter(page).update(2); dateline([1 May 2026]); continued(..a) },
)
// (part, argument, value, where #e4007c is drawn): each argument a part takes for what it draws.
#let cases = (
  ("eyebrow", "weight", 400, ()), ("eyebrow", "tracking", 0pt, ()),
  ("title-block", "weight", 400, ()), ("title-block", "fill", mag, ("text",)),
  ("title-block", "meta-size", 14pt, ()), ("title-block", "meta-fill", mag, ("text",)),
  ("title-block", "rule-stroke", 1pt + mag, ("stroke",)), ("title-block", "gap", 2em, ()),
  ("title-block", "gutter", 5in, ()),
  ("running-head", "size", 14pt, ()), ("running-head", "weight", 400, ()),
  ("running-head", "fill", mag, ("text",)), ("running-head", "color", mag, ("stroke",)),
  ("running-head", "meta-size", 14pt, ()), ("running-head", "meta-fill", mag, ("text",)),
  ("running-head", "rule-stroke", 1pt + mag, ("stroke",)), ("running-head", "gap", 2em, ()),
  ("running-head", "gutter", 5in, ()),
  ("callout", "fill", mag, ("fill",)), ("callout", "stroke", (left: 1pt + mag), ("stroke",)),
  ("callout", "inset", 2pt, ()), ("callout", "label-size", 14pt, ()),
  ("callout", "color", mag, ("text", "stroke")), ("callout", "gap", 2em, ()),
  ("callout-ok", "color", mag, ("text", "fill", "stroke")),
  ("panel", "fill", mag, ("fill",)), ("panel", "stroke", 1pt + mag, ("stroke",)),
  ("panel", "inset", 2pt, ()), ("panel", "radius", 5pt, ()), ("panel", "label-size", 14pt, ()),
  ("panel", "gap", 2em, ()),
  ("banner", "height", 4in, ()), ("banner", "fill", mag, ("fill",)),
  ("banner", "body-fill", mag, ("text",)), ("banner", "inset", 40pt, ()),
  ("banner", "align", bottom, ()), ("banner", "below", 40pt, ()),
  ("safety-message", "symbol", none, ()), ("safety-message", "size", 14pt, ()),
  ("safety-message", "color", mag, ("fill", "stroke")), ("safety-message", "fill", mag, ("fill",)),
  ("safety-message", "stroke", 2pt + mag, ("stroke",)), ("safety-message", "inset", 2pt, ()),
  ("safety-message", "label-fill", mag, ("text", "fill")),
  ("safety-message", "label-size", 14pt, ()), ("safety-message", "label-weight", 400, ()),
  ("safety-message", "label-style", "italic", ()),
  ("safety-message", "label-tracking", 0pt, ()), ("safety-message", "label-inset", 2pt, ()),
  ("unit", "fill", mag, ("fill",)), ("unit", "stroke", (left: 1pt + mag), ("stroke",)),
  ("unit", "inset", 2pt, ()), ("unit", "size", 14pt, ()),
  ("unit", "color", mag, ("text", "fill", "stroke")), ("unit", "lead-weight", 400, ()),
  ("unit", "gap", 2em, ()),
  ("code", "fill", mag, ("fill",)), ("code", "stroke", 1pt + mag, ("stroke",)),
  ("code", "inset", 2pt, ()), ("code", "radius", 5pt, ()),
  ("item", "weight", 400, ()), ("item", "body-indent", 20pt, ()), ("item", "below", 20pt, ()),
  ("item", "gap", 2em, ()),
  ("steps", "weight", 400, ()), ("steps", "body-indent", 20pt, ()), ("steps", "spacing", 20pt, ()),
  ("steps", "gap", 2em, ()),
  ("addendum", "stroke", (left: 2pt + mag), ("stroke",)), ("addendum", "inset", (left: 2em), ()),
  ("addendum", "body-fill", mag, ("text",)), ("addendum", "gap", 2em, ()),
  ("flow", "stroke", 1pt + mag, ("stroke",)), ("flow", "inset", 2pt, ()),
  ("flow", "radius", 5pt, ()), ("flow", "size", 14pt, ()), ("flow", "arrow-fill", mag, ("text",)),
  ("chip", "fill", mag, ("fill",)), ("chip", "stroke", 1pt + mag, ("stroke",)),
  ("chip", "inset", 6pt, ()), ("chip", "radius", 5pt, ()), ("chip", "size", 14pt, ()),
  ("chip", "weight", 400, ()), ("chip", "color", mag, ("text", "fill", "stroke")),
  ("chip-unboxed", "size", 14pt, ()), ("chip-unboxed", "weight", 400, ()),
  ("chip-unboxed", "color", mag, ("text", "fill")),
  ("decision", "size", 14pt, ()), ("decision", "weight", 400, ()),
  ("decision", "badge-inset", 6pt, ()), ("decision", "note-fill", mag, ("text",)),
  ("decision", "below", 20pt, ()), ("decision", "gap", 2em, ()),
  ("colophon", "size", 14pt, ()), ("colophon", "fill", mag, ("text",)),
  ("colophon", "style", "normal", ()),
  ("colophon", "rule-stroke", 1pt + mag, ("stroke",)), ("colophon", "gap", 2em, ()),
  ("src", "size", 14pt, ()), ("src", "fill", mag, ("text",)),
  ("footer", "size", 14pt, ()), ("footer", "fill", mag, ("text",)), ("footer", "gutter", 5in, ()),
  ("writein", "label-size", 14pt, ()), ("writein", "label-fill", mag, ("text",)),
  ("writein", "stroke", 1pt + mag, ("stroke",)),
  ("checkbox", "stroke", 1pt + mag, ("stroke",)),
  ("link-note", "fill", mag, ("text", "stroke")), ("link-note", "stroke", 1pt + mag, ("stroke",)),
  ("link-note", "offset", 4pt, ()), ("link-note", "note", false, ()),
  ("heading-band", "fill", mag, ("fill",)), ("heading-band", "body-fill", mag, ("text",)),
  ("heading-band", "inset", 2pt, ()), ("heading-band", "radius", 5pt, ()),
  ("heading-band", "size", 14pt, ()), ("heading-band", "weight", 400, ()),
  ("heading-band", "tracking", 0pt, ()), ("heading-band", "caps", false, ()),
  ("heading-label", "fill", mag, ("text",)), ("heading-label", "size", 14pt, ()),
  ("heading-label", "weight", 400, ()), ("heading-label", "tracking", 0pt, ()),
  ("heading-label", "rule-stroke", 1pt + mag, ("stroke",)), ("heading-label", "caps", false, ()),
  ("sheet", "stroke", 1pt + mag, ("stroke",)), ("sheet", "inset", 2pt, ()),
  ("sheet", "head-fill", mag, ("fill",)), ("sheet", "stripe-fill", mag, ("fill",)),
  ("sheet", "head-weight", 400, ()), ("sheet", "blank-height", 16mm, ()),
  ("sheet", "blank-stroke", 1pt + mag, ("stroke",)), ("sheet-paragraphs", "gap", 2em, ()),
  ("callout", "label-weight", 400, ()), ("callout", "label-tracking", 0pt, ()),
  ("panel", "label-weight", 400, ()), ("panel", "label-tracking", 0pt, ()),
  ("unit", "label-weight", 400, ()), ("unit", "label-tracking", 0pt, ()),
  ("addendum", "label-weight", 400, ()), ("addendum", "label-tracking", 0pt, ()),
  ("decision", "number-fill", mag, ("text",)), ("decision", "badge-radius", 0pt, ()),
  ("decision", "gutter", 20pt, ()), ("tick", "weight", 400, ()),
  ("signature", "gap", 2em, ()), ("signature-ink", "stroke", 1pt + mag, ("stroke",)),
  ("signature-ink", "height", 1in, ()), ("signature-ink", "caption-gap", 12pt, ()),
  ("signature-ink", "date-width", 2in, ()), ("signature-ink", "gutter", 1in, ()),
  ("signature-below", "date-width", 2in, ()), ("signature-below", "date-height", 20mm, ()),
  ("entry", "gap", 2em, ()), ("entry", "above", 3em, ()), ("entry", "weight", 400, ()),
  ("entry", "dates-fill", mag, ("text",)),
  ("re", "label-weight", 400, ()), ("re", "separator", [, ], ()), ("re", "above", 3em, ()),
  ("re", "below", 3em, ()),
  ("enclosures", "label-weight", 400, ()), ("enclosures", "inset", 20pt, ()),
  ("enclosures", "above", 4em, ()),
  ("continued", "gutter", 3in, ()), ("continued", "size", 14pt, ()),
  ("continued", "fill", mag, ("text",)),
  // Last, as a letterhead numbers the pages after it, continued()'s among them.
  ("letterhead", "face", face-mono, ()), ("letterhead", "size", 20pt, ()),
  ("letterhead", "weight", 400, ()), ("letterhead", "fill", mag, ("text",)),
  ("letterhead", "contact-size", 14pt, ()), ("letterhead", "contact-fill", mag, ("text",)),
  ("letterhead", "dot-fill", mag, ("text",)),
  ("letterhead", "rule-stroke", 1pt + mag, ("stroke",)), ("letterhead", "gap", 20pt, ()),
  ("letterhead", "below", 40pt, ()),
)
// A page of one part, given its arguments, its record beside it: the footer in the page's footer,
// and every page numbered 1 of 1, its footnotes from 1, so two pages differ only where the part
// does. `within` is what the part is set in, a section of its own where a page needs one.
#let drawn(part, a, record, within: it => it) = page(height: auto,
  footer: if part == "footer" { parts.at("footer")(a) },
  [#counter(page).update(1)#counter(footnote).update(0)#context [#metadata(
    (page: here().page()) + record)<part-value>]#if part != "footer" {
    within(parts.at(part)(a)) }])

#show: base.with(title: [Part values], author: "press", calibration: given)
#page(height: auto, sources(("k", [A source], "https://example.org")))
#if sys.inputs.at("calibration", default: "own") == "own" {
  for (part, arg, value, where) in cases {
    let record = (kind: "case", part: part, arg: arg, where: where, colour: hex(mag))
    drawn(part, (:), record + (variant: "default"))
    drawn(part, ((arg): value), record + (variant: "given"))
    // A line given as none, or by its sides with none of them, is not drawn.
    if arg.ends-with("stroke") {
      drawn(part, ((arg): none), record + (variant: "none"))
      drawn(part, ((arg): (:)), record + (variant: "no side"))
    }
  }
}
// press's colours as the calibration sets them, where it changes them, and none of the colour it
// was given; a colour of the document's own as it gave it. (part, its arguments, where, colour)
#let own-ink = rgb("#999999")
#let own-tint = rgb("#eeeeee")
#for (part, a, where, colour) in (
  ("colophon", (fill: warn), "text", warn),
  ("footer", (fill: warn), "text", warn),
  ("title-block", (meta-fill: warn), "text", warn),
  ("running-head", (fill: warn), "text", warn),
  ("running-head", (meta-fill: warn), "text", warn),
  ("link-note", (fill: warn), "text", warn),
  ("link-note", (fill: warn), "stroke", warn),
  ("heading-band", (fill: warn), "fill", warn),
  ("heading-label", (fill: warn), "text", warn),
  ("banner", (fill: warn), "fill", warn),
  ("code", (fill: slate-tint), "fill", slate-tint),
  ("sheet", (head-fill: warn-tint), "fill", warn-tint),
  ("sheet", (stripe-fill: ok-tint), "fill", ok-tint),
  ("panel", (fill: ok-tint), "fill", ok-tint),
  ("panel", (stroke: 0.6pt + warn), "stroke", warn),
  ("safety-message", (color: ok-tint), "fill", ok-tint),
  ("safety-message", (fill: ok-tint), "fill", ok-tint),
  ("safety-message", (stroke: 2pt), "stroke", safety-orange),
  ("title-block", (rule-stroke: 1pt), "stroke", slate),
  ("running-head", (rule-stroke: 1pt), "stroke", slate),
  ("callout", (stroke: (left: 1pt)), "stroke", slate),
  ("heading-label", (rule-stroke: 1pt), "stroke", rule-hair),
  ("sheet", (stroke: 1pt), "stroke", rule-hair),
  ("sheet", (blank-stroke: 1pt), "stroke", rule-hair),
  ("letterhead", (contact-fill: warn), "text", warn),
  ("letterhead", (rule-stroke: 1pt), "stroke", rule-mid),
  ("signature-ink", (stroke: 1pt), "stroke", ink),
  ("signature-ink", (stroke: 1pt + warn), "stroke", warn),
  ("entry", (dates-fill: warn), "text", warn),
  ("continued", (fill: warn), "text", warn),
  ("colophon", (fill: own-ink), "text", own-ink),
  ("code", (fill: own-tint), "fill", own-tint),
  ("panel", (stroke: 0.6pt + own-ink), "stroke", own-ink),
  ("heading-band", (fill: own-ink), "fill", own-ink),
  ("sheet", (stripe-fill: own-tint), "fill", own-tint),
) {
  let shown = _cal-in(c, colour)
  drawn(part, a, (kind: "colour", part: part, arg: a.keys().first(), where: where,
    colour: hex(shown), was: if shown != colour { hex(colour) }))
}
// A heading part in a section in a state's colour: where its `fill` is auto, drawn in it as the
// calibration sets it, and the state's shape drawn in the colour the part sets its text in.
// (part, its arguments, where, colour)
#for (part, a, where, colour) in (
  ("heading-band", (fill: auto), "fill", warn),
  ("heading-label", (fill: auto), "text", warn),
  ("heading-band", (body-fill: mag), "fill", mag),
  ("heading-label", (fill: mag), "fill", mag),
) {
  let shown = _cal-in(c, colour)
  let (arg, value) = a.pairs().first()
  drawn(part, a, within: section.with(color: warn), (kind: "colour", part: part,
    name: part + "(" + arg + ": " + repr(value) + ") in section(color: warn)", where: where,
    colour: hex(shown), was: if shown != colour { hex(colour) }))
}
// A line thinner than the calibration's floor, drawn at it: (part, its arguments, its colour)
#for (part, a, colour) in (
  ("panel", (stroke: 0.1pt + rule-mid), "rule-mid"),
  ("colophon", (rule-stroke: 0.1pt + rule-hair), "rule-hair"),
  ("safety-message", (stroke: 0.1pt), "rule-mid"),
  ("writein", (stroke: 0.1pt + ink), "ink"),
  ("signature-ink", (stroke: 0.1pt), "ink"),
  ("letterhead", (rule-stroke: 0.1pt), "rule-mid"),
  ("running-head", (rule-stroke: 0.1pt), "slate"),
  ("heading-label", (rule-stroke: 0.1pt + rule-hair), "rule-hair"),
  ("sheet", (stroke: 0.1pt + rule-hair), "rule-hair"),
  ("sheet", (blank-stroke: 0.1pt + rule-hair), "rule-hair"),
  // Its address not footnoted: the footnote's rule is typst's, drawn to black's floor, not slate's.
  ("link-note", (stroke: 0.1pt, note: false), "slate"),
  ("code", (stroke: (paint: rule-mid, thickness: 0.1pt, dash: "dashed")), "rule-mid"),
) {
  drawn(part, a, (kind: "width", part: part, arg: a.keys().first(),
    floor: c.rule.at(colour) / 1pt))
}
// A value given two ways, which the part draws the same: (part, one way, the other)
#for (part, one, other) in (
  // An axis given sets both its sides, and a side the dictionary leaves out keeps press's, not
  // typst's own.
  ("sheet", (inset: (x: 2pt)), (inset: (left: 2pt, right: 2pt, top: 4pt, bottom: 4pt))),
) {
  let name(a) = part + "(" + a.pairs().map(((k, v)) => k + ": " + repr(v)).join(", ") + ")"
  for (variant, a) in (("one", one), ("other", other)) {
    drawn(part, a, (kind: "same", part: part, pair: name(one) + " and " + name(other),
      variant: variant))
  }
}
// A link under a template that installs link-note, drawn by the template's rule alone and by a
// rule of the document's own as well: the document's draws it, and the template's, meeting it
// again, leaves it as it is, so the two pages are the same.
#for (variant, made) in (("template", link("https://example.org/a")[A link]),
  ("document", parts.at("link-note")((:)))) {
  page(height: auto, [#counter(page).update(1)#counter(footnote).update(0)#context [#metadata(
    (page: here().page(), kind: "once", part: "link-note", variant: variant))<part-value>]#made])
}
// A fill of the document's own, on which each glyph a part sets reads 4.5:1: press's inks, a
// tone's label and code typst highlights. A fill no ink reaches 4.5:1 on, navy, is drawn too.
#let grey = luma(200)
#let inks = [#text(fill: ink-faint)[faint] #text(fill: ink-soft)[soft] #text(fill: steel)[steel]
  #text(fill: ok)[ok] #text(fill: warn)[warn]
  #raw("let s = \"a string\"; // a comment", lang: "rust")]
#for (part, made) in (
  ("callout", callout(fill: grey, tone: "ok", label: [Label], inks)),
  ("panel", panel(fill: grey, label: [Label], inks)),
  ("banner", banner(fill: grey, body-fill: ink, inks)),
  ("unit", unit([Label], "warn", [Lead], inks, fill: grey)),
  // Its panel is not its fill, so its word is one that black sets, which reads on both.
  ("safety-message", safety-message("warning", fill: grey, inks)),
  ("chip", chip([Label], "warn", fill: grey)),
  ("decision", decision(1, [Question], [Note], color: grey, number-fill: ink-faint)),
  ("code", code-with(fill: grey)),
  ("heading-band", {
    show heading.where(level: 1): heading-band.with(fill: grey, body-fill: ink, caps: false)
    heading(inks)
  }),
  ("sheet", sheet((1fr,), ([Head #text(fill: ink-faint)[faint]],), inks, head-fill: grey,
    stripe-fill: grey)),
) {
  page(height: auto, [#context [#metadata((page: here().page(), kind: "on-fill", part: part,
    fill: hex(grey)))<part-value>]#made])
}
#page(height: auto, [#callout(fill: navy)[Body] #code-with(fill: none)
  #callout(fill: gradient.linear(ok-tint, warn-tint))[Body]])
// A sheet's blank row is blank-height tall, whatever a cell's padding: compiling asserts it.
#page(height: auto, context for a in ((:), (inset: (y: 2pt)), (blank-height: 12mm, inset: 1pt)) {
  let tall(blank) = measure(block(width: 300pt, parts.at("sheet")(a + (blank: blank)))).height
  let (got, want) = (tall(1) - tall(0), a.at("blank-height", default: 8mm))
  assert(calc.abs(got.pt() - want.pt()) < 0.01, message: "sheet(blank: 1, " + repr(a)
    + ") adds a row " + repr(got) + " tall, not its blank-height, " + repr(want))
})
