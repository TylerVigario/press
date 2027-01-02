// press's parts: the pieces a page is made of, each one thing, which documents and templates
// compose.

#import "tokens.typ": *

// A part takes each value it draws with as an argument, press's value its default, as checkbox()
// does, so a document changes one with `callout.with(stroke: (start: 2pt))` and no rule of typst's
// needs to reach inside it. Each is named for the typst parameter it sets, `fill`, `stroke`,
// `inset`, `radius`, `size`, `weight`, `tracking` or `style`, and `color` for the part's accent.
// `gap` is the space between its pieces, part-gap, which typst sets as a paragraph's spacing or a
// block's, and `gutter` the space between its two sides, sides-gap, as sheet(gutter:) is between
// its columns. Where a part draws several pieces, the piece's name goes first, `label-size`, as
// typst's own `body-indent`. In a part drawn as a box, `fill` is the box's and its text's colour a
// piece's, `body-fill`; in a part that is only text, `fill` is the text's, as `text(fill:)` is.
// `auto` follows the part's tone or its `color`, and a `face` of auto is the text's around it. A
// part whose text is the body's, as callout()'s is, sets it at 1em, so it is the size of the text
// it is among, in a document's own size and inside another part alike; what is smaller than the
// body, a label or a table, is a step of `sz`, which a smaller body leaves as it is. A fill is
// drawn through _cal and what the part sets on it through _on-tint, and a stroke through _stroked,
// where one given a width alone takes the colour the part draws that line in: so a calibration
// reaches each of press's colours a document passes, and a colour of its own is drawn as it gives
// it. A stroke or an inset given by its sides goes through _sided, so it takes `start` and `end`
// as well as typst's own.

// The direction the text here is read in, as typst takes it: the document's `text(dir:)`, or else
// its language's, one of these right to left. Called in context. `direction.sh` fails where typst
// reads a language the other way.
#let _rtl = ("ar", "dv", "fa", "he", "ks", "pa", "ps", "sd", "ug", "ur", "yi")
#let _dir() = if text.dir != auto { text.dir } else if text.lang in _rtl { rtl } else { ltr }

// The sides typst's strokes and insets are given by, in a dictionary.
#let _side-names = ("left", "top", "right", "bottom", "x", "y", "rest")

// Sides as typst takes them, from a dictionary that may name two for the line and not for the
// paper: `start`, where the language here starts its lines, the left in English and the right in
// Hebrew, and `end`, where it ends them. typst's own strokes and insets take only the paper's
// (typst/typst#2997). Anything else is given back as it is. Called in context.
#let _sided(given) = {
  if type(given) != dictionary or not ("start" in given or "end" in given) { return given }
  assert("left" not in given and "right" not in given, message: "sides are named for the line, "
    + "start and end, or for the paper, left and right, not both; got " + repr(given))
  let (start, end) = if _dir() == rtl { ("right", "left") } else { ("left", "right") }
  given.pairs().map(((side, v)) => ((start: start, end: end).at(side, default: side), v)).to-dict()
}

// `caps` is opt-out because upper() CORRUPTS case-carrying strings, and silently:
// "pH" becomes "PH", "iOS" becomes "IOS", and "µS" becomes "ΜS" — micro-sign
// turned into capital Mu, a different character entirely. Pass `caps: false`
// whenever the case of the label means something.
#let eyebrow(body, color: slate, caps: true, size: sz.fine, weight: 700, tracking: 1.2pt) = text(
  size: size, weight: weight, tracking: tracking, fill: color,
  if caps { upper(body) } else { body },
)

// A section whose headings show its state: inside it, heading-band and heading-label, a template's
// `=` band and `==` label, take `color`, any colour, where their `fill` is auto, and every other
// heading stays slate. Where it is ok, warn or bad, they draw that state's shape too, as a chip
// does, so the state reads on a grey printout. Wrap the one heading or the whole section. A label
// on the heading, `<depth>` among them, stays where it is; a section inside another takes its own
// colour; `#show: section.with(color: steel)` colours a whole document's.
//
//   #section(color: bad)[= Red-flag signs]
#let _section-colors = state("press-section-colors", ())
#let section(body, color: slate) = {
  _section-colors.update(s => s + (color,))
  body
  _section-colors.update(s => s.slice(0, -1))
}
// The colour of a heading where it stands, which a template's heading rules read in context.
#let _section-color() = _section-colors.get().at(-1, default: slate)

// What a part that takes any number of arguments, `..`, was given by position: its content. An
// argument given by name that the part does not take stops the build, naming it, where `..` would
// take it and the part print nothing of it: letterhead(contact: …) leaving out the contact line,
// or one of the part's own arguments misspelled changing nothing.
#let _positional(part, args) = {
  let named = args.named().keys()
  assert(named.len() == 0, message: part + "() takes no argument named "
    + named.map(repr).join(", ", last: " or "))
  args.pos()
}

// A part's own words, as a document passes them in `words`: every key the part prints must be
// there, so a misspelt or missing one is a compile error naming it, not English left behind.
#let _words(part, words, ..keys) = {
  let keys = keys.pos()
  for k in keys {
    assert(type(words) == dictionary and k in words,
      message: part + "(words:) takes " + keys.map(k => k + ":").join(", ") + "; " + k + ": is missing")
  }
  words
}

// A part's body, its paragraphs and lists spaced as the document spaces them: `spacing` is the
// document's paragraph spacing, read before the part sets its own. The part's own gap, `gap`,
// stays around the body, so a body of one paragraph sits as it did, and the part's other pieces
// with it. The body is as wide as the part: typst aligns a thing within the block it is in, so a
// flow in a body only as wide as its widest line would centre on that line, not on the part.
//
// A mark says where the body starts under the part's label. typst leaves it there where all of the
// body goes on to the next page, and a group of units() at its top reads from it what that page had
// left.
#let _body(spacing, gap, body) = {
  place(left, dy: gap, [#metadata(none)<press-body>])
  block(width: 100%, spacing: gap, {
    set par(spacing: spacing)
    [#metadata(none)<press-first>]
    body
  })
}

// unsourced()'s marks in content, wherever in it they are, without the words they mark: what a
// title or a name counts where neither prints.
#let _marks(it) = {
  if type(it) == array { it.map(_marks).flatten() } else if type(it) != content { () }
  else if it.at("label", default: none) == <press-mark> { (it,) }
  else { it.fields().values().map(_marks).flatten() }
}

// What a part prints again: a title in each page's footer, a letter's date in its page-two
// header. The audit counts no item in it, since each is counted where it first prints.
#let _again(it) = if type(it) == content [#context it<press-again>] else { it }

// The words of content, as a document's metadata takes them: a name marked with unsourced()
// gives its name, and its mark nothing.
#let _plain(it) = {
  if type(it) == str { it } else if type(it) != content { str(it) }
  else if it.has("text") { it.text }
  else if it.has("children") { it.children.map(_plain).join() }
  else if it.has("body") { _plain(it.body) }
  else if it.has("child") { _plain(it.child) }
  else if it == [ ] { " " } else { "" }
}

// Whether a title, or a heading's number, is not there.
#let _left-out(it) = it in (none, [], [ ], "")

// What holds a row of things to the direction the text here is read in, set between one and the
// next. typst orders a line by its letters, so two English names in Hebrew text run left to right,
// and an arrow from the first to the second would point back at the first. It is a mark that
// prints nothing, and only where a line needs it: in every row read right to left, and in one
// read left to right where a thing in it has letters read the other way. Called in context.
#let _hold(..row) = if _dir() == rtl { sym.rlm } else if row.pos().any(it => {
  _plain(it).contains(regex("[\\p{Hebrew}\\p{Arabic}\\p{Syriac}\\p{Thaana}\\p{Nko}]"))
}) { sym.lrm }

// A dot, a dash or an arrow between the things in a row, a space on each side of it, the row held
// to its direction as _hold holds it. Called in context.
#let _between(sep, ..row) = [ #_hold(..row)#sep ]

// A template's author: a string, content such as a name marked with unsourced(), or a list of
// either. The document's metadata takes text, so `meta` is its words; `start`, placed where the
// template starts, records the author as given, for the parts that print the writer, and counts
// the marks there, once, however many places print the name.
#let _author(author) = {
  let names = if type(author) == array { author } else { (author,) }
  (
    meta: names.map(_plain),
    start: [#metadata(names)<press-author>#_marks(names).join()],
  )
}

// A title marked with unsourced() is counted once, wherever it prints, and where it prints
// nowhere, as a letter's: typst's title() with the document's own title counts it, printing it;
// else the first title-block(); else the footer() on the first page that has one; else the start
// of the document, which every template marks. The others print it again.
#let _titled() = query(title).any(t => t.body == auto or t.body == document.title)

// The start of a template's document, where the title is counted when nothing prints it.
#let _title-start() = context if (not _titled() and query(<press-title-block>).len() == 0
  and query(<press-footer>).len() == 0) {
  _marks(document.title).join()
}

// A calibration as a template takes it, checked, each number it leaves out taken from press's
// own, `calibration` in tokens.typ. An edge's band and a rule's width are absolute lengths; ink
// and fill are contrasts on white, from 1 to 21, 6 for 6:1.
#let _calibration(given) = {
  assert(type(given) == dictionary, message: "calibration takes a dictionary, (edges: (…), "
    + "bleed: …, ink: …, fill: …, rule: (…)); got " + repr(given))
  for key in given.keys() {
    assert(key in calibration, message: "calibration takes " + calibration.keys().join(", ")
      + "; got " + key)
  }
  let readings = (ink: "the lightest text ink that reads", fill: "the palest fill that prints even")
  for (key, what) in readings {
    let v = given.at(key, default: calibration.at(key))
    assert(type(v) in (int, float) and v >= 1 and v <= 21, message: "calibration's " + key
      + " takes " + what + ", as its contrast on white, from 1 to 21, 6 for 6:1; got " + repr(v))
  }
  let rule = given.at("rule", default: (:))
  assert(type(rule) == dictionary, message: "calibration's rule takes a dictionary, (rule-hair: …, "
    + "rule-mid: …, slate: …, ink: …); got " + repr(rule))
  for (name, width) in rule {
    assert(name in calibration.rule,
      message: "calibration's rule takes rule-hair, rule-mid, slate and ink; got " + name)
    assert(type(width) == length and width.em == 0 and width >= 0pt, message: "calibration's rule "
      + "takes for " + name + " an absolute length, the thinnest rule that prints unbroken; got "
      + repr(width))
  }
  let edges = given.at("edges", default: (:))
  assert(type(edges) == dictionary, message: "calibration's edges takes a dictionary, (top: …, "
    + "bottom: …, left: …, right: …); got " + repr(edges))
  for (edge, band) in edges {
    assert(edge in calibration.edges,
      message: "calibration's edges are top, bottom, left and right; got " + edge)
    assert(type(band) == length and band.em == 0 and band >= 0pt, message: "calibration's " + edge
      + " edge takes an absolute length, the band the printer cannot print; got " + repr(band))
  }
  let bleed = given.at("bleed", default: calibration.bleed)
  assert(type(bleed) == length and bleed.em == 0 and bleed >= 0pt, message: "calibration's bleed "
    + "takes an absolute length, how far past the cut the page is printed; got " + repr(bleed))
  (
    edges: calibration.edges + edges,
    bleed: bleed,
    ink: float(given.at("ink", default: calibration.ink)),
    fill: float(given.at("fill", default: calibration.fill)),
    rule: calibration.rule + rule,
  )
}

// A preset with room for a head of one line, running-head() or a letter's continued(): a top margin
// of 0.8in where the preset's own is less, and the head above the body by `ascent` where the preset
// does not say, so the head stays 0.5in from the paper's edge, as every preset keeps its ink.
// `ascent` is given the top margin, or none where the preset does not give it as a plain length.
#let _headed(preset, ascent: top => 9pt) = {
  let m = preset.at("margin", default: auto)
  let given = if type(m) == dictionary { m } else { (rest: m) }
  let top = given.at("top", default: given.at("y", default: given.at("rest", default: auto)))
  let plain = type(top) == length and top.em == 0
  let short = plain and top < 0.8in
  let room = if short { 0.8in } else if plain { top }
  (header-ascent: ascent(room), ..preset, ..if short { (margin: (..given, top: room)) })
}

// A preset set for a calibration: each margin widened by as much as the calibration's band at
// that edge exceeds 0.48in, _band, which every preset's ink, its header and footer included,
// already clears. A header and a footer keep their distance from the body, so each moves with
// its margin and clears the band too. A band no wider than 0.48in changes nothing. The page bleeds
// by the calibration's bleed, unless the preset gives a bleed of its own.
#let _page(preset, given) = {
  let (edges, bleed) = _calibration(given)
  let preset = if bleed > 0pt { (bleed: bleed, ..preset) } else { preset }
  let more = (:)
  for (edge, band) in edges { more.insert(edge, calc.max(0pt, band - _band)) }
  if more.values().all(m => m == 0pt) { return preset }
  let m = preset.at("margin", default: auto)
  let given-as(edge, ..others) = {
    let v = if type(m) == dictionary {
      let found = (edge, ..others.pos(), "rest").filter(k => k in m)
      if found.len() > 0 { m.at(found.first()) } else { auto }
    } else { m }
    assert(type(v) == length, message: "calibration widens a page's margins, so its " + edge
      + " margin must be a length; got " + repr(v))
    v
  }
  // A header's ascent and a footer's descent, typst's 30% of their margin unless given, are
  // fixed at what they were, so a wider margin does not move them further into it.
  let fixed(v, margin) = if type(v) == ratio { v * margin }
    else if type(v) == relative { v.ratio * margin + v.length } else { v }
  let (top, bottom) = (given-as("top", "y"), given-as("bottom", "y"))
  let sides = if type(m) == dictionary and ("inside" in m or "outside" in m) {
    let wider = calc.max(more.left, more.right)
    (inside: given-as("inside", "x") + wider, outside: given-as("outside", "x") + wider)
  } else {
    (left: given-as("left", "x") + more.left, right: given-as("right", "x") + more.right)
  }
  (
    ..preset,
    margin: (top: top + more.top, bottom: bottom + more.bottom, ..sides),
    header-ascent: fixed(preset.at("header-ascent", default: 30%), top),
    footer-descent: fixed(preset.at("footer-descent", default: 30%), bottom),
  )
}

// The calibration's bands, for the audit, in inches, top, bottom, left and right: it fails ink
// nearer an edge than that edge's band. A template places it where it starts.
#let _edges-mark(given) = {
  let edges = _calibration(given).edges
  metadata("press-edges " + ("top", "bottom", "left", "right")
    .map(edge => str(calc.round(edges.at(edge) / 1in, digits: 4))).join(" "))
}

// A colour darkened to the lightest shade whose contrast on white reaches `ratio`, by scaling its
// light, each of its channels in linear light by one factor: the same colour in less light, its
// hue kept, and never outside what a printer's sRGB holds. A colour that reaches `ratio` already
// is returned as it is. It is given in the 8 bits a channel typst writes a colour in, each the
// nearest, so its hue holds, and the factor taken down until the colour the PDF holds reaches
// `ratio` too, where a channel rounded up would leave it short.
#let _darken-to(colour, ratio) = {
  if _contrast(colour) >= ratio { return colour }
  let light = rgb(colour).components(alpha: false).map(c => _linear(c / 100%))
  let y = 0.2126 * light.at(0) + 0.7152 * light.at(1) + 0.0722 * light.at(2)
  let encode(v) = if v <= 0.0031308 { 12.92 * v } else { 1.055 * calc.pow(v, 1 / 2.4) - 0.055 }
  let shade(k) = rgb(..light.map(v => int(calc.round(encode(k * v) * 255))))
  let k = (1.05 / ratio - 0.05) / y
  while _contrast(shade(k)) < ratio { k *= 0.999 }
  shade(k)
}

// press's presets, set for a calibration, by name: each of press's inks darkened to the
// calibration's `ink`, each tint to its `fill`, `rule` the thinnest rule in each rule colour, and
// the page presets, `reading`, `card` and `plain`, their margins widened for its `edges`. press's
// functions take them from the calibration their template was given; a document takes them here
// for what it draws itself:
//
//   #let c = calibrated(calibration)
//   #text(fill: c.ink-faint)[…]  #line(stroke: c.rule.rule-hair + rule-hair)  #set page(..c.card)
#let calibrated(given) = {
  let set-for = _calibration(given)
  let presets = (:)
  for (name, colour) in _inks { presets.insert(name, _darken-to(colour, set-for.ink)) }
  for (name, colour) in _tints { presets.insert(name, _darken-to(colour, set-for.fill)) }
  presets.insert("rule", set-for.rule)
  for (name, preset) in (reading: reading, card: card, plain: plain) {
    presets.insert(name, _page(preset, given))
  }
  presets
}

// The calibration a document's template was given, which press's functions read in context: a
// document has one, so each reads the last.
#let _calibration-state = state("press-calibration", (:))
#let _presets() = calibrated(_calibration-state.final())

// A colour as press's functions draw it: one of press's inks or tints, set for the document's
// calibration, and any other as it is. _cal is called in context; _cal-in takes the presets, as a
// template that holds its calibration does.
#let _cal-in(presets, colour) = {
  for (name, own) in _inks + _tints { if colour == own { return presets.at(name) } }
  colour
}
#let _cal(colour) = _cal-in(_presets(), colour)

// Text in each colour of `pairs`, a list of (colour, colour), set in the colour it is paired with,
// wherever the text is, so a document's own text in one of press's inks, `text(fill: ink-faint)`,
// is set as press's is; so is an equation in such text, which stands in it without being a text
// of its own, and, given `quotes`, a curled quote. A rule that sets a quote typst curls reads its
// context, and typst shapes the text either side of it apart, so the quote loses the kerning beside
// it, wherever it is and whatever its colour (typst/typst#5353). A template sets text on white
// without it, a quote in a darkened ink keeping press's own; a part on a tint sets its text with
// it, where that text must hold 4.5:1. Once typst kerns across such a rule, every quote takes it.
#let _set-inks(pairs, body, quotes: true) = {
  if pairs.len() == 0 { return body }
  let shade(fill) = {
    let found = pairs.find(((from, _)) => fill == from)
    if found == none { fill } else { found.at(1) }
  }
  let in-shade(it) = context {
    let fill = shade(text.fill)
    if fill == text.fill { it } else { text(fill: fill, it) }
  }
  show smartquote: it => if quotes { in-shade(it) } else { it }
  show math.equation: in-shade
  pairs.fold(body, (it, (from, to)) => { show text.where(fill: from): set text(fill: to); it })
}

// Each of press's inks as a part sets it on one of press's tints, a chip's, a callout's, a unit's,
// a code block's or a sheet's: as the calibration sets it, and where that is under 4.5:1 on the
// tint as the calibration sets it, the body floor tokens.typ gives, darkened from press's own, its
// hue kept, until it reaches it. A calibration that darkens a tint so darkens what is set on it,
// and there alone: the same ink on white stays as the calibration sets it. Given as _set-inks's
// pairs, press's own colour and the calibration's each paired with the colour on the tint, and
// press's own with the calibration's where that already reaches it, so a curled quote, which a
// template leaves in press's own ink on white, takes the calibration's on a tint. An ink of 5.30:1,
// press's before it recorded a printer, leaves ok and warn under it on bad-tint, 4.48:1 and 4.39:1,
// a document's own text in them in a bad chip or callout; a tone's own colour on its tint needs
// none. _on gives one colour as the pairs set it, for what a part draws on the tint that is not
// text. A part a document gives a fill of its own holds its text to 4.5:1 on that fill as on
// press's tints. _tint-floor is that floor, or none where there is none to hold: no fill, one that
// is not a colour, or one so dark that black reads under 4.5:1 on it, where the colour of the text
// on it is the document's.
#let _tint-floor(presets, tint) = {
  if type(tint) != color { return none }
  let floor = 4.5 * _contrast(_cal-in(presets, tint))
  if floor > 21 { none } else { floor }
}
#let _on-tint-in(presets, tint) = {
  let floor = _tint-floor(presets, tint)
  if floor == none { return () }
  let pairs = ()
  for (name, own) in _inks {
    let given = presets.at(name)
    if _contrast(given) < floor {
      let on = _darken-to(own, floor)
      pairs.push((own, on))
      if given != own { pairs.push((given, on)) }
    } else if given != own { pairs.push((own, given)) }
  }
  pairs
}
#let _on(pairs, colour) = {
  let found = pairs.find(((from, _)) => from == colour)
  if found == none { colour } else { found.at(1) }
}

// Code typst highlights in its own theme, a raw that sets no `theme:`, is set in typst's colours,
// none of them press's inks, so neither the calibration nor _on-tint-in reaches them. _theirs is
// each colour that theme sets text in, as typst gives it; .github/highlight.sh fails
// on a typst whose theme sets one it does not hold. _floored sets each of them whose contrast on
// white is under `floor` darkened to it, its hue kept, as the calibration darkens press's inks. A
// template holds all it sets to the calibration's ink, and a part on one of press's tints what it
// sets there to the darker of that and 4.5:1 on the tint, its rule given each line of the code,
// `lines: true`, so it is set inside the template's and wins. A raw given a theme of the
// document's own keeps its colours, as a document's own text keeps any colour but press's.
#let _theirs = ("#74747c", "#1d6c76", "#6b6b6f", "#198810", "#8b41b1", "#d73948", "#b60157",
  "#4b69c6", "#16718d", "#301414").map(rgb)
#let _floored(floor, body, lines: false) = {
  let pairs = _theirs.filter(c => _contrast(c) < floor).map(c => (c, _darken-to(c, floor)))
  if pairs.len() == 0 { return body }
  let held(it) = pairs.fold(it, (it, (from, to)) => {
    show text.where(fill: from): set text(fill: to)
    it
  })
  show raw: it => if it.theme != auto { it } else if lines { show raw.line: held; it } else {
    held(it)
  }
  body
}

// What a part sets on one of press's tints: press's inks as _on-tint-in pairs them, and code typst
// highlights as _floored holds it there. Called in context, for the calibration's ink.
#let _on-tint(presets, tint, body) = {
  let floor = _tint-floor(presets, tint)
  if floor == none { return body }
  _set-inks(_on-tint-in(presets, tint), _floored(
    calc.max(_calibration(_calibration-state.final()).ink, floor), body, lines: true))
}

// A stroke of `width` in `colour`, as press's functions draw it: the colour set as _cal sets it,
// at least as wide as the calibration's thinnest rule in the darkest of press's rule colours no
// darker than it, or in rule-hair where it is paler than all of them. _stroke is called in
// context, and _stroke-in takes the presets, as _cal-in does.
#let _stroke-in(presets, width, colour) = {
  let colour = _cal-in(presets, colour)
  let under = _rules.pairs().filter(((_, c)) => _contrast(c) <= _contrast(colour))
    .sorted(key: ((_, c)) => _contrast(c))
  let floor = presets.rule.at(if under.len() > 0 { under.last().at(0) } else { "rule-hair" })
  calc.max(width, floor) + colour
}
#let _stroke(width, colour) = _stroke-in(_presets(), width, colour)

// A stroke a document gave a part, drawn as _stroke-in draws press's: one given a width alone, or
// with no paint, in `colour`, the colour the part draws that line in; its paint set as _cal-in sets
// it, and where its paint is a colour, no thinner than _stroke-in's floor for it. Its dash, cap and
// join are kept. A dictionary of sides, as _sided takes them, is drawn side by side, a
// dictionary of a stroke's own fields as that stroke, and none draws none. Called in context, as
// _stroke is.
#let _stroked-in(presets, given, colour) = {
  if given in (none, (:)) { return none }
  let given = _sided(given)
  if type(given) == dictionary and given.keys().any(k => k in _side-names) {
    return given.pairs().map(((side, s)) => (side, _stroked-in(presets, s, colour))).to-dict()
  }
  let s = stroke(given)
  let paint = if s.paint == auto { colour } else { s.paint }
  let thickness = (if s.thickness == auto { 1pt } else { s.thickness }).to-absolute()
  if type(paint) == color {
    let drawn = _stroke-in(presets, thickness, paint)
    (paint, thickness) = (drawn.paint, drawn.thickness)
  }
  stroke(paint: paint, thickness: thickness, cap: s.cap, join: s.join, dash: s.dash,
    miter-limit: s.miter-limit)
}
#let _stroked(given, colour) = _stroked-in(_presets(), given, colour)

// The rule a part draws across itself, in a stroke a document may give it, as _stroked draws it, or
// none where that is no stroke, which typst's line() does not take. A part leaves out with its rule
// the room it sets the rule in.
#let _rule(given, colour) = if given not in (none, (:)) {
  context line(length: 100%, stroke: _stroked(given, colour))
}

// A template's calibration, applied to all it sets: its bands recorded for the audit, the
// calibration for press's functions, and each of press's inks it darkens set in that ink as the
// calibration darkens it. An ink is set where its text is, so a document's own text in one of
// press's inks, `text(fill: ink-faint)`, is darkened with press's, and an equation in it; a curled
// quote in it keeps press's own ink, and its kerning, as _set-inks says. Code typst highlights is
// held to the calibration's ink, as _floored holds it.
#let _calibrate(given, body) = {
  let presets = calibrated(given)
  let changed = _inks.pairs().filter(((name, own)) => presets.at(name) != own)
  [#_edges-mark(given)#_calibration-state.update(_calibration(given))]
  // typst's own footnote rule, black and 0.5pt, drawn as press draws a rule in that colour.
  set footnote.entry(separator: line(length: 30% + 0pt, stroke: _stroke-in(presets, 0.5pt, black)))
  _set-inks(changed.map(((name, own)) => (own, presets.at(name))),
    _floored(_calibration(given).ink, body), quotes: false)
}

// A template's rule for each paragraph: the one signature() keeps on its page is set in a block
// that sticks to the signature, so no page break comes between them. typst sticks a block only to
// the one after it (typst/typst#5259), so the paragraph is kept whole.
#let _signed(it) = context {
  if query(<press-signature>).any(m => m.value == it.location()) { block(sticky: true, it) }
  else { it }
}

// A title and a note on one line, the title where the line starts and the note where it ends,
// `gutter` apart.
// A title that fits on one line keeps it, and the note wraps beside it. Beside a title too long for
// one line, the note keeps its one line where it fits in half the line, and else the two share the
// line in halves.
#let _sides(title, note, gutter) = layout(region => {
  let half = (region.width - gutter) / 2
  grid(
    columns: if measure(title).width + gutter < region.width { (auto, 1fr) }
      else if measure(note).width <= half { (1fr, auto) } else { (1fr, 1fr) },
    column-gutter: gutter,
    align: (start + bottom, end + bottom),
    title, note,
  )
})

// A document's title block: its title where the line starts, `meta` where it ends, the left and the
// right in English and the other way about in Hebrew, and a rule beneath. The title is the one the
// document names itself with, set document(title:) or a template's title, so it is named once, as
// footer() names it. It is in the face of the text around it, or in `face`: a display face. A title
// that fits on one line keeps it, and `meta` wraps beside it. Beside a title too long for one line,
// `meta` keeps its one line where it fits in half the line, and else the two share the line in
// halves.
//
//   #title-block(meta: [Site A · October 2026])
#let title-block(meta: none, color: slate, face: auto, size: sz.title, weight: 700, fill: ink,
  meta-size: sz.fine, meta-fill: ink-soft, rule-stroke: 2pt, gap: part-gap,
  gutter: sides-gap) = context block(width: 100%, {
  // Its rule sits under the title by the part's own gap, whatever a template sets between
  // paragraphs.
  set par(spacing: gap)
  // Tells footer(), the title blocks after it and the document's start that this one counts the
  // title.
  [#metadata(none)<press-title-block>]
  let first = not _titled() and query(selector(<press-title-block>).before(here())).len() == 0
  let named = if first { document.title } else { _again(document.title) }
  let title = text.with(..if face != auto { (font: face) }, size: size, weight: weight)
  _sides(title(fill: fill, named),
    text(size: meta-size, fill: meta-fill, meta), gutter)
  // The rule clears the title's descenders: it sits as far under the face's descender line as the
  // gap alone would put it under the baseline, and what follows moves down with it.
  let rule = _rule(rule-stroke, color)
  if rule != none {
    let depth = measure(title(top-edge: "baseline", bottom-edge: "descender")[g]).height
    v(-3pt + depth)
    rule
  }
})

#let tones = (
  note: (slate, slate-tint), ok: (ok, ok-tint),
  warn: (warn, warn-tint), bad: (bad, bad-tint),
)

// The shape each tone draws beside a state, so the state reads without its colour: every
// template's `shapes`, which a document changes for its own pages. Printed in grey, ok and warn
// come out nearly the same, about 96 and 102 of 255 in Rec. 601 luma, and on paper colour alone
// carries nothing that a monochrome printer or a reader's eyes may lose. Each shape means to a
// reader of safety signs what its state means. The EU's signs at work, 92/58/EEC, give the green
// sign, "No danger", a square, a warning a triangle, and red "Stop, shutdown"; on a US road the
// octagon is STOP and nothing else, MUTCD's 11th edition, 2A.05. There a circle is a prohibition
// or an order, and a diamond a hazardous chemical's pictogram, so no state draws either unless a
// document gives it. note, no state, draws none.
#let shapes = (note: none, ok: "square", warn: "triangle", bad: "octagon")
#let _shape-names = ("circle", "triangle", "square", "diamond", "octagon")
#let _shape-list = "\"circle\", \"triangle\", \"square\", \"diamond\", \"octagon\" or none"

// A template's `shapes`, checked, each tone it leaves out taken from press's.
#let _shapes(given) = {
  assert(type(given) == dictionary, message: "shapes takes a dictionary from a tone to its "
    + "shape, (ok: \"square\"); got " + repr(given))
  for (tone, shape) in given {
    assert(tone in tones, message: "shapes takes note, ok, warn and bad; got " + tone)
    assert(shape == none or shape in _shape-names,
      message: "shapes' " + tone + " takes " + _shape-list + "; got " + repr(shape))
  }
  shapes + given
}
#let _shapes-state = state("press-shapes", (:))
// The shape a tone draws where it stands, the template's, in context.
#let _tone-shape(tone) = _shapes(_shapes-state.final()).at(tone)

// The shape a template's headings draw where the section's colour is a state's, ok, warn or bad,
// and none for any other: slate is every heading's colour, so a shape for note would mark them all.
#let _section-shape() = {
  let c = _section-color()
  let tone = tones.keys().find(t => t != "note" and tones.at(t).at(0) == c)
  if tone == none { none } else { _tone-shape(tone) }
}

// A shape filled with `color`, about as tall as a capital, centred on the capitals of the text it
// sits in, as checkbox() centres on the lowercase. Each is drawn to look the same size as the
// others, so a square is a little smaller than a circle, an octagon between them, and a triangle a
// little wider.
#let _shape(name, color) = context {
  let color = _cal(color)
  let cap = measure(text(top-edge: "cap-height", bottom-edge: "baseline")[X]).height
  let s = 0.85 * cap
  // An octagon `w` across its flats, each corner cut `c` along both sides.
  let w = 0.97 * s
  let c = w / (2 + calc.sqrt(2))
  let drawn = if name == "circle" { circle(radius: s / 2, fill: color) }
    else if name == "square" { square(size: 0.88 * s, fill: color) }
    else if name == "triangle" { polygon(fill: color, (0pt, s), (0.6 * s, 0pt), (1.2 * s, s)) }
    else if name == "octagon" { polygon(fill: color, (c, 0pt), (w - c, 0pt), (w, c), (w, w - c),
      (w - c, w), (c, w), (0pt, w - c), (0pt, c)) }
    else { polygon(fill: color, (0.6 * s, 0pt), (1.2 * s, 0.6 * s), (0.6 * s, 1.2 * s), (0pt, 0.6 * s)) }
  let h = measure(drawn).height
  box(baseline: h / 2 - cap / 2, drawn)
}

// A state's shape and a space, set before a part's label in the tone's colour: the shape the
// template gives the tone where `shape` is auto, another by name, or nothing where it is none. On
// a tint, `pairs` are _on-tint-in's for it, so the shape takes its label's colour there. It is the
// tone's colour, or `color` where the part was given its own.
#let _shaped(part, tone, shape, gap: 0.35em, pairs: (), color: auto) = {
  assert(shape == auto or shape == none or shape in _shape-names,
    message: part + "(shape:) expects " + _shape-list + "; got " + repr(shape))
  let color = if color == auto { tones.at(tone).at(0) } else { color }
  context {
    let shape = if shape == auto { _tone-shape(tone) } else { shape }
    if shape != none [#_shape(shape, _on(pairs, color))#h(gap)]
  }
}

// What a rule that draws a heading prints of it: its number with the space after it, or none where
// the document gives it none, and its words, in capitals where `caps` says so. The number keeps its
// case, since the contents and a reference print it as it is. The space is the one typst sets
// there, set as far apart as the letters are. Called in context.
#let _heading(it, caps) = {
  let words = if caps { upper(it.body) } else { it.body }
  let pattern = it.at("numbering", default: none)
  let number = if pattern != none { counter(heading).display(pattern) }
  if _left-out(number) { return (none, words) }
  ([#number#context h(0.3em + text.tracking)#context _hold(number, words)], words)
}

// `body`, all a rule prints of the heading `it`, with its lines after the first as far in as typst
// sets those of its own: under the words of one with a number, `lead` being what `body` prints
// before them, or as the heading's `hanging-indent` says. typst sets that for a paragraph alone,
// and text that fills a block by itself is none. Called in context.
#let _hanging(it, number, lead, body) = {
  let by = it.at("hanging-indent", default: auto)
  if by == auto {
    let starts = align.alignment.x in (start, if _dir() == rtl { right } else { left })
    by = if number != none and starts { measure(lead).width } else { 0pt }
  }
  if by == 0pt { body } else { par(hanging-indent: by, first-line-indent: 0pt, body) }
}

// A heading drawn as a band: its body on `fill`, the colour section(color:) gives it where `fill`
// is auto and slate outside one, set in `body-fill`, the section's shape before it where its colour
// is a state's. brief and recipe draw `=` with it, and a document's own rule draws it otherwise,
// `#show heading.where(level: 1): heading-band.with(fill: navy)`. `caps: false` keeps its case: a
// rule of the document's own under a template given `caps: false` says so too.
#let heading-band(it, fill: auto, body-fill: white, inset: (x: 8pt, y: 4.5pt), radius: 1pt,
  size: sz.fine, weight: 700, tracking: 1.2pt, caps: true) = context {
  let presets = _presets()
  let fill = if fill == auto { _section-color() } else { fill }
  let pairs = _on-tint-in(presets, fill)
  let style = text.with(size: size, weight: weight, tracking: tracking, fill: body-fill)
  let shape = _section-shape()
  let (number, words) = _heading(it, caps)
  let lead = if shape != none [#_shape(shape, _on(pairs, body-fill))#h(0.4em)] + number
  v(2pt)
  block(width: 100%, fill: _cal-in(presets, fill), inset: _sided(inset), radius: radius,
    _on-tint(presets, fill, style(_hanging(it, number, style(lead), lead + words))))
  v(5pt)
}

// A heading drawn as a label over a hairline: its body as eyebrow() sets it, in `fill`, the colour
// section(color:) gives it where `fill` is auto and slate outside one, the section's shape before
// it where that colour is a state's, over a `rule-stroke` line. brief and recipe draw `==` with it,
// and a document's own rule draws it otherwise, as heading-band. It is one block, so the label and
// its hairline are one piece: a heading drawn by a show rule gets no block of its own, and loose,
// a page could end between them.
#let heading-label(it, fill: auto, size: sz.fine, weight: 700, tracking: 1.2pt,
  rule-stroke: 0.7pt + rule-hair, caps: true) = context {
  let fill = if fill == auto { _section-color() } else { fill }
  let style = eyebrow.with(color: fill, caps: false, size: size, weight: weight, tracking: tracking)
  let shape = _section-shape()
  let (number, words) = _heading(it, caps)
  // The shape is as large as the text around the label calls for, not the label's own.
  let lead = if shape != none { text(size: text.size)[#_shape(shape, fill)#h(0.35em)] } + number
  let label = style(_hanging(it, number, style(lead), lead + words))
  block(breakable: false, {
    // The label sits over its hairline by the part's own gap, a length of press's as its size is:
    // the heading's own block spacing would reach the hairline too.
    set block(spacing: 0.55 * sz.body)
    v(3pt)
    label
    let rule = _rule(rule-stroke, rule-hair)
    if rule != none { v(-2pt) + rule }
    v(3pt)
  })
}

// The page's width and height as it is read, each auto where it follows the page's content. typst
// gives a page turned with `flipped: true` the width and height it had before, so a part reads them
// here and never from `page`.
#let _page-size() = if page.flipped { (page.height, page.width) } else { (page.width, page.height) }

// The page's margin at a side, on a page bound at one its "left" the inside one. One typst sets
// itself is 2.5/21 of the page's smaller side, A4's where neither is set, as typst's own.
#let _margin(side) = {
  let (width, height) = _page-size()
  let given = page.margin
  if type(given) == dictionary {
    let bound = (left: "inside", right: "outside").at(side, default: side)
    given = given.at(side, default: given.at(bound, default: auto))
  }
  if given == auto {
    let sides = (width, height).filter(side => side != auto)
    return 2.5 / 21 * if sides == () { 210mm } else { calc.min(..sides) }
  }
  let given = 0% + given
  let of = if side in ("left", "right") { width } else { height }
  given.length.to-absolute() + if of == auto { 0pt } else { given.ratio * of }
}

// How tall a page's text is, from its margin at the top to the one at the bottom, or auto.
#let _text-height() = {
  let height = _page-size().last()
  if height == auto { auto } else { height - _margin("top") - _margin("bottom") }
}

// A page's bleed at one of its edges, as a length: typst gives one for every edge or a dictionary
// of them, the inside edge the bound one, which is the left of an odd page and the right of an even
// one, or the other way about where the page is bound on the right, as typst binds a language
// written right to left. Called in context.
#let _bleed(edge, page-number) = {
  let given = page.bleed
  if type(given) == dictionary {
    let bound-right = if page.binding != auto { page.binding == right } else { _dir() == rtl }
    let inside = if calc.odd(page-number) != bound-right { "left" } else { "right" }
    given = given.at(edge, default: given.at(if edge == inside { "inside" } else { "outside" },
      default: 0pt))
  }
  let given = given + 0% + 0pt
  let (width, height) = _page-size()
  let of = if edge in ("left", "right") { width } else { height }
  given.length.to-absolute() + if of == auto { 0pt } else { given.ratio * of }
}

// A band of colour that opens a page, a cover's or a chapter's, `body` on it in the text column.
// Its colour runs to the paper's edge as the printer the page is set for allows: where the page
// bleeds, through the bleed, so a cut that wanders shows no paper beside it; where it does not, to
// the band the printer cannot print, the calibration's, so no printer clips it. The words stand in
// the same place either way. Lower on a page it is a band across it, from side to side. It is drawn
// over the page's header, so a page it opens is given none.
//
//   #banner(height: 2.5in)[#text(size: sz.hero, weight: 700)[Operator manual]]
//
// `height` is the band's, from the paper's edge where it opens the page; words that need more make
// it taller, and auto is as tall as its words. `inset` is the space between the words and the
// band's foot, and its head where it does not open the page. `align` is where the words stand in a
// band taller than they are, and `below` the space after it. With no words, a height less than the
// top margin draws a strip in it, and `#place(top, banner(height: 0.3in))` one that moves nothing.
#let banner(..body, height: auto, fill: slate, body-fill: white, inset: 14pt, align: horizon,
  below: 1.5em) = context {
  let body = _positional("banner", body).join()
  for (name, given) in (height: height, inset: inset) {
    assert(type(given) == length or (name == "height" and given == auto), message: "banner("
      + name + ":) takes a length; got " + repr(given))
  }
  let paper = _page-size().first()
  assert(type(paper) == length, message: "banner() runs to the paper's edges, so its page "
    + "takes a width; got " + repr(paper))
  let head = _margin("top")
  let height = if height == auto { 0pt } else { height.to-absolute() }
  let presets = _presets()
  let edges = _calibration(_calibration-state.final()).edges
  let words = block(width: 100%, inset: (bottom: inset),
    _on-tint(presets, fill, text(fill: body-fill, body)))
  // How tall the band is below the head of its words, in a column so wide.
  let tall(width) = calc.max(0pt, height - head,
    if body == none { 0pt } else { measure(words, width: width).height })
  // The band above the head of its words is drawn outside the block, over the margin where it opens
  // a page, and over the space above it, `over`, where it does not. So the block is as tall either
  // way, and typst finds the page it stands on without the page changing its height.
  let over = calc.max(if body == none { 0pt } else { inset.to-absolute() },
    height - tall(paper - _margin("left") - _margin("right")))
  // Kept whole, so it is drawn for the page it moves to.
  block(width: 100%, breakable: false, above: over + below, below: below,
    layout(region => context {
      let at = here().position()
      let opens = at.y <= head + 0.5pt
      // How far the colour runs past the words' column at an edge, `room` away.
      let out(edge, room) = {
        let bleed = _bleed(edge, at.page)
        if bleed > 0pt { room + bleed } else { calc.max(0pt, room - edges.at(edge)) }
      }
      block(width: 100%, height: tall(region.width), fill: _cal-in(presets, fill), outset: (
        left: out("left", at.x), right: out("right", paper - at.x - region.width),
        top: if opens { out("top", at.y) } else { over },
        bottom: if opens and body == none { calc.min(0pt, height - head) } else { 0pt },
      ), std.align(align, words))
    }))
}

// Code block treatment. Every template installs it, and a document without one installs it:
//
//   #show raw: set text(font: face-mono, size: sz.fine / sz.small / 0.8 * 1em)
//   #show raw.where(block: true): code
//
// The first sets code a step below the text around it, sz.fine in body text: typst's own rule
// for raw sets it at 0.8em, and an em in a rule for raw is that 0.8em.
//
// Shading and a border, commands as plain lines, nothing per line. That is what
// documentation actually does — Google's developer style guide, MDN and GitLab
// all describe one block for related sequential commands — and it is what a
// reader recognises as a command listing without being taught.
//
// NOTHING PER LINE, deliberately, and for two reasons that are not aesthetic.
//
// It is not a convention anywhere. No style guide frames each command, and a
// reader meeting an invented pattern has to work out what it means first.
//
// It costs the reader their selection. Framing each command in its own box was
// tried on a real sheet and a PDF reader then highlighted the whole group when
// one command was clicked, forcing the reader to drag by hand. These sheets are
// read on screen as well as on paper. The mechanism inside the PDF was not
// established — the obvious candidates were measured and ruled out — but the
// behaviour was observed directly, and it is enough to settle the design.
//
// NO PROMPT AND NO LANGUAGE LABEL. `$`, `PS>` and a `# pwsh` first line all put
// characters on the page that are not part of the command, and every one of them
// has to be edited out after a paste. MDN's guidance is the same. Where a
// document genuinely mixes shells, say so in the prose around the block.
//
// A block is kept whole wherever it fits on a page. A command split across a page
// turn is a command with no second half, so by default a block that falls across one
// starts the next page whole; only a block taller than a page breaks, since kept whole
// it would run off the page's foot and its end print on no page. A long listing that
// should break at any turn passes `breakable: true` through a closure:
//
//   #show raw.where(block: true): it => code(it, breakable: true)
//
// and `breakable: false` keeps every block whole, one taller than a page too.
//
// _held(body): `body` as a block kept whole holds it, and _is-held() whether the text here is in
// one. In one, a sheet or a group of units in columns is laid out as it was measured, all in one
// piece. By its own reckoning it might not fit, as typst can give it the block's height for a
// page's, and it takes the block's padding for page already used, and it would run on past the
// block and off the page.
//
// A state would say so a pass late, and typst has five: what a part holds would still be drawn
// whole on the pass that lets the part break, and show the next nothing of its pages. A style says
// so at once, and this is one that nothing draws: a feature of a font that no font has.
#let _held(body) = { set text(features: (PRSW: 1)); body }
#let _is-held() = text.features.at("PRSW", default: 0) == 1

// _let-break(unit, height, how): `unit`, `height` tall, as a group of units sets one it lets break.
// At 1 the unit breaks where it starts, and takes no measure of its own: by the height typst gives
// it in the first of a page's columns it could take itself to fit, and leave that column empty. At
// 2 it goes by its own measure alone, and not by _cut, which would tell it a pass after its group
// knew. A part or a group that no push keeps with its notes tells itself so the same way: at 1 it
// breaks, a group in its first unit, and at 3 a group that would fit breaks between its units.
//
// It is a style, as _held's is, of more such features. _told() reads them, and gives a part what it
// was told by its height, or 0: a unit can be words with parts among them, and what holds for the
// whole is not for one of those. `height` can be a list, for a part that opens another's body,
// under its title: its own height, then that of the part that opens its own body, and so on, four
// deep. _told-inner() gives the rest, which each tells the next.
#let _told-tags = ("PRSH", "PRSI", "PRSJ", "PRSK")
#let _let-break(unit, height, how) = {
  let tall = (height,).flatten().map(h => int(calc.round(h.pt() * 100)))
  let tags = _told-tags.enumerate().map(((i, tag)) => (tag, tall.at(i, default: 0)))
  set text(features: (PRSS: how, ..tags.to-dict()))
  unit
}
#let _told() = {
  let how = text.features.at("PRSS", default: 0)
  let tall = text.features.at(_told-tags.first(), default: 0)
  height => if how != 0 and calc.abs(height.pt() * 100 - tall) < 2 { how } else { 0 }
}
#let _told-inner() = _told-tags.slice(1).map(tag => text.features.at(tag, default: 0) / 100 * 1pt)
  .filter(h => h > 0pt)

// _under-titles(height, body): `body`, under titles that take `height` of its page. A part that
// breaks tells what it holds so on typst's first pass, when nothing has a place and _opens knows of
// no title. _tight(height, page) is whether a part or a unit so tall fits the page, but not under
// those: it breaks there, as _opens has it do from the next pass on. Kept whole, it went on to the
// next page, and typst left each title over it a page to itself and set all that was under it again
// for each: three or four deep, that took gigabytes. What follows the first thing in a body is
// told the same, though no title is over it, but on that one pass alone.
#let _under-titles(height, body) = {
  set text(features: (PRSU: int(calc.round(height.pt() * 100))))
  body
}
#let _titles-over() = text.features.at("PRSU", default: 0) / 100 * 1pt
#let _tight(height, page) = height <= page and height + _titles-over() > page + 0.01pt

// What a block that only holds a part together is given: nothing a document sets for every block.
// Each such block is written where it is used, `block(.._bare, …)`, and never by one function for
// all. typst knows a block from one pass to the next by the line that made it and how many that
// line made before it, so one block more, of a part above, would leave every part after it with no
// place for a pass.
//
// One that holds a part and can break is given `width: 100%`. typst sets a block with no width of
// its own a second time where its pages come out of two widths, as they do where the first is
// empty, and each part round it would double that again.
#let _bare = (inset: 0pt, outset: 0pt, fill: none, stroke: none)

// What the block that holds a part's title is given, `gap` the part's own between paragraphs. typst
// keeps a sticky block with what follows it, so no page ends on the title alone; `goes` is whether
// this is one, which _fit says. It is as wide as the part, or typst makes it as wide as its longest
// line, and justified text stops short of the edge. The title ends in a paragraph break, or typst
// sets it as no paragraph, and one that is _left-out takes no block, which would have a gap of its
// own.
#let _over-body(gap, goes) = (.._bare, width: 100%, sticky: goes, spacing: gap)

// What a block kept whole is given, and what comes right after it, for it to take a heading before
// it to the next page with it. typst moves such a block with its first footnote, where that does
// not fit, and leaves the heading at the foot of the page before, unless the block is as sticky as
// the heading. That would hold it to what comes after it as well, so a block of no height ends it
// there, which has to hold something to.
#let _led = (breakable: false, sticky: true, below: 0pt)
#let _led-end = block(.._bare, above: 0pt, height: 0pt, [#metadata(none)])

// The footnotes typst's last pass set between two places, but for a note's second mark, which
// prints no note of its own; the room they take at a page's foot, `width` wide, each with the gap
// over it; the room the rule over the first takes; and all of that, for a page that holds them
// alone. `size` is the text size they are set at, where that is not the text's here.
#let _notes(from, to) = query(selector(footnote).after(from).before(to))
  .filter(f => type(f.body) != label)
#let _notes-height(notes, width, size: 1em) = {
  let size = size.to-absolute()
  let gap = footnote.entry.gap.abs + footnote.entry.gap.em * size
  notes.map(f => gap + measure({ set text(size: size); footnote.entry(f) }, width: width).height)
    .sum(default: 0pt)
}
#let _notes-rule(width, size: 1em) = {
  let clearance = footnote.entry.clearance
  (clearance.abs + clearance.em * size.to-absolute()
    + measure(footnote.entry.separator, width: width).height)
}
// How wide typst prints a note: as a column of the page, or `width` on a page as wide as what is on
// it.
#let _notes-width(width) = {
  let paper = _page-size().first()
  if paper == auto { return width }
  let text-w = paper - _margin("left") - _margin("right")
  let gutter = 0% + columns.gutter
  let gap = gutter.ratio * text-w + gutter.length.to-absolute()
  (text-w - gap * (page.columns - 1)) / page.columns
}

// Whether the place `p`, of something in a part `width` wide, is on the page `at` is on, and in the
// same of the page's own columns, where `at` stands at the left of the part.
#let _beside(p, at, width) = (p.page == at.page and p.x > at.x - 0.1pt
  and p.x < at.x + width)

// The first two notes of a page that has two, one under the other, or none where no page does.
// While a group in columns moves, typst gives the notes of its pages in turn and in no order down
// them, so the two are found by where they are, among those near: a document can have hundreds.
#let _notes-pair(printed) = {
  let at(e) = e.location().position()
  let column(e) = { let p = at(e); (p.page, p.x) }
  let seen = (:)
  for (i, e) in printed.enumerate() {
    let key = repr(column(e))
    if key in seen {
      let near = printed.slice(seen.at(key), calc.min(i + 40, printed.len()))
      return near.filter(o => column(o) == column(e)).sorted(key: o => at(o).y).slice(0, 2)
    }
    seen.insert(key, i)
  }
}

// The text size typst set its last pass's notes at, `printed`: the one that puts the first two on a
// page as far apart as they are. Where no page has two, a note reaches from its place to the foot
// of its page's text, so it is the one that makes the first `from` that page on as tall. One that
// goes on to the next page reaches the foot with a part of itself and passes for one set smaller,
// so a size less than the text's here is taken only where the next note is of that size too. Where
// none shows, it is what `known()` gives, which is the text's here where nothing is.
#let _notes-size(printed, width, from: 1, known: () => text.size) = {
  let at(e) = e.location().position()
  // The size at which `one` takes `apart`, and as much as `gap` says over it.
  let size-of(one, apart, gap: size => 0pt) = {
    let off(size) = _notes-height((one.note,), width, size: size) - gap(size) - apart
    let close(size) = calc.abs(off(size).pt()) < 0.01
    if close(1em) { return text.size }
    // A note of one line is as tall as its text; one that wraps wraps otherwise at another size.
    let size = text.size * (apart / (off(1em) + apart))
    if close(size) { return size }
    let (low, high) = (text.size / 4, text.size * 4)
    for _ in range(16) {
      let mid = (low + high) / 2
      if off(mid) > 0pt { high = mid } else { low = mid }
    }
    low
  }
  let pair = _notes-pair(printed)
  if pair != none {
    let (one, next) = pair
    return size-of(one, at(next).y - at(one).y)
  }
  let paper = _page-size().last()
  if paper == auto { return known() }
  // As far down as a next note would start, but for the gap over it.
  let foot = paper - _margin("bottom")
  let gap(size) = footnote.entry.gap.abs + footnote.entry.gap.em * size.to-absolute()
  let sizes = ()
  for e in printed {
    if at(e).page < from { continue }
    let size = size-of(e, foot - at(e).y, gap: gap)
    if size >= text.size or sizes.any(s => calc.abs((s - size).pt()) < 0.01) { return size }
    sizes.push(size)
    if sizes.len() == 2 { break }
  }
  known()
}

// The room notes take at a page's foot as typst prints them, at the page's own text size and width,
// where a part can set what it holds smaller and narrower: `height`, how tall a list of them is,
// `rule`, the room the rule over the first takes, and `foot`, both, for a page that holds them
// alone. `width` is the part's, and `from` as _notes-size takes it.
#let _notes-printed(width, from: 1, known: () => text.size) = {
  let across = _notes-width(width)
  let size = _notes-size(query(footnote.entry), across, from: from, known: known)
  let rule = _notes-rule(across, size: size)
  let height(notes) = _notes-height(notes, across, size: size)
  (height: height, rule: rule,
    foot: notes => if notes == () { 0pt } else { rule + height(notes) })
}

// The parts of press's round `me`, by what each says in its marks: all of them, or those after the
// place `from`. Read in context.
#let _round(me, from: none) = {
  let marks = selector(<press-fit-from>).or(<press-fit-size>).or(<press-fit-told>)
  let held = query((if from == none { marks } else { marks.after(from) }).before(me))
    .filter(m => m.value.of != me and "pad" in m.value)
  let ended = if held == () { () } else {
    query(selector(<press-fit-end>).after(held.first().location()).before(me)).map(e => e.value.of)
  }
  held.filter(m => m.value.of not in ended).map(m => m.value)
}

// The size of the text round all of those parts, which is closer to the page's than that of what is
// in them, or the text's here where there are none. Read in context.
#let _size-round(me) = _round(me).at(0, default: (:)).at("text", default: text.size)

// The padding of those parts, above `me` and below. Read in context.
#let _pads(me, from: none) = {
  let pads = _round(me, from: from).map(part => part.pad)
  (top: pads.map(p => p.top).sum(default: 0pt), bottom: pads.map(p => p.bottom).sum(default: 0pt))
}

// Where a page's text starts and ends in the table's cell that holds the part `me`, down from the
// page's margin, and how much the table repeats on each page, or none where no table does. typst
// gives a table's rows, so what it repeats and the cell's inset are measured here, for each table
// round `me`, and the padding of each part of press's in the cell that holds this one is what its
// marks say. It asks for every table before `me`, so a part asks only where it has notes, or a
// title over what opens its body.
#let _table-ends(me) = {
  let text-h = _text-height()
  // Asked first whether it is in any: which tables are before it can change with each pass, as a
  // sheet above goes from one to one on each page, and typst would not settle for a part in none.
  if text-h == auto or query(selector(me).within(table)) == () { return none }
  let round = query(selector(table).before(me))
    .filter(t => query(selector(me).within(t.location())) != ())
  let width = _notes-width(auto)
  // How tall the tables are with only the rows that `of` gives, together.
  let tall(of) = round.map(t => {
    let (children, ..given) = t.fields()
    let rows = of(children)
    if rows == () { return 0pt }
    // At the size of the table's own text, which a part in it can set smaller.
    let size = _round(me, from: t.location()).at(0, default: (:)).at("text", default: text.size)
    measure(text(size: size, table(..given, ..rows)), width: width).height
  }).sum()
  let repeated(kind) = tall(rows => rows.filter(r => (r.func() == kind
    and r.at("repeat", default: true))))
  let (head, foot) = (repeated(table.header), repeated(table.footer))
  let around = tall(_ => ([],)) / 2
  let pads = _pads(me, from: round.first().location())
  (head + around + pads.top, text-h - around - pads.bottom - foot, head + foot)
}

// Those ends with the padding of the document's own between the cell and the part, which only
// `page` shows, what typst gave the part on one: a cell's first page as if its table repeated
// nothing there, each later one as what is left, and the last as only what is on it. So where
// `page` is less than what is left, that is padding only if the part stands half of it below the
// cell's top, `at` below the page's margin.
#let _padded(ends, page, at: none) = {
  let (top, bottom, repeats) = ends
  let own = bottom - top + repeats - page
  let shown = own < repeats - 0.1pt or at != none and calc.abs(at - top - own / 2) < 0.1pt
  if own < 0.1pt or not shown { return ends }
  (top + own / 2, bottom - own / 2, repeats)
}

// The same for a part by `page`, what typst gives it there.
#let _cell-ends(me, page) = {
  let ends = _table-ends(me)
  if ends != none { _padded(ends, page).slice(0, 2) }
}

// Where a page starts and ends for what stands where the part `me` does, down from the page's
// margin, by `page`, the height typst gives the part there. Read in context.
#let _own-page(me, page) = {
  let text-h = _text-height()
  if text-h == auto { return (0pt, page) }
  let ends = _cell-ends(me, page)
  if ends != none { return ends }
  let padding = calc.max(0pt, text-h - page) / 2
  (padding, text-h - padding)
}

// _cut(me, height, page): whether the part `me`, `height` tall in one piece, is too tall for the
// room its page has, by typst's last pass, though not for `page`, the height typst gives it. That
// leaves out a head or a foot that a table repeats on each page, so a part can fit it and not what
// is between them, and typst draws it on past the page's end. typst does that only at the top of a
// page, so a part as tall fits none, and it is let break.
//
// _marked(me, height, page, body): `body`, that part as it is drawn, with the marks _cut reads:
// what is placed at the `bottom` under it is still at the page's end, wherever the part stands. A
// part that was cut says so again on each pass, or it would be kept whole again on the next. One
// that starts past the end is under another such part, and shows nothing of itself.
//
// Only a part that takes a good part of its page asks, and it reads where its own marks stand and
// no other's: to read them all made a document of 400 such parts take six times the memory. What a
// table repeats would have to leave less than a quarter of the page for a smaller one to be cut.
#let _is-tall(height, page) = height > page / 4
#let _marked(me, height, page, body) = {
  if not _is-tall(height, page) { return body }
  [#metadata((of: me))<press-cut-from>]
  body
  place(bottom + left, [#metadata((of: me, height: height, page: page))<press-cut-end>])
}
#let _cut(me, height, page) = {
  if not _is-tall(height, page) { return false }
  let own(name) = query(selector(name).after(me)).find(m => m.value.of == me)
  let said = own(<press-cut>)
  if said != none and height > said.value.height - 0.01pt { return true }
  let end = own(<press-cut-end>)
  if end == none or height < end.value.height - 0.01pt { return false }
  let given = end.value
  let (from, to) = (own(<press-cut-from>), end).map(m => m.location().position())
  let room = to.y - from.y
  // Both marks are at the left of the part, so in a page's own columns they are in one column.
  if to.page == from.page and calc.abs(to.x - from.x) < 1pt {
    return room > 0pt and room < given.height - 0.01pt
  }
  // One let break that ran on was drawn by the height of a page of the cell's after its first,
  // which is less the head and the foot, and measured by its first page's, which is not, and typst
  // keeps it whole there.
  if given.page > given.height - 0.01pt { return false }
  let there = query(footnote.entry).filter(e => e.location().page() == from.page)
  if there == () { return true }
  // Notes on that page make its height less too, and they can go. One of its own goes where the
  // part does, which _whole-on takes typst's passes to find.
  let mine = _notes(me, own(<press-fit-end>).location()).map(f => f.location())
  if there.any(e => e.note.location() in mine) { return false }
  let (top, end) = _own-page(me, given.page)
  height > end - top + 0.01pt
}
#let _cut-mark(me, height) = [#metadata((of: me, height: height))<press-cut>]

// An empty line as far down as the first of `part`, drawn `width` wide, or none where typst finds
// none in it, as in a grid. typst sets a list item's number level with the item's first line, and
// what pushes a part on comes before the part, so it holds this one, or the number would stand at
// the item's top. The part is measured on a line beside a box as tall as it: the line is taller by
// as much of the part as hangs below. Read in context.
#let _level(part, width) = {
  let boxed = box(.._bare, baseline: 0pt, width: width, part)
  let tall = measure(boxed).height
  let down = 2 * tall - measure(boxed + box(baseline: 0pt, height: tall)).height
  if down < tall { box(.._bare, baseline: 0pt, height: down) }
}

// Where in `printed`, the document's footnotes as typst printed them, those of the page `p` start.
// They are in the order of their pages, and a long document has many, so it finds them by halving.
#let _from-page(printed, p) = {
  let (low, high) = (0, printed.len())
  while low < high {
    let mid = calc.quo(low + high, 2)
    if printed.at(mid).location().page() < p { low = mid + 1 } else { high = mid }
  }
  low
}

// The page's height where typst last gave a part `full`, on a page whose notes took `less()`, which
// is read only where `full` falls short. On a page after its first, what typst breaks itself, a
// list or a grid, is given the page's height less the notes on it, where on its first, and in the
// page itself, it is given it all. In a block with padding, as a unit() is, that is the page less
// what is `above` the part on each page and as much again below it, as a part's padding is: where
// the notes do not make up just that, what they take is not known to be missing.
#let _page-full(full, less, above: 0pt) = {
  let text-h = _text-height()
  if text-h == auto { return full }
  text-h -= 2 * above
  if full >= text-h { return full }
  if calc.abs((full + less() - text-h).pt()) < 0.1 { text-h } else { full }
}

// How much of the padding round `me` is above it and how much below, where typst last gave it
// `page`, less than the page's text by that: what press's parts say of their own, and half each of
// any more. Read in context.
#let _padded-by(me, page) = {
  let text-h = _text-height()
  if text-h == auto or page >= text-h { return (0pt, 0pt) }
  let (top, bottom) = _pads(me)
  let unseen = calc.max(0pt, text-h - page - top - bottom) / 2
  (top + unseen, bottom + unseen)
}

// Where a part's edge is that the mark `m` stands at, or as far `down` from as the mark says. Read
// in context.
#let _edge(m) = {
  let (page, x, y) = m.location().position()
  (page: page, x: x, y: y - m.value.at("down", default: 0pt))
}

// The titles over what starts at `top`, where it opens a part's body, and that part another's, and
// so on: the page each is on, how tall it is, down to what is under it and without its part's
// padding, and whose part it is, `of`. Each goes along where that goes on to the next page, and
// takes its room there, but one that `stays`, as _opens says. `me` is the place of what opens the
// body, and `top` where typst's last pass set the first of it. Read in context.
#let _titles(me, top) = {
  let (from, titles) = (me, ())
  let last(it, before) = query(it.before(before)).at(-1, default: none)
  while true {
    let first = last(selector(<press-first>), from)
    if first == none { break }
    let at = first.location()
    let (page, y) = at.position()
    if page != top.page or calc.abs(y - top.y) > 1pt { break }
    let part = last(selector(<press-fit-size>).or(<press-fit-told>), at)
    if part == none { break }
    let of = part.value.of
    if query(selector(<press-fit-end>).after(me)).all(m => m.value.of != of) { break }
    let start = _edge(part)
    // _body's mark stays under a title that typst left on the page before.
    let ends = if start.page == page { y } else {
      let body = last(selector(<press-body>), at).location().position()
      if body.page != start.page { break }
      body.y
    }
    if not part.value.at("stays", default: false) {
      titles.push((page: start.page, height: ends - start.y - part.value.pad.top, of: of))
    }
    (top, from) = (start, of)
  }
  titles
}

// Whether the place `me` is in a list's item. Read in context.
#let _listed(me) = query(selector(me).within(selector.or(enum, list, terms))) != ()

// _pushed(me, notes, height, width, page): what comes right before a block kept whole that holds
// `notes`, what that block is given, and whether it is let break after all. `me` is where the part
// starts, and `height`, `width` and `page`, its page's height, are as the last pass laid them out.
//
// typst moves such a block to the next page only where its first footnote does not fit, and sends
// the ones after it on alone; and in a part that breaks it sets the page before it finds any. So a
// part whose number and note the last pass set on two pages is pushed: a block too tall for what
// the page has left comes before it, and a space takes that back. typst moves the block, and with
// it the part and a heading before it. The block is as tall as the part, its notes and those the
// page holds already, which typst has not set yet where they are in the same part that breaks, but
// no taller than the page it moves to has room for, under what is there and above its notes.
//
// On the next page nothing says why the part is there, so a mark does, and it stays pushed. Where
// the page has room for it after all, or no page has for the block and the notes at once, the block
// goes on and leaves the notes: the column is then broken before the part, if it can be, or the
// part is pushed no more, for good, or typst would go from one to the other and give up. In a
// table's cell typst leaves the notes of a block behind too (typst/typst#5314), under a head it
// repeats, over a foot, or where the page is lower down, so a part there needs the push to move
// with its notes at all, and one no push moves has to break. So with `cuts`, a part that goes on
// and leaves its notes is let break, for good; and one that would, as no page has room for the
// block and the notes at once, is pushed by the `most` its page has room for, or let break at once
// where that is less than it takes itself.
//
// `short` is whether its page has less room than it takes. auto reads that from its notes' places,
// which a part with more of its own beside it cannot: what is beside it can part them as well.
// `room` is what the page the part moved on from has left, where that is known: a block a little
// taller than that is enough. `end` is how far down its text the page it moved to ends, and `above`
// what is above the part there, where they are known otherwise than by the part itself. `part` is
// the part, where it can come first in a list's item, for _level. `by` is how tall the block is for
// a part that is to be pushed before any note of it is on another page than its number.
//
// Where no such block does, as the page it moves to has less room above the notes than the page it
// leaves has under what is there, the column is broken instead, if `breaks` says it can be; none is
// where no pass has said yet, and the part waits for one.
#let _pushed(me, notes, height, width, page, short: auto, room: none, breaks: none, cuts: false,
  end: none, above: auto, part: none, by: auto) = {
  let printed = query(footnote.entry)
  let page-of(it) = it.location().page()
  // The page each number is on, and its note's.
  let set-on = notes.map(f => {
    let entry = printed.find(e => e.note.location() == f.location())
    (page-of(f), page-of(if entry == none { f } else { entry }))
  })
  let short = if short != auto { short } else { set-on.any(((number, note)) => note != number) }
  let last = query(selector(<press-pushed>).after(me)).find(m => m.value.of == me)
  let left-behind = set-on.any(((number, note)) => note < number)
  let by = if last != none {
    let by = last.value.by
    let holds = if by == auto { breaks == true } else { not left-behind }
    if holds { by } else if cuts and left-behind { if breaks == true { auto } else { "cut" } }
  } else if by != auto { by } else if short {
    let (foot, ..) = _notes-printed(width)
    let own = foot(notes)
    // A little more than it takes, since its notes are measured here and not as typst set them.
    let need = height + own + 0.1pt
    // What is above it on its page: nothing where it moved on and typst left `me` behind.
    let at = me.position()
    let above = if above != auto { above } else if set-on.any(((number, _)) => number > at.page) {
      0pt
    } else { at.y - _margin("top") }
    // All the notes of a page: what it holds already, and the part's.
    let with-own(held) = foot((held + notes).dedup(key: f => f.location()))
    let held-on(page) = printed.filter(e => page-of(e) == page).map(e => e.note)
    let left-on() = calc.min(..set-on.flatten())
    let ends = if cuts and left-behind and end == none { _cell-ends(me, page) }
    if ends != none {
      // A page of its own holds the part and its notes, or no page does. It stays under what is
      // above it where that page holds the notes of both too, and has a page of its own if not.
      let (top, end) = ends
      let there = query(selector(footnote).before(me))
        .filter(f => page-of(f) == at.page and type(f.body) != label)
      let left = end - above - with-own(there)
      // A heading that starts the page goes along with it, and is above it on the next as well.
      let heads = query(selector(heading).before(me)).at(-1, default: none)
      let led = if heads != none { heads.location().position() }
      let most = if (led != none and led.page == at.page
        and led.y - _margin("top") < top + 0.1pt) { left } else { end - top - own }
      if most <= height { "cut" } else if left <= height { most } else {
        calc.min(left, height + with-own(held-on(left-on())) + 0.1pt)
      }
    } else {
      let text-h = _text-height()
      let (over, under) = _padded-by(me, page)
      let by = if not left-behind {
        // It is on the page it is to leave, and more than that has left will do.
        let left = (if text-h == auto { page } else { text-h - under }) - above
        // The titles over what opens a part's body go along, and are above it there.
        above = _titles(me, at).filter(t => t.page == at.page).map(t => t.height).sum(default: 0pt)
        calc.min(need, left + 0.1pt)
      } else if room != none { room + 0.1pt } else {
        calc.max(need, calc.min(height + with-own(held-on(left-on())) + 0.1pt, page - above - own))
      }
      // What its page has for it, down to the padding under it, which `page` leaves out.
      let room = if end != none { end } else { page + if cuts { over } else { 0pt } }
      if above + by + own <= room { by } else if breaks == true { auto } else if (cuts
        and left-behind) {
        let most = room - above - own
        // Where what is above it on its page left notes behind too, that moves first, and this one
        // then stands elsewhere.
        let moves = printed.any(e => {
          let number = e.note.location()
          (number.page() == at.page and page-of(e) < at.page
            and number not in notes.map(f => f.location()) and number.position().y < at.y)
        })
        // In the page itself typst takes the notes along once the part is a block kept whole, which
        // it is from this pass on, so it waits for `breaks`. In a list it leaves them, so the part
        // is pushed there at once, and what comes of that is known a pass sooner.
        if most <= height { if not moves { "cut" } } else if (breaks == false
          or breaks == none and _listed(me)) { most }
      }
    }
  }
  let cut = by == "cut"
  if cut { by = none }
  let mark = if last != none or by != none [#metadata((of: me, by: by, page: page))<press-pushed>]
  if by == none { return (mark, _led, 0pt, cut and _is-tall(height, page)) }
  if by == auto { return (mark + colbreak(weak: true), _led, 0pt, false) }
  let line = if part != none { _level(part, width) }
  (mark + block(.._bare, .._led, height: by, line) + v(-by), _led + (above: 0pt), by, false)
}

// The padding a part's block has above and below what it holds. Read in context.
#let _pad(part) = {
  let inset = part.at("inset", default: none)
  let side(name) = {
    let given = if type(inset) != dictionary { inset } else { inset.at(name, default: 0pt) }
    if type(given) == relative { given.length.to-absolute() } else { 0pt }
  }
  (top: side("top"), bottom: side("bottom"))
}

// The marks before a part and after it, by which it finds itself on typst's last pass.
#let _from(me) = place(left, [#metadata((of: me))<press-fit-from>])
#let _end(me) = [#metadata((of: me))<press-fit-end>]

// What comes before a part that can break, so that where all of it goes on to the next page its
// notes do too. typst finds the notes on a page before it knows what still fits above them, and
// leaves them there. So where the last pass set the first words of the part's body on a page after
// the mark before the part, _from's, and a note of the part on a page before its number, the column
// is broken before the part. It stays broken while that page has no more room than it had then.
// What typst takes along with the part, as it does a heading, takes the mark along too, and nothing
// is broken. Its queries cost a long document time, so a part asks only where it can break. Read in
// context.
#let _whole-on(me) = {
  if query(footnote) == () { return }
  let mine(name) = query(selector(name).after(me)).find(m => m.value.of == me)
  let from = mine(<press-fit-from>)
  if from == none { return }
  let page-of(it) = it.location().page()
  let y = from.location().position().y
  let above() = query(selector(footnote).before(me)).filter(f => page-of(f) == page-of(from)).len()
  let break-by(value) = [#metadata(value)<press-sent>] + colbreak(weak: true)
  let sent = mine(<press-sent>)
  if sent != none {
    if y >= sent.value.y - 0.1pt and above() >= sent.value.above { break-by(sent.value) }
    return
  }
  let first = query(selector(<press-first>).after(me)).at(0, default: none)
  if first == none or page-of(first) <= page-of(from) { return }
  let own = _notes(me, mine(<press-fit-end>).location()).map(f => f.location())
  if query(footnote.entry).any(e => page-of(e) < page-of(e.note) and e.note.location() in own) {
    // A part kept whole finds room for its own notes, which takes it a pass.
    let kept = query(selector(<press-fit-size>).after(me).before(own.first()))
      .any(m => m.value.size.last() != none)
    if kept and mine(<press-parted>) == none { [#metadata((of: me))<press-parted>] } else {
      break-by((of: me, y: y, above: above()))
    }
  }
}

// Whether the column can be broken before a part, for _pushed, by `from`, the place of a mark
// before the part, which typst leaves under what is on that page where the part moves on. It can
// where the part and its notes are taller than that page has left, and what is right above is not
// to come along: a break leaves that behind, where typst takes it with a block. That is known of a
// heading, and of what press marks with <press-leads> at its foot, as entry() does, but not of a
// block a document makes sticky itself. The rest is as _pushed takes it. Read in context.
//
// Where typst moved the part and left its notes, and the mark went along, nothing is above the part
// in the list's item or the part that holds it, and a break would leave that empty, or a label or a
// number alone, on the page before.
#let _breaks(from, me, notes, height, width, page) = {
  let text-h = _text-height()
  if text-h == auto { return false }
  let page-of(it) = it.location().page()
  let printed = query(footnote.entry)
  let left-behind(f) = {
    let entry = printed.find(e => e.note.location() == f.location())
    entry != none and page-of(entry) < page-of(f)
  }
  if from.page >= page-of(notes.first()) and notes.any(left-behind) { return false }
  // In a block with padding `page` is less than the page's text by what is above and below the
  // part, half of it each, as a part's padding is.
  let left = text-h - (from.y - _margin("top")) - calc.max(0pt, text-h - page) / 2
  let above(it) = query(selector(it).before(me)).filter(e => page-of(e) == from.page)
  // A heading's own spacing is less than 2em, and a line of text between is more.
  let led = ((heading, h => measure(h, width: width).height), (<press-leads>, _ => 0pt))
    .any(((it, tall)) => {
      let last = above(it).at(-1, default: none)
      last != none and from.y - last.location().position().y - tall(last) < 2em.to-absolute()
    })
  let gap = if block.above == auto { par.spacing } else { block.above }
  let noted = above(footnote).filter(f => type(f.body) != label) + notes
  let tall = gap.to-absolute() + height + (_notes-printed(width).foot)(noted)
  not led and tall > left
}

// What comes before `part`, which can break, so that its notes stay with their numbers, and what
// its block is given. `gap` is the one above the part, where that is its own and not the
// document's. Where all of the part went on to the next page, _whole-on says what comes before it.
// This is for one that stayed: where a page has room for a part and not for its note, typst takes a
// part kept whole along with the note, but leaves one that can break, and sets the note on the next
// page by itself. So where the last pass left a note of the part on another page than its number,
// or in another of the page's own columns, the part is pushed on, as _pushed pushes one kept whole:
// a block taller than what the page has left comes before it, and a space takes that back. What
// typst takes along with a block goes along: a heading right before it, or a list item's number.
//
// The block is as tall as the part, its notes and those already on its page, but no taller than it
// takes to leave that page, or the next may have no room for it above the part's notes. Where it
// has none all the same, the column is broken before the part, if _breaks says so.
//
// A part stays pushed for as long as the page it left has no room for it. Words above it that were
// taller while typst settled can leave it room after all, and then it goes back, and is not pushed
// again, or it would go from one page to the other. Where a pushed part has a note behind it,
// _whole-on says what comes before it instead.
//
// It asks first whether a note of the part is parted, and the rest only then: each question costs a
// long document time and memory. Read in context.
#let _with-notes(me, part, gap: auto) = {
  let nothing = (none, (:))
  let mine(name) = query(selector(name).after(me)).find(m => m.value.of == me)
  let text-h = _text-height()
  if text-h == auto { return nothing }
  let end = mine(<press-fit-end>)
  if query(footnote) == () or end == none { return nothing }
  let end = end.location()
  let page-of(it) = it.location().page()
  let place(it) = it.location().position()
  let column = _notes-width(auto)
  // Whether `p` is on the page of `at`, and in the same of its columns.
  let beside(p, at) = if column == auto { p.page == at.page } else { _beside(p, at, column) }
  // The part's notes that are elsewhere than their numbers. typst keeps each with its number in the
  // document's order, wherever it prints it, so a part need not look through all there are.
  let parted = query(selector(footnote.entry).after(me).before(end))
    .filter(e => not beside(place(e.note), place(e)))
  let (last, sent) = (mine(<press-pushed>), mine(<press-sent>) != none)
  if parted == () and last == none and not sent { return nothing }
  let from = mine(<press-fit-from>)
  if from == none { return nothing }
  let first = query(selector(<press-first>).after(me)).first()
  if last == none and (sent or page-of(first) > page-of(from)) { return (_whole-on(me), (:)) }
  let notes = _notes(me, end)
  let start = place(from)
  let (top, bottom) = _own-page(me, text-h)
  let room = bottom - (start.y - _margin("top"))
  // A little more, since typst sets an item lower than it laid it out, where its number stands
  // lower than its first line.
  let more = 0.5em.to-absolute()
  let push(by) = {
    let mark = [#metadata((of: me, by: by))<press-pushed>]
    if by == auto { return (colbreak(weak: true) + mark, (:)) }
    let above = if gap != auto { (above: gap) }
    let line = _level(part, column)
    (mark + block(.._bare, .._led, ..above, height: by, line) + v(-by), (above: 0pt))
  }
  let to = end.position()
  let whole(at) = beside(at, to) and to.y >= at.y
  let (foot, ..) = _notes-printed(auto)
  let there = query(footnote.entry).filter(e => beside(start, place(e))).map(e => e.note)
  // How tall the part is that starts at `at`: one drawn on two pages takes all the first had.
  let height(at) = if whole(at) { to.y - at.y } else { room }
  let need(at) = height(at) + foot((there + notes).dedup(key: f => f.location()))
  if last != none {
    // It has room with its notes where it goes, so one of them in another column is behind it.
    let behind = parted.any(e => page-of(e) <= page-of(e.note))
    // Whether the page it left has no room for it: what is above it can have been taller before.
    // The mark went along, and is as far down as the parts around this one have padding.
    let over = if block.above == auto { par.spacing } else { block.above }
    let over = (if gap == auto { over } else { gap }).to-absolute()
    let at = place(last)
    let pad = calc.max(0pt, at.y - _margin("top") - top)
    let full = beside(at, start) or need(at) + over + pad > room
    let by = last.value.by
    if by != none and not behind and full { return push(by) }
    let before = if behind and full or sent { _whole-on(me) }
    return ([#metadata((of: me, by: none))<press-pushed>] + before, (:))
  }
  // Whether the note `f` is this part's to keep, and not that of a part or a sheet inside it.
  let own(f) = {
    let f = f.location()
    let ends = query(selector(<press-fit-end>).after(f).before(end)).filter(m => m.value.of != me)
    (query(selector(<press-sheet-from>).after(me).before(f)) == ()
      and not ends.any(m => f in _notes(m.value.of, m.location()).map(f => f.location())))
  }
  // Where all of it went on to another column and left a note behind, its column is broken before
  // it, as _whole-on breaks a page.
  if not beside(place(first), start) and parted.any(e => beside(start, place(e))) {
    return push(auto)
  }
  if not parted.any(e => own(e.note)) { return nothing }
  let by = calc.min(need(start), room) + more
  if by + foot(notes) <= bottom - top { push(by) } else if (
    whole(start) and _breaks(start, me, notes, height(start), auto, text-h)) {
    push(auto)
  } else { nothing }
}

// The height of the page the part `me` is on, by `page`, what typst last gave the part there, which
// is `width` wide and holds `notes`. On the page a part was sent on to, typst can give the page's
// height less the notes on it, so the height it was sent on by is kept. In a list it gives each
// page after the first so, and the notes there are added back, and its last page as only what is on
// it. It does in a table's cell too, but there _cell-ends says what the page has. Read in context.
#let _full(me, notes, page, width) = {
  if notes == () { return page }
  let mine(it) = query(selector(it).after(me)).find(m => m.value.of == me)
  let pushed = mine(<press-pushed>)
  let page = if pushed == none { page } else {
    calc.max(page, pushed.value.at("page", default: 0pt))
  }
  // One told to break by the part round it says so in a mark of its own.
  let last = mine(selector(<press-fit-size>).or(<press-fit-told>))
  let text-h = _text-height()
  if (last == none or text-h == auto or page >= text-h
    or query(selector(me).within(table)) != ()) { return page }
  let (height, _, given) = last.value.size
  if height != auto and calc.abs((given - height).pt()) < 0.1 { return text-h }
  let on = last.location().page()
  let printed = query(footnote.entry)
  let (top, bottom) = _pads(me)
  _page-full(page, () => (_notes-printed(width).foot)(printed.slice(_from-page(printed, on),
    _from-page(printed, on + 1)).map(e => e.note)), above: (top + bottom) / 2)
}

// What the mark `m` of a part says: the part's height, width and page on the last pass, by _sized,
// and its height alone, by _tall. One in a part kept whole was not measured, nor was one that
// always breaks and that no part asks about, and each is as tall as typst drew it, _drawn, where
// that is all on one page. _tall is none where nothing says. Read in context.
#let _drawn(m) = {
  let foot = query(selector(<press-fit-foot>).after(m.location()))
    .find(f => f.value.of == m.value.of)
  if foot == none { return none }
  let (from, to) = (_edge(m), _edge(foot))
  if (from.page, from.x) == (to.page, to.x) and from.y <= to.y { to.y - from.y }
}
#let _sized(m) = if m.value.size.last() != none { m.value.size } else {
  query(<press-fit-from>).find(f => f.value.of == m.value.of).value.size
}
#let _tall(m) = {
  let tall = _sized(m).first()
  if tall == auto { _drawn(m) } else { tall }
}

// What a part that is let break, `me`, does with what opens its body, by typst's last pass, read in
// context. `heights` are those of the parts to break with it: the one that opens its body, where it
// fits on a page but not under the title typst takes along to it, then the one that opens that, and
// so on. By the height typst gives it there, each would be kept whole on a page of its own: the
// title is then left alone on the page before, or in a table's cell the two go on from page to page
// and leave each empty.
//
// `goes` is whether its title goes on to the next page with what is under it, for _over-body. It
// stays, and can end a page, where it holds a note, which it would leave behind, and where a part
// that opens the body has room under it on a page, but not for its notes too: typst would set the
// last of them a page on, where it is not in a sheet or a group of units.
//
// `stays` is whether it does for good. In a table's or a grid's cell typst takes the title along
// with all the row, and leaves the notes behind: press can push what is under a title on, but not
// the row. Over a group of units in a grid's cell it stays for that, where the first unit holds a
// note. In a table's, press knows by _table-ends what a page holds, and breaks the group there from
// the start, so the title goes along where a page has room for it, the group's first unit and that
// unit's notes.
#let _opens(me) = {
  let nothing = (heights: (), goes: true)
  let tabled = query(footnote) != () and query(selector(me).within(table)) != ()
  // Whether the note `f`, of what is between the places `from` and `to`, is in a sheet or a group
  // of units, which press breaks with each note on the page of its own.
  let splits(f, from, to) = {
    let whose(m) = if type(m.value) == location { m.value } else {
      m.value.at("sheet", default: m.value.at("group", default: none))
    }
    let own = query(selector(<press-sheet-from>).or(<press-units-from>).after(from)
      .before(f.location())).map(whose)
    own != () and query(selector(<press-sheet-end>).or(<press-unit>).after(f.location()).before(to))
      .any(m => whose(m) in own)
  }
  // Whether typst did so on its last pass: the mark before the part went along.
  let in-cell(me, marks, end) = {
    let first = marks.find(m => m.label == <press-first>)
    if query(footnote) == () or first == none { return false }
    let group = query(selector(<press-units-from>).or(<press-sheet-from>).or(<press-fit-from>)
      .or(<press-fit-early>).after(first.location())).at(0, default: none)
    // A sheet in such a cell goes on with the title over it, and its notes.
    if group == none or group.label == <press-sheet-from> { return false }
    let (page, y) = first.location().position()
    let at = group.location().position()
    if at.page != page or calc.abs(at.y - y) > 1pt { return false }
    let note = query(selector(footnote).after(group.location())).at(0, default: none)
    if note == none { return false }
    // Over a group of units it goes where the note is a later unit's, and in a table's cell where
    // it is the first's too, but for one in a sheet there: that and the units beside it would go
    // from one page to the other.
    let between(it) = query(selector(it).after(group.location()).before(note.location()))
    let later = between(<press-unit>).len() > 1
    if (tabled or later) and splits(note, me, end.location()) {
      return not later and between(<press-sheet-from>) != ()
    }
    // Over a part with a note of its own it stays there, but where all of `me` is taller than a
    // page, and breaks, and one has room for the title, that part and the note.
    if tabled {
      if between(<press-fit-end>) != () { return false }
      let part = marks.find(m => m.label != <press-first> and m.value != none
        and m.value.of == group.value.of)
      let to = query(selector(<press-fit-end>).after(group.location()))
        .find(m => m.value.of == group.value.of)
      if part == none or to == none or _tall(part) == none { return true }
      let over = _titles(part.value.of, _edge(part)).map(t => t.height).sum(default: 0pt)
      let (_, width, page) = _sized(marks.first())
      let (top, foot) = _own-page(me, _full(me, _notes(me, end.location()), page, width))
      let (room, tall) = (foot - top + 0.01pt, _tall(marks.first()))
      let notes = _notes(part.value.of, to.location())
      return (tall == none or tall <= room or over + _tall(part) + _pads(part.value.of).bottom
        + (_notes-printed(auto).foot)(notes) > room)
    }
    let on = marks.first().location().page()
    // A list's item takes the mark along as well, and on the open page, a heading right before the
    // part: from there press can push it on.
    let led = query(selector(heading).before(me)).at(-1, default: none)
    if led != none and led.location().page() >= on { return false }
    if _listed(me) { return false }
    // A part round it that stayed is one press can push on.
    let round = (me, .._round(me).map(part => part.of)).dedup()
    let from = query(selector(<press-fit-from>).or(<press-fit-early>))
      .filter(m => m.value.of in round)
    (from != () and from.all(m => m.location().page() >= on)
      and query(footnote.entry).any(e => e.note.location() == note.location()
        and e.location().page() < on))
  }
  let end = query(selector(<press-fit-end>).after(me)).find(m => m.value.of == me)
  if end == none { return nothing }
  // Its own marks and those of what it holds, and no later part's, which can still be changing.
  let marks = query(selector(<press-fit-size>).or(<press-fit-told>).or(<press-first>)
    .after(me).before(end.location()))
  if query(footnote) != () {
    let first = marks.find(m => m.label == <press-first>)
    if first != none and _notes(me, first.location()) != () { return (heights: (), goes: false) }
  }
  if marks == () or marks.first().value == none or marks.first().value.of != me { return nothing }
  let stays = marks.first().value.at("stays", default: false) or in-cell(me, marks, end)
  // Where the last pass broke the group's first unit for the title alone, and left every note with
  // its number, the title stays and the unit breaks there again. A unit too tall for its cell says
  // so itself, and any other is kept whole.
  if stays and (query(selector(<press-units-cut>).after(me).before(end.location()))
      .all(m => m.value.height != none)
    or query(selector(footnote.entry).after(me).before(end.location()))
      .any(e => e.location().page() != e.note.location().page())) {
    return (heights: (), goes: false, stays: true)
  }
  // One that holds no part has nothing to break, and each question more costs a long document
  // memory.
  if marks.len() < 3 and not tabled {
    return (heights: (), goes: not stays, ..if stays { (stays: true) })
  }
  let at(m) = if type(m.value) == dictionary { _edge(m) } else { m.location().position() }
  let from = at(marks.first())
  let (_, width, page) = _sized(marks.first())
  let page = _full(me, _notes(me, end.location()), page, width)
  let (page-top, page-end) = _own-page(me, page)
  let room = page-end - page-top + 0.01pt
  // Whether the first title on its page is at the page's top: one that is not can be left there for
  // the notes, and not for want of room, but where the part was told to break by what it takes.
  let at-top = from.y - _margin("top") < page-top + 0.1pt
  // On the last page of a table's cell, which typst makes only as tall as what is in it, a part
  // that is taller is drawn in a pile, its end above what opens its body. The title stays for this
  // pass, and the next has places to go by.
  if tabled and marks.len() > 1 {
    let (top, foot) = (at(marks.at(1)), end.location().position())
    if (foot.page, foot.x) == (from.page, from.x) and top.page == foot.page and foot.y < top.y {
      return (heights: (), goes: false)
    }
  }
  // Nor does it go where all the part fits the cell's page and not its notes as well.
  let over-me = if tabled { _titles(me, from).map(t => t.height).sum(default: 0pt) } else { 0pt }
  if tabled {
    let (tall, notes) = (_tall(marks.first()), _notes(me, end.location()))
    if (tall != none and notes != () and over-me + tall <= room
      and over-me + tall + (_notes-printed(auto).foot)(notes) > room
      and query(selector(<press-fit-end>).after(me).before(notes.last().location())) != ()
      and not splits(notes.last(), me, end.location())) {
      return (heights: (), goes: false, stays: true)
    }
  }
  // In a table's cell, a group whose first unit is no part of press's, as words are not: what the
  // group says of that unit stands for the part's own marks.
  if tabled {
    let size = query(selector(<press-units-size>).after(me).before(end.location()))
      .at(0, default: none)
    let units = if size != none {
      query(selector(<press-unit>).after(me).before(end.location()))
        .filter(m => m.value.group == size.value.group).map(m => m.location())
    } else { () }
    if units.len() > 1 and query(selector(<press-fit-size>).or(<press-fit-told>)
      .after(units.at(0)).before(units.at(1))) == () {
      let top = units.at(0).position()
      let body = query(selector(<press-first>).before(units.at(0))).last().location().position()
      let notes = _notes(units.at(0), units.at(1))
      let over = if top.page == from.page { top.y - from.y } else { room }
      if (size.value.first <= room and (body.page, body.y) == (top.page, top.y)
        and over-me + over + size.value.first + _pads(units.at(0), from: me).bottom
          + (_notes-printed(auto).foot)(notes) > room) {
        return (heights: (), goes: false, stays: true)
      }
    }
  }
  // `need` is what has to fit the page: all of `me`, where each part holds nothing after the next,
  // or down to the foot of the last that something follows, with the padding under it of those
  // round it, `below`. `above` is the titles over that, `padded` all the padding round it, and
  // `anyway` the heights so far.
  let (outer, start, above, below, padded) = (marks.first(), from, 0pt, 0pt, 0pt)
  let (heights, anyway, goes) = ((), (), true)
  let need = _tall(outer)
  for (first, opens) in marks.slice(1).chunks(2, exact: true) {
    if first.value != none or opens.value == none { break }
    let top = at(first)
    if at(opens).page != top.page or calc.abs(at(opens).y - top.y) > 0.1pt { break }
    let to = query(selector(<press-fit-end>).after(opens.location()))
      .find(e => e.value.of == opens.value.of).location()
    let notes = _notes(opens.location(), to)
    let (all, inner) = (_tall(outer), _tall(opens))
    let left = top.page != start.page
    // Where the title ends. _body's mark stays under one left on the page before, which a part with
    // notes asks for: its title can be there for them. So does one that says no height yet.
    let titled = if left and (notes != () or all == none) {
      at(query(selector(<press-body>).before(first.location())).last())
    } else if not left and (notes != () or all == none or page >= inner) { top }
    if titled != none and titled.page != start.page { titled = none }
    // One that no part asked about yet says its height on the next pass, and a title that runs on
    // to another page leaves nothing to go by.
    if inner == none or titled == none and all == none { break }
    if titled == none and left and not at-top and opens.label != <press-fit-told> { break }
    at-top = at-top or left
    if titled == none {
      // The title was left on the page before, or typst drew it over the part, on a cell's last
      // page with no room for them. What follows the part is not known, and is taken to be nothing.
      above += all - inner
    } else {
      above += titled.y - start.y
      if all == none or all - (titled.y - start.y) - inner > outer.value.pad.bottom + 0.1pt {
        need = above + inner + below + outer.value.pad.bottom
      }
    }
    // The first of a group of units goes under the title with its notes, or the title stays. Where
    // no page has room for the two, the unit breaks and the title goes, until one of its notes is
    // left behind. In another part, or in a list where the unit would fit but for its notes, typst
    // has no pass left to find that out, and the title stays at once.
    let grouped = notes != () and query(selector(<press-units-from>).after(first.location())
      .before(opens.location())) != ()
    let foot = if notes == () { 0pt } else { (_notes-printed(auto).foot)(notes) }
    // Under more than one title, typst has no pass left to find the group's note left behind.
    if (tabled and grouped and (over-me > 0pt or anyway != ())
      and over-me + need + foot > room) { stays = true }
    if grouped {
      if need + foot <= room {
        // One that typst set there without its note goes on by a block taller than what its page
        // has left, which has to fit the next, under the title and above the note: if it does
        // not, the title stays for good.
        let note = query(footnote.entry).find(e => e.note.location() == notes.first().location())
        let left = page-end - (top.y - _margin("top"))
        if (note != none and note.location().page() > notes.first().location().page()
          and left + above + foot > room) { return (heights: (), goes: false, stays: true) }
        break
      }
      let most = room - padded - outer.value.pad.top - outer.value.pad.bottom
      if inner + foot <= most or _round(me) != () or inner <= most and _listed(me) {
        goes = false
        break
      }
      let own = notes.map(f => f.location())
      if query(footnote.entry).any(e => e.note.location() in own
        and e.location().page() != e.note.location().page()) {
        return (heights: (), goes: false, stays: true)
      }
      break
    }
    let pad = outer.value.pad
    below += pad.bottom
    padded += pad.top + pad.bottom
    anyway.push(inner)
    (outer, start) = (opens, top)
    if (titled != none or not left) and need <= room {
      if need + foot <= room { break }
      // One no page has room for with its notes breaks anyway, so what opens it is what counts.
      if inner + foot > room - padded { continue }
      if not splits(notes.last(), opens.location(), to) { goes = false; break }
    }
    heights = anyway
  }
  (heights: heights, goes: goes and not stays, ..if stays { (stays: true) })
}

// _runs-on(made): a part that always breaks, as a callout does and any other given `breakable:
// true`, with its notes and under its title. `made` is as _fit takes it for a part with a title,
// and `gap` the one above the part, where that is its own. Where no page has room for its title
// and what opens its body, that breaks, as in a part _fit lets break.
//
// Nothing it holds is in a layout(), as it is in _fit: typst would set it all again each time it
// laid its page out. So the mark before the part says what room there is, and how tall the part is
// where one round it asks. Where none does, it is as tall as typst drew it, or not known.
#let _runs-on(made, gap: auto) = context {
  let me = here()
  let (whole, held, over) = (made(false, false), _is-held(), _titles-over())
  let (pad, text-size) = (_pad(whole), text.size)
  let (before, given) = _with-notes(me, whole, gap: gap)
  if gap != auto { given = (above: gap) + given }
  let last = if not held {
    query(selector(<press-fit-size>).or(<press-fit-told>).after(me)).find(m => m.value.of == me)
  }
  let tall = if last != none { _tall(last) }
  let told = tall != none and _told()(tall) == 1
  let heights = if told { _told-inner() } else if last != none { _opens(me).heights } else { () }
  // Whether a part round it asks how tall it is. Where typst drew it does not say that for sure: in
  // a table's cell, what it holds can run past its end.
  let asked = not held and if last == none { over > 0pt } else { _titles(me, _edge(last)) != () }
  place(left, layout(region => [#metadata((of: me, size: (
    if asked { measure(block(width: region.width, _held(whole))).height } else { auto },
    region.width, region.height)))<press-fit-from>]))
  before
  // Its marks stand in its own block, as far from its edges as its padding: a block more round it
  // would have typst keep all that the part asks of the document once again.
  let mark = metadata((of: me, size: (auto, none, none), pad: pad, down: pad.top,
    text: text-size))
  let (body, ..set-so) = made(true, true).fields()
  let part = block(..set-so, ..given, {
    if told [#mark<press-fit-told>] else [#mark<press-fit-size>]
    body
    [#metadata((of: me, down: -pad.bottom))<press-fit-foot>]
  })
  if heights != () { _let-break(part, heights, 1) } else if last == none and not held {
    let empty = measure(made(false, false, body: []), width: _notes-width(auto)).height
    _under-titles(over + empty - pad.top - pad.bottom, part)
  } else { part }
  _end(me)
}

// _fit(part, breakable, made): the block `made(breakable)` gives, where breakable is auto
// kept whole where it fits on a page and let break where it is taller than one, as a sheet's
// row is. A page's height is the height of the region it is laid out in; measured, as inside
// units(), the page has no end, and the block is kept whole. true and false are passed as they
// are.
//
// `titled` is whether the part has a title over its body, which `made(breakable, goes, body: …)`
// then sets with _over-body: `goes` is what _opens says of a part let break, and `body` the part's
// own unless it is given another.
//
// Its footnotes stay with it, and it fits on a page where they do too. typst sets the notes of all
// that fits a page first, and lays the page out again in the room they leave. A part that no longer
// fits then starts the next page and leaves its notes on the one before (typst/typst#5314), unless
// it is a block kept whole that stands in the page itself, which typst moves with them. A layout()
// is none, so one that holds notes, by typst's last pass, is set in such a block, and takes a
// heading before it along, as `_led` says, and every one of its notes, as `_pushed` does. Where
// `_pushed` says no page has room for it and its notes, it is let break, and tells its layout() so
// by _let-break: a function that held it would be new to typst. One taller than its page, kept
// whole by `false`, is in no such block: sticky at the end of a list, it stops the build
// (typst/typst#8915).
#let _fit(part, breakable, made, titled: false) = {
  assert(breakable in (auto, true, false),
    message: part + "(breakable:) takes auto, true or false; got " + repr(breakable))
  let made = if titled { made } else { (b, _) => made(b) }
  let broken(opens, inner: ()) = {
    let body = made(true, opens.goes)
    let heights = if inner != () { inner } else { opens.heights }
    if heights == () { body } else { _let-break(body, heights, 1) }
  }
  let opens(me) = if titled { _opens(me) } else { (heights: (), goes: false) }
  if breakable == true {
    return if titled { _runs-on(made) } else { made(true, false) }
  }
  let whole = made(false, false)
  context {
    let me = here()
    // In a block kept whole a part is kept whole too, and is not measured again.
    let held = _is-held()
    let (told, inner) = (_told(), _told-inner())
    let mine(name) = query(selector(name).after(me)).find(m => m.value.of == me)
    // typst takes a layout() whose function holds something new for another, and nothing in it has
    // a place yet, so the function finds the notes for itself.
    let notes() = {
      let end = if not held and query(footnote) != () { mine(<press-fit-end>) }
      if end == none { () } else { _notes(me, end.location()) }
    }
    let full(page, width) = _full(me, notes(), page, width)
    let over(height, width, page) = {
      let told = told(height)
      if told == 1 or told == 0 and _cut(me, height, page) { return true }
      let notes = notes()
      let page = full(page, width)
      if notes == () { return height > page }
      let tall = height + (_notes-printed(width).foot)(notes)
      if height > page or tall <= page { return height > page }
      // The last page of a table's cell is given as only what is on it, so it shows no room for the
      // notes of a part that has all it needs.
      let ends = _cell-ends(me, page)
      ends == none or tall > ends.last() - ends.first()
    }
    // Its height, its width and its page's height on the last pass. One that was held then was not
    // measured, and where it stood was the place of what held it, which says nothing of its own.
    let size = if notes() != () { mine(<press-fit-size>) }
    if size != none {
      let (height, width, page) = size.value.size
      size = if height != auto { (height, width, full(page, width)) }
    }
    let alone = size != none and not over(..size)
    let (before, given, _, parted) = if alone {
      let (from, notes) = (mine(<press-fit-from>), notes())
      _pushed(me, notes, ..size, cuts: true, part: whole,
        breaks: if from != none { _breaks(from.location().position(), me, notes, ..size) })
    } else { (none, (breakable: breakable == auto), 0pt, false) }
    // One no push keeps with its notes is let break, where it can be, and says so from here on.
    let parted = parted and breakable == auto
    if parted { (alone, before, given) = (false, none, (breakable: true)) }
    // On typst's first pass, before it has found the notes, a mark of another name says where that
    // is, for _opens alone: with _from's, _whole-on would go by notes that what the part holds has
    // yet to make room for. It is gone from the next pass on: a label before the part would stay
    // with it on the page before.
    if query(footnote) != () { _from(me) } else if (titled and breakable == auto
      and query(selector(<press-fit-size>).or(<press-fit-told>)) == ()) {
      place(left, [#metadata((of: me))<press-fit-early>])
    }
    if size != none and not alone { _whole-on(me) }
    before
    let (pad, text-size) = (_pad(whole), text.size)
    // What it holds is told nothing.
    set text(features: (PRSS: 0)) if "PRSS" in text.features
    show: it => if parted { _let-break(it, size.first(), 1) } else { it }
    block(.._bare, width: 100%, ..given, layout(region => {
      if held {
        let size = (auto, region.width, region.height)
        return ([#metadata((of: me, size: size, pad: pad))<press-fit-size>] + _held(whole)
          + [#metadata((of: me))<press-fit-foot>])
      }
      // Measured as it is drawn whole, or each part in it would measure what it holds again, for
      // each part round that.
      let size = (measure(block(width: region.width, _held(whole))).height, region.width,
        region.height)
      let (height, _, page) = size
      let told = told(height)
      let parted = told != 1 and _told()(height) == 1
      let tight = _tight(height, page)
      let breaks = told == 1 or breakable == auto and (parted or tight or over(..size))
      let opens = if breaks { opens(me) }
      let stays = if breaks and "stays" in opens { (stays: true) }
      let mark = metadata((of: me, size: size, pad: pad, text: text-size, ..stays))
      // One told to break says how tall it is, for _opens on the next pass, which would not tell it
      // so again without.
      if told == 1 { return [#mark<press-fit-told>] + broken(opens, inner: inner) }
      let said = [#mark<press-fit-size>]
      said
      let drawn = if breaks { broken(opens) } else { _held(whole) }
      // On the first pass, when no part has a mark yet. The title's height is the part's with
      // nothing in it, less the padding, which typst has taken off the page's already.
      if (breaks and titled
        and query(selector(<press-fit-size>).or(<press-fit-told>)) == ()) {
        let empty = measure(block(width: region.width, made(false, false, body: []))).height
        drawn = _under-titles(_titles-over() + empty - pad.top - pad.bottom, drawn)
      }
      if told != 0 { return drawn }
      if tight { return said + drawn }
      if breaks and (parted or _cut(me, height, page)) { _cut-mark(me, height) }
      _marked(me, height, page, drawn)
    }))
    if alone { _led-end }
    _end(me)
  }
}

// Tinted callout with a weighted edge where its lines start. Its label is kept with the body under
// it, so a page never ends on the label alone. The label's block is set at the label's own size, as
// a line of it would be, so the space under it is measured in that size and not the callout's. Its
// tone's shape goes before its label, or before its body where it has none, so its state reads on a
// grey printout as a chip's does; `shape` changes it, as chip(shape:) does. `caps: false` keeps its
// label's case.
#let callout(body, tone: "note", label: none, size: 1em, shape: auto, caps: true, fill: auto,
  stroke: (start: 3pt), inset: (x: 10pt, y: 8pt), label-size: sz.fine, label-weight: 700,
  label-tracking: 1.2pt, color: auto, gap: part-gap) = {
  let pair = tones.at(tone)
  let fill = if fill == auto { pair.at(1) } else { fill }
  let color = if color == auto { pair.at(0) } else { color }
  context {
    let presets = _presets()
    let pairs = _on-tint-in(presets, fill)
    let mark = _shaped("callout", tone, shape, pairs: pairs, color: color)
    let made(..how, body: body) = block(
      width: 100%, fill: _cal-in(presets, fill),
      stroke: _stroked-in(presets, stroke, color), inset: _sided(inset), _on-tint(presets, fill)[
        #let spacing = par.spacing
        #set par(spacing: gap)
        #if label != none [#text(size: label-size, block(sticky: true,
          [#mark#eyebrow(label, color: color, caps: caps, size: label-size, weight: label-weight,
            tracking: label-tracking)])) #v(3pt)]
        #text(size: size, _body(spacing, gap, [#if label == none { mark }#body]))
      ],
    )
    _runs-on(made)
  }
}

// Bordered panel — for grids where a tint would shout. Its label is kept with the body, as a
// callout's is, and `caps: false` keeps its case.
#let panel(body, label: none, color: slate, caps: true, fill: none, stroke: 0.6pt + rule-mid,
  inset: 10pt, radius: 1pt, label-size: sz.fine, label-weight: 700, label-tracking: 1.2pt,
  gap: part-gap) = context {
  let presets = _presets()
  let made(..how, body: body) = block(
    width: 100%, fill: _cal-in(presets, fill),
    stroke: _stroked-in(presets, stroke, rule-mid),
    inset: _sided(inset), radius: radius, _on-tint(presets, fill)[
    #let spacing = par.spacing
    #set par(spacing: gap)
    #if label != none [#text(size: label-size, block(sticky: true,
      eyebrow(label, color: color, caps: caps, size: label-size, weight: label-weight,
        tracking: label-tracking))) #v(4pt)]
    #_body(spacing, gap, body)
  ])
  _runs-on(made)
}

// Each signal word's panel, its letters' colour and style, and whether the safety alert symbol goes
// before it, as ANSI Z535.4-2011 gives them, 7.2 and 8.1.1.
#let _signals = (
  danger: (panel: safety-red, letters: white, style: "normal", alert: true),
  warning: (panel: safety-orange, letters: black, style: "normal", alert: true),
  caution: (panel: safety-yellow, letters: black, style: "normal", alert: true),
  notice: (panel: safety-blue, letters: white, style: "italic", alert: false),
)

// The safety alert symbol: an equilateral triangle in `fill`, the letters' colour, round an
// exclamation mark in `mark`, the panel's. It is drawn and not a character, so its mark is the
// panel's colour whatever is behind it. It stands on the letters' baseline and is taller than
// they are, as Z535.4's 6.3 has it, its corners rounded by `c`. Its pieces are placed from the left,
// where place() would set them from the right in a script read that way, and part them.
#let _alert(fill, mark) = context {
  let h = 1.25 * measure(text(top-edge: "cap-height", bottom-edge: "baseline")[X]).height
  let c = 0.12 * h
  // The apex as drawn is lower than the triangle's own by what its corner's curve takes off, and
  // each foot further in.
  let tall = h + c * calc.sqrt(3) / 4
  let half = tall / calc.sqrt(3)
  let (up, foot) = (c * calc.sqrt(3) / 2, c / 3)
  let (x, y) = (-foot, h - tall)
  box(width: 2 * (half - foot), height: h, {
    place(top + left, curve(fill: fill, stroke: none,
      curve.move((x + c, h)),
      curve.quad((x, h), (x + c / 2, h - up)),
      curve.line((x + half - c / 2, y + up)),
      curve.quad((x + half, y), (x + half + c / 2, y + up)),
      curve.line((x + 2 * half - c / 2, h - up)),
      curve.quad((x + 2 * half, h), (x + 2 * half - c, h)),
      curve.close()))
    let (mid, w) = (x + half, 0.14 * h)
    place(top + left, polygon(fill: mark, stroke: none, (mid - w / 2, 0.32 * h),
      (mid + w / 2, 0.32 * h), (mid + 0.3 * w, 0.68 * h), (mid - 0.3 * w, 0.68 * h)))
    place(top + left, dx: mid - w / 2, dy: 0.75 * h, circle(radius: w / 2, fill: mark, stroke: none))
  })
}

// A safety message: what a hazard can do and how to avoid it, under the signal word that says how
// grave it is, in the panel ANSI Z535.4 gives the word, so a reader who knows it from a label on a
// machine reads the same thing here. `signal` is "danger", a hazard that will kill or seriously
// injure if it is not avoided; "warning", one that could; "caution", one that could injure less; or
// "notice", what matters and is no hazard to a person, damage to a thing among it, which has no
// alert symbol. A state is a tone's, callout()'s, and never a signal word's. The word reads in grey
// too, and its letters are 1.5 times the message's, as 8.2.3 has them. `color` is the panel's and
// the border's; `symbol` is what goes before the word: auto, the alert symbol where the word takes
// one; none; or content of the document's own.
#let safety-message(signal, body, symbol: auto, caps: true, size: 1em, color: auto, fill: white,
  stroke: 1pt, inset: (x: 8pt, y: 7pt), label-fill: auto, label-size: 1.5em, label-weight: 700,
  label-style: auto, label-tracking: 0.6pt, label-inset: (x: 8pt, y: 5pt), breakable: auto,
  words: (danger: [Danger], warning: [Warning], caution: [Caution], notice: [Notice])) = {
  assert(type(signal) == str and signal in _signals, message: "safety-message(signal) expects "
    + _signals.keys().map(repr).join(", ", last: " or ") + "; got " + repr(signal))
  assert(symbol in (auto, none) or type(symbol) == content,
    message: "safety-message(symbol:) takes auto, none or content; got " + repr(symbol))
  let word = _words("safety-message", words, .._signals.keys()).at(signal)
  let given = _signals.at(signal)
  let color = if color == auto { given.panel } else { color }
  let letters = if label-fill == auto { given.letters } else { label-fill }
  let style = if label-style == auto { given.style } else { label-style }
  context {
    let presets = _presets()
    let panel = _cal-in(presets, color)
    let mark = if symbol != auto { symbol } else if given.alert { _alert(letters, panel) }
    _fit("safety-message", breakable, b => block(width: 100%, breakable: b,
      fill: _cal-in(presets, fill), stroke: _stroked-in(presets, stroke, color), {
        set text(size: size)
        block(width: 100%, fill: panel, inset: _sided(label-inset), below: 0pt,
          sticky: true,
          _on-tint(presets, color, text(size: label-size, weight: label-weight, style: style,
            fill: letters)[#if mark != none [#mark#h(0.4em)]#eyebrow(word, color: letters,
              caps: caps, size: 1em, weight: label-weight, tracking: label-tracking)]))
        block(width: 100%, inset: _sided(inset), above: 0pt, _on-tint(presets, fill, body))
      }))
  }
}
// A template installs code for every block, so a document's own rule for one block, above,
// runs first and code then meets the same block again. It marks what it holds, and leaves a
// block already inside a code alone: the document's choice stands, and the block is boxed once.
#let _in-code = state("press-in-code", false)
// A line wider than its block wraps: it copies with a break in it, and on paper it reads as two
// lines. Each one leaves a mark, which check fails on: its page and how it starts. Placed, so the
// measuring takes no room on the page.
#let _wraps(body) = if body.func() == raw {
  place(layout(size => for l in body.lines {
    if measure(l).width > size.width {
      let start = l.text.replace(regex("[\\s\"\\\\]+"), " ").trim()
      let cs = start.clusters()
      let start = if cs.len() > 40 { cs.slice(0, 40).join() + "…" } else { start }
      [#metadata("press-code-wrap " + str(here().page()) + " " + start)]
    }
  }))
}
#let code(body, breakable: auto, fill: paper-tint, stroke: 0.6pt + rule-mid,
  inset: (x: 7pt, y: 6pt), radius: 1.5pt) = context if _in-code.get() { body } else {
  let presets = _presets()
  _fit("code", breakable, b => block(
    width: 100%, fill: _cal-in(presets, fill), stroke: _stroked-in(presets, stroke, rule-mid),
    inset: _sided(inset), radius: radius, breakable: b,
    _on-tint(presets, fill,
      { _in-code.update(true); _wraps(body); body; _in-code.update(false) }),
  ))
}

// A piece of text with a straight quote in it, its quotes made smart, so typst curls each as it
// does one typed in markup; a piece with none is shown as it is. Every template shows its text
// with it. A quote typed in markup is a smart quote already and never reaches it, so it turns
// only a string's quotes, and an escaped one's. It rebuilds the whole piece, never the quote
// alone: what a show rule puts in is set apart from the text around it, and a rule on the quote
// would lose the kerning on either side of it.
#let _curl(it) = {
  if not ("'" in it.text or "\"" in it.text) { return it }
  let parts = ()
  let run = ""
  for c in it.text.clusters() {
    if c in ("'", "\"") {
      parts.push(run)
      run = ""
      parts.push(smartquote(double: c == "\""))
    } else { run += c }
  }
  parts.push(run)
  parts.join()
}

// Links that work on a screen and on paper, in the one PDF. Every template installs it, as it
// installs `code`, and a document without one installs it:
//
//   #show link: link-note
//
// The text is coloured AND underlined, so it still reads as a link from a greyscale printer,
// and it still clicks. Where the page would hide the address, it goes in a footnote, as books
// print it: unobtrusive on a screen, and on paper the reader can still type it. The scheme
// (https://, http://, mailto:) and a trailing slash are left off, since a browser supplies
// them. No footnote when the text already is the address, or when the link goes to a place
// in the same document. In a page's header or footer, where typst sets no footnote and prints
// only its number, the address follows the text in parentheses, so it prints on every page the
// furniture does.
//
// `fill` is the link's colour, and `stroke` its underline, drawn in the link's colour unless it
// names its own, `offset` below the text; `stroke: none` draws none. `note: false` prints the
// link alone, its address neither footnoted nor in parentheses. Under a template, which installs
// it, a rule of the document's own draws its links otherwise:
//
//   #show link: link-note.with(note: false)
//
// Keep links out of headings once a document has an outline: the contents repeat the
// heading, and its footnote with it, so the address is noted twice.
// How far down its page the header ends and the footer starts, the top margin's foot and the
// bottom one's top. A page whose height follows its content has no bottom to measure from, and is
// taken to have neither: none.
#let _furniture() = {
  let height = _page-size().last()
  if height != auto { (header: _margin("top"), footer: height - _margin("bottom")) }
}

// Whether what is in context sits in its page's header or footer. On typst's first pass nothing has
// a place, and typst gives the paper's top corner for one: it is taken to be in the text, where most
// is.
#let _in-furniture() = {
  let furniture = _furniture()
  if furniture == none { return false }
  let (x, y, ..) = here().position()
  if x == 0pt and y == 0pt { return false }
  y < furniture.header or y > furniture.footer
}

// A link's address as every part of press's prints it, without its scheme or a trailing slash.
#let _printed(address) = {
  for prefix in ("mailto:", "https://", "http://") {
    address = address.trim(prefix, at: start, repeat: false)
  }
  address.trim("/", at: end, repeat: false)
}

// A template installs link-note for every link, so a document's own rule for links runs first
// and link-note then meets the same link again. It marks what it holds, as code does, and leaves
// a link already inside a link-note alone: the document's choice stands, and the link is drawn
// once.
#let _in-link = state("press-in-link", false)

#let link-note(it, fill: slate, stroke: 0.5pt, offset: 1.6pt, note: true) = {
  // The address as it prints, and whether the link's text already is it.
  let (address, bare) = (none, false)
  if type(it.dest) == str {
    address = _printed(it.dest)
    let body = if it.body.has("text") { it.body.text.trim("/", at: end, repeat: false) }
    bare = body in (it.dest.trim("/", at: end, repeat: false), address)
  }
  // An address keeps its quotes straight where it prints, so it works when copied.
  let straight(address) = { set smartquote(enabled: false); address }
  context if _in-link.get() { it } else {
    let line = _stroked(stroke, fill)
    let coloured = text(fill: fill, { _in-link.update(true); it; _in-link.update(false) })
    let shown = if line == none { coloured }
      else { underline(stroke: line, offset: offset, coloured) }
    if bare { straight(shown) } else if address == none or not note { shown }
    else if _in-furniture() [#shown (#straight(address))]
    else { shown + footnote(straight(address)) }
  }
}

// The rules every template applies to all it sets, the same in each since none is a kind of
// document's own: the document's title and author, the calibration, the shape each state draws,
// the paragraph before a signature kept on its page, code in press's mono face and a block of it
// drawn by code(), equations in the math face, a string's quotes curled as markup's, and a link
// drawn by link-note. A template applies it after its page, so its own rules come after these.
//
//   show: _house.with(title: title, author: writer.meta, calibration: calibration,
//     shapes: shapes)
#let _house(title: none, author: (), calibration: calibration, shapes: shapes, body) = {
  set document(title: title, author: author)
  // The shape each state draws, which every part that shows one reads.
  _shapes-state.update(_shapes(shapes))
  // The calibration, applied to all the template sets: its inks, its strokes and its bands.
  show: _calibrate.with(calibration)
  // The paragraph before a signature, kept on its page.
  show par: _signed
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
  body
}

// Numbered entry: marker, title, explanation. Kept whole where it fits on a page, and let break
// where it is taller than one; `breakable` is as code()'s.
#let item(n, title, body, color: slate, size: 1em, breakable: auto, weight: 700,
  body-indent: 5pt, below: 6pt, gap: part-gap) = context _fit("item",
  breakable, titled: true, (b, goes, body: body) => block(width: 100%, breakable: b,
    inset: (bottom: below))[
  #let spacing = par.spacing
  #set par(spacing: gap)
  #block(.._over-body(gap, goes))[
    #text(size: size, weight: weight, fill: color)[#n]
    #h(body-indent)
    #text(size: size, weight: weight)[#title]
    #parbreak()
  ]
  #v(2pt)
  #text(size: size, _body(spacing, gap, body))
])

// Numbered steps, as one list: each step's number, its title beside it, and its body under the
// title, numbered from `start`. Each step is (title, body), or (title, body, color) for one in a
// colour of its own, warn for the step a mistake ruins; `color` is every other step's. They are
// typst's own numbered list, so a tagged PDF marks them as one, and a screen reader finds the
// list and moves from step to step; item() is one numbered entry on its own. Each step is kept
// whole where it fits on a page, and let break where it is taller than one; `breakable` is as
// code()'s.
//
//   #steps(([Shut the water off], [Turn the valve at the street a quarter turn.]),
//     ([Open the box], [Lift the lid with the hook end of the key.], warn))
#let steps(..given, color: slate, size: 1em, start: 1, breakable: auto, weight: 700,
  body-indent: 5pt + 0.25em, spacing: 0.8em + 6pt, gap: part-gap) = {
  let given = _positional("steps", given)
  assert(given.len() > 0 and given.all(s => type(s) == array and s.len() in (2, 3)),
    message: "steps() takes its steps as (title, body), or (title, body, color), one or more")
  let colors = given.map(s => s.at(2, default: color))
  enum(start: start, indent: 0pt, body-indent: body-indent, spacing: spacing, tight: false,
    numbering: n => text(size: size, weight: weight, fill: colors.at(n - start))[#n],
    ..given.map(s => context _fit("steps", breakable, titled: true,
      (b, goes, body: s.at(1)) => block(width: 100%, breakable: b)[
      #let spacing = par.spacing
      #set par(spacing: gap)
      #if not _left-out(s.at(0)) {
        text(size: size, weight: weight, block(.._over-body(gap, goes), s.at(0) + parbreak()))
      }
      #v(2pt)
      #text(size: size, _body(spacing, gap, body))
    ])))
}

// a → b → c, for pipelines, in the direction the language is read: from right to left in Hebrew,
// each arrow pointing on to the next.
#let flow(..steps, stroke: 0.6pt + rule-mid, inset: (x: 9pt, y: 6pt), radius: 1pt, size: 1em,
  arrow-fill: ink-faint) = align(center)[
  #context box(inset: _sided(inset), stroke: _stroked(stroke, rule-mid), radius: radius)[
    #let steps = _positional("flow", steps)
    #let arrow = if _dir() == rtl { sym.arrow.l } else { sym.arrow.r }
    #text(size: size, steps.join(_between(text(fill: arrow-fill, arrow), ..steps)))
  ]
]

// The note at a document's end about the document itself: where its facts came from and when
// they were read, what it was made from, how it is kept. Not the build's stamp, which updated()
// prints: a colophon says what the document's writer knows of it.
#let colophon(body, size: sz.micro, fill: ink-faint, style: "italic",
  rule-stroke: 0.5pt + rule-hair, gap: part-gap) = {
  // The hairline is a sticky block, which typst keeps with the words after it, so a page never
  // ends on the rule alone. The gap under it is the part's own, as inside every other part. With
  // no rule the block is empty, and only sets the words apart from the paragraph before them.
  let rule = _rule(rule-stroke, rule-hair)
  block(sticky: true, below: if rule == none { 0pt } else { gap }, if rule != none {
    v(4pt) + rule + v(2pt)
  })
  text(size: size, fill: fill, style: style)[#body]
}

// A note set under an entry later, beside what it amends rather than over it: a revisit, a
// retelling, a correction to a record that keeps what was first written. Its label and date stay
// on the page with its body, so a page never ends on them alone. `label` says what kind of note
// it is, `color` draws its edge and label, and `caps: false` keeps its case. Its label is
// sz.fine, or the size of the text around it where that is smaller, as in a sheet's cell, so it
// never outweighs the entry it is under.
//
//   #addendum([2026-10-15 21:11], label: [Retold])[What was told the second time.]
#let addendum(date, body, label: [Later], color: ink-faint, caps: true,
  stroke: (start: 0.6pt), inset: (start: 0.8em), label-weight: 700, label-tracking: 1.2pt,
  body-fill: ink-soft, gap: part-gap) = context {
  let made(..how, body: body) = block(
    width: 100%, inset: _sided(inset), stroke: _stroked(stroke, color),
  )[
  #let spacing = par.spacing
  #set par(spacing: gap)
  #block(sticky: true, below: 0.75em, context eyebrow(
    [#label#_between([·], label, date)#date], color: color, caps: caps,
    size: calc.min(sz.fine, text.size), weight: label-weight, tracking: label-tracking))
  #text(fill: body-fill, _body(spacing, gap, body))
]
  _runs-on(made, gap: 0.9em)
}

// The sources a document cites by number, and the numbered list of them where they close it. A
// source is given once, in `sources()`, by its key, its title and its address, and numbered in
// the order given, across the document: a second list's numbers go on from the first's, so a
// marker's number is the one its source prints with, wherever the list is. `src()` prints the
// numbers of the keys it names, small and faint, so a sentence reads past them. A key no
// `sources()` gives, or one given twice, in one list or in two, is a compile error naming it.
// The list prints at `size`, `across` columns `gutter` apart, a source to a line: its number,
// its title and its address, printed as link-note prints one, without `https://` or a trailing
// slash, so it reads and types from paper, while its link holds it whole. An address of `none`
// prints the title alone. `label` heads the list, set as a panel's label is, `gap` above the list,
// and stays on the page with the list's first line; `caps: false` keeps its case.
//
//   Most of the county's wells were tested in the spring #src("wells", "survey").
//
//   #sources(label: [Sources],
//     ("wells", [Sam Example, Well testing in the county, 2025], "https://example.org/wells/2025"),
//     ("survey", [County Water District, Groundwater survey, 2026], none),
//   )
#let src(..keys, size: sz.micro, fill: ink-faint) = context {
  let keys = _positional("src", keys)
  assert(keys.len() > 0, message: "src() needs the key of a source")
  let given = query(<press-source>).map(m => m.value)
  let ns = keys.map(k => {
    let i = given.position(g => g == k)
    assert(i != none, message: "src(): no sources() gives the key " + repr(k))
    i + 1
  }).dedup().sorted()
  text(size: size, fill: fill)[[#ns.map(str).join(", ")]]
}

#let sources(..entries, label: none, color: slate, caps: true, label-size: sz.fine,
  label-weight: 700, label-tracking: 1.2pt, gap: part-gap, size: sz.micro, across: 2, gutter: 10pt) = {
  let entries = _positional("sources", entries)
  for e in entries {
    assert(type(e) == array and e.len() == 3 and type(e.at(0)) == str,
      message: "sources() takes each source as (key, title, address); got " + repr(e))
  }
  let keys = entries.map(e => e.at(0))
  for k in keys { [#metadata(k)<press-source>] }
  // Each key is given once in the document, so the first's place among every list's keys is
  // how many sources come before this list's.
  context {
    let given = query(<press-source>).map(m => m.value)
    for k in keys {
      assert(given.filter(x => x == k).len() == 1, message: "sources(): the key " + repr(k)
        + " is given twice")
    }
    let before = if keys.len() > 0 { given.position(g => g == keys.first()) } else { 0 }
    // The label is a sticky block, which typst keeps with the list's first line, so a page never
    // ends on it alone. It is set at its own size, so the gap under it is measured in that size.
    if label != none {
      text(size: label-size, block(sticky: true, below: gap,
        eyebrow(label, color: color, caps: caps, size: label-size, weight: label-weight,
          tracking: label-tracking)))
    }
    set text(size: size)
    let lines = for (i, (_, title, url)) in entries.enumerate() {
      [#(before + i + 1). #title#if url != none [#_between([·], title)#link(url,
        _printed(url))] \ ]
    }
    if across == 1 { lines } else { columns(across, gutter: gutter, lines) }
  }
}

// A value the document prints without having read it from a source, marked by its `kind`, so that
// on paper it never reads like the values around it that were:
//
//   "open"      what only the document's owner can supply, left to fill in: an account number, a
//               figure, a date. Red and bold, so it cannot go out unnoticed.
//   "missing"   what the document does not have and no one will supply, printed where it would
//               stand, since a blank there reads as none. Faint and italic, apart from the values
//               around it.
//   "estimate"  a figure printed but guessed: a price estimated for a category, a size judged by
//               eye. The figure, then a word that says so, both in amber and bold: the colour is
//               lost on a grey printout, and the word is not.
//
// The kind is what the audit reads. It says how many open items remain ("2 open items") and how
// many estimates a document prints, and fails for neither, since a draft carries them; a missing
// value it leaves alone, as nothing is left to do. An item is counted once, however many times it
// prints: in a heading and a contents list, in a table's head on each of its pages, or in every
// page's header. How each kind looks is only its default:
// `color`, `weight` and `style` change it, and `words` the word an estimate prints.
//
//   Account #unsourced[number from the statement].
//   Milkings per day: #unsourced(kind: "missing")[not recorded].
//   Feed, per bag: #unsourced(kind: "estimate")[\$18.00].
//
// A document that marks one kind often names it once:
//
//   #let est = unsourced.with(kind: "estimate")
#let _unsourced = (
  open: (fill: bad, weight: 700),
  missing: (fill: ink-faint, style: "italic"),
  estimate: (fill: warn, weight: 700),
)
#let unsourced(
  body, kind: "open", color: auto, weight: auto, style: auto, words: (estimate: [estimate]),
) = {
  // An unknown kind fails rather than falling through to one that looks deliberate.
  assert(type(kind) == str and kind in _unsourced,
    message: "unsourced(kind:) expects \"open\", \"missing\" or \"estimate\"; got " + repr(kind))
  let word = _words("unsourced", words, "estimate").estimate
  let look = _unsourced.at(kind)
  for (key, value) in (fill: color, weight: weight, style: style) {
    if value != auto { look.insert(key, value) }
  }
  // The kind, which the audit counts, then what tells it one item in a page's header or footer
  // from one in each page's text: the item's words, and where on its page the header and footer
  // are. The audit reads where the item sits: here, reading it would tie every part that measures
  // an item to where the item lands, and typst can give up without settling the two.
  [#metadata("press-" + kind)<press-mark>#context [#metadata((
    kind: kind, words: repr(body), furniture: _furniture()))<press-item>]<press-mark>#text(..look,
    if kind == "estimate" [#body #context _hold(body, word)#word] else { body })]
}

// A number with its whole part grouped by thousands, from four digits, so a figure read at a
// glance is not misread: 3465 prints 3,465, and decimal("1234567.50") prints 1,234,567.50. Its
// decimals are the digits typst prints, and its sign is typst's minus. It takes an int, a
// float or a decimal; a figure read from data as text is converted first, `num(int(row.cows))`.
// A sum of money is a decimal, `num(decimal(row.amount))`: typst prints a float in its shortest
// form, so 12480.50 read as a float prints 12,480.5, and a sum of floats can print
// 0.30000000000000004, where a decimal keeps its places through arithmetic. In TOML or JSON,
// where a number with cents is a float, write the sum as a string. A figure is kept whole, so a
// line never breaks inside it and a reader never sees two numbers.
//
// Both its marks are its words, since a mark that groups in one country sets decimals off in
// another: `words: (thousands: [.], decimal: [,])` prints 1.234.567,50, and a thin space groups as
// NIST SP 811 groups digits, `(thousands: [#sym.space.thin], decimal: [.])`. One mark for both
// stops the build, as 1.234.567.50 can be read as another number.
//
//   #sheet((1fr, auto), ([Dairy], [Cows]), [North], num(3465), [South], num(12480))
#let num(n, words: (thousands: [,], decimal: [.])) = {
  assert(type(n) in (int, float, decimal),
    message: "num() takes an int, a float or a decimal; got " + repr(n))
  let (thousands, decimal: point) = _words("num", words, "thousands", "decimal")
  // Each mark by its text, so "." and [.] are one mark.
  let as-text(mark) = [#mark].at("text", default: mark)
  assert(as-text(thousands) != as-text(point),
    message: "num(words:) takes one mark for thousands: and another for decimal:; got "
      + repr(thousands) + " for both")
  let s = str(n)
  let sign = if s.starts-with("\u{2212}") { "\u{2212}" } else { "" }
  let (whole, ..decimals) = s.slice(sign.len()).split(".")
  assert(whole.match(regex("^[0-9]+$")) != none,
    message: "num() groups the digits typst prints, and it prints " + s)
  let digits = whole.clusters()
  let groups = ()
  let end = digits.len()
  while end > 0 {
    groups.insert(0, digits.slice(calc.max(0, end - 3), end).join())
    end -= 3
  }
  // A figure is written left to right in every language, its sign before it. The direction is given
  // inside its box: typst takes a line's from what fills it, and a figure alone in a sheet's cell
  // would stand at the cell's other side.
  box(text(dir: ltr)[#sign#groups.join(thousands)#if decimals.len() > 0 [#point#decimals.join()]])
}

// When the page's content last changed, as tools/stamp.sh stamps it.
// A rebuild that changes nothing on the page keeps the old time, so a newer time than the
// copy on the shelf means reprint, and the same time means that copy is current. Put it in
// the footer, where every page carries it: a page parted from its stack still says which
// edition it is. Built without tools/stamp.sh -- typst watch, a bare typst compile -- there is
// no stamp, and it says so rather than inventing one.
#let updated(words: (updated: [updated], unstamped: [not stamped (built without press's stamp.sh)])) = {
  let w = _words("updated", words, "updated", "unstamped")
  let s = sys.inputs.at("press-updated", default: none)
  if s == none { return w.unstamped }
  // A stamp is written left to right in every language, as a figure is, after its word as the page
  // is read. In a line read right to left typst would part its date from its time, and after
  // Arabic letters turn the date about, 27-12-2026.
  [#w.updated #context { _hold(w.updated); if _dir() == rtl { sym.lrm } }#s]
}

// A page's head, so a page opened anywhere in a long document says which section it is in: the name
// of the section the page opens in where the line starts, `meta` where it ends, as far from it as
// title-block() keeps its own, and a rule beneath. A section is a level-1 heading, `= Safety`, and
// a page opens in one that starts at its top, or else in the last to start before it. One is at the
// top within a line and a half of it, so a heading its own rule draws lower on the page is taken
// for one that starts partway down. A page that title-block() prints on says what it is there, and
// has no running head; one before the first section has `meta` alone, or nothing where there is
// none. An item in the name is counted in the heading, and one in `meta` once, though each page
// prints it.
//
//   #show: brief.with(title: [Operator manual], header: running-head(meta: [v1.4.0]))
#let running-head(meta: none, color: slate, size: sz.fine, weight: 700, fill: ink-soft,
  meta-size: sz.fine, meta-fill: ink-soft, rule-stroke: 0.5pt, gap: 2pt,
  gutter: sides-gap) = context {
  let here-page = here().page()
  if query(<press-title-block>).any(h => h.location().page() == here-page) { return }
  let sections = heading.where(level: 1)
  let next = query(selector(sections).after(here())).at(0, default: none)
  let opens = next != none and next.location().page() == here-page and {
    next.location().position().y < _margin("top") + 1.5 * text.size
  }
  let own = if opens { next } else {
    query(selector(sections).before(here())).at(-1, default: none)
  }
  if own == none and meta == none { return }
  block(width: 100%, {
    set par(spacing: gap)
    // Its rule sits under the line's descenders, by the part's own gap.
    set text(bottom-edge: "descender")
    _sides(text(size: size, weight: weight, fill: _cal(fill), if own != none { _again(own.body) }),
      text(size: meta-size, fill: _cal(meta-fill), meta), gutter)
    _rule(rule-stroke, color)
  })
}

// The counts of a document's pages, one for each time their numbering starts again, so a page in
// one says the total of its own: the page a count's first footer is on and its number, and the
// same of its last. Each page's footer adds its page, and a number that does not climb from the
// page before starts another count.
#let _counts = state("press-counts", ())
#let _count-page() = {
  let (number, page) = (counter(page).get().first(), here().page())
  _counts.update(counts => {
    let last = counts.at(-1, default: none)
    if last != none and last.last-page == page { return counts }
    if last != none and number > last.last {
      return counts.slice(0, -1) + (last + (last: number, last-page: page),)
    }
    counts + ((first: number, first-page: page, last: number, last-page: page),)
  })
}

// A page's number as the page's own `numbering` sets it, as typst's own footer does: "i" prints ii,
// "1 / 1" and "1 of 1" print the total after it, and a function is given both. A page with no
// numbering prints as "1 / 1" does. `total` is a function, called only where the total prints.
#let _numbered(number, total) = {
  let shown = if page.numbering == none { "1 / 1" } else { page.numbering }
  // A pattern of one number, given two, repeats it for the second: "i" would set 2 of 5 as iiv.
  // With another added after a mark, two numbers reach the mark only where the pattern has one.
  if type(shown) == str and "\u{0}" in numbering(shown + "\u{0}1", 1, 1) {
    return numbering(shown, number)
  }
  numbering(shown, number, total())
}

// The number of the last page in this page's count. It is typst's total for the last count, and
// for one before it the number of its last page, which may have no footer: the pages between its
// last footer and the next count's first page are its own, that page taken for page 1 where the
// next count's first footer comes after it.
#let _page-total() = {
  let here-page = here().page()
  let counts = _counts.final()
  let own = counts.position(c => c.first-page <= here-page and here-page <= c.last-page)
  if own == none or own == counts.len() - 1 { return counter(page).final().first() }
  let (count, next) = (counts.at(own), counts.at(own + 1))
  count.last + calc.max(0, next.first-page - calc.max(1, next.first) - count.last-page)
}

// A page's footer, so a page parted from the rest still says what it is and which edition: the
// document's title, and its status where it has one, where the line starts; updated() and the
// page's number where it ends, as far from them as title-block() keeps its meta from its title,
// however long the title. The number is set as the page's own `numbering` sets it, "1 / 1" for the
// page of the total, and the total is its own count's, where the numbering starts again. The title
// is the one the document names itself with, set document(title:) or a template's title, as
// title-block() names it. `edition` is what it says of the edition: none leaves it out, and
// updated(words: …) says it in other words. A title marked with unsourced() counts once: typst's
// title() with the document's own title counts it, or title-block(), or with neither, the footer on
// the first page that has one. A status marked with it counts once too, on the first page with a
// footer.
//
//   #set page(..card, footer: footer(status: [draft]))
#let footer(status: none, edition: updated(), size: sz.micro, fill: ink-faint,
  gutter: sides-gap) = context {
  set text(size: size, fill: _cal(fill))
  // Tells the document's start, and the footers after this one, the title's marks are counted.
  [#metadata(none)<press-footer>]
  // Ahead of the footer's text: within a line it would part the line's text in two.
  _count-page()
  let footers = query(<press-footer>)
  let first = footers.len() > 0 and footers.first().location().page() == here().page()
  let counts = first and query(<press-title-block>).len() == 0 and not _titled()
  let named = if counts { document.title } else { _again(document.title) }
  grid(columns: (1fr, auto), column-gutter: gutter,
    align(start)[#named#if status != none [#_between([·], document.title,
      status)#if first { status } else { _again(status) }]],
    align(end)[#if edition != none [#edition#_between([·], edition)]#_numbered(
      counter(page).get().first(), _page-total)])
}


// What the document did not set: a scanned form, an embedded PDF page, placed as it is. The
// audit leaves it out. check compiles the document a second time with every scan hidden, its
// space kept, and reads that copy for fonts, text on text and ink near the edge: a scan's own
// fonts, text layer and full-bleed ink are not findings, and whatever the document sets over
// it is audited as usual.
//
//   #place(top + left, scan(image("form.pdf", width: 100%, height: 100%)))
#let scan(body) = if sys.inputs.at("press-scans", default: none) == "hidden" { hide(body) } else { body }


// The measuring grid form(probe:) draws over its page, for reading where each blank is: a line
// every step, every fourth one heavier, and where two heavy lines cross, that point's x and y in
// points, as place() takes them. In the blue a layout guide is drawn in, over the blank and the
// answers both, so an answer can be checked against its blank. It is a scan(), so the audit
// leaves it out, and the audit fails while it is on.
#let _probe(step) = place(top + left, layout(size => {
  let step = step.to-absolute()
  assert(step > 0pt, message: "form(probe:) takes a step greater than zero: probe: 18pt")
  let guide = rgb("#4aa8d8")
  let (nx, ny) = (int(size.width / step), int(size.height / step))
  for i in range(nx + 1) {
    place(top + left, dx: i * step, line(angle: 90deg, length: size.height,
      stroke: if calc.rem(i, 4) == 0 { 0.6pt + guide } else { 0.3pt + guide.transparentize(50%) }))
  }
  for j in range(ny + 1) {
    place(top + left, dy: j * step, line(length: size.width,
      stroke: if calc.rem(j, 4) == 0 { 0.6pt + guide } else { 0.3pt + guide.transparentize(50%) }))
  }
  let pt(v) = str(calc.round(v.pt(), digits: 2))
  for i in range(0, nx + 1, step: 4) {
    for j in range(0, ny + 1, step: 4) {
      place(top + left, dx: i * step + 1pt, dy: j * step + 1pt,
        text(font: face-mono, size: 5pt, fill: guide.darken(40%), [#pt(i * step), #pt(j * step)]))
    }
  }
}))

// FILLING IN A FORM: a flat PDF form, or a scan of one, its blanks filled in. Each page of it is a
// form(): the blank's own page, its size and edge to edge whatever the document's preset, with none
// of the document's header, footer, background or foreground, since with no margin a header and a
// footer still print, at the paper's edges. The blank is a scan() and the answers go over it. An
// answer is typst's own place(dx:, dy:), measured from the page's top-left corner as a ruler would:
// the point is the answer's own top-left, where its capitals begin, or its top-right in a language
// read right to left, so the text hangs below it, and an answer meant to stand on a blank's line
// goes above the line by its capitals' height, about seven tenths of its text size. In a box with a
// width, a long answer wraps inside it. tick() marks a box, centred on the point given. The
// document makes the image, so its path is the document's own: a path handed to a part of press's
// is read from press's folder. Given probe: and a step, form() draws a measuring grid over its page
// for reading where each blank is, and the audit fails while it is on.
//
//   #form(image("application.pdf", page: 2))[
//     #place(dx: 72pt, dy: 144pt)[Jane Doe]
//     #place(dx: 380pt, dy: 144pt, box(width: 120pt)[an answer longer than its blank])
//     #tick(96pt, 210pt)
//   ]
#let form(blank, probe: none, body) = {
  assert(probe == none or type(probe) == length,
    message: "form(probe:) takes none, its default, or the grid's step as a length: probe: 18pt")
  std.page(width: auto, height: auto, margin: 0pt,
    header: none, footer: none, background: none,
    foreground: if probe != none { scan(_probe(probe)) },
    { block(scan(blank)); place(top + left, body); if probe != none { metadata("press-probe") } })
}

#let tick(x, y, weight: 700) = place(top + left, dx: x, dy: y,
  place(center + horizon, text(weight: weight, top-edge: "cap-height", bottom-edge: "baseline")[X]))


// The writer's name, from the document's author. Called in context; `what` names the document
// that needs it, for the message when no author is set.
#let _writer(what: "a letter") = {
  // A template's author, as given. The template counted a name marked with unsourced() where it
  // started, so the name prints here again.
  let given = query(<press-author>)
  if given.len() > 0 and given.first().value.len() > 0 {
    given.first().value.map(_again).join(", ")
  } else {
    assert(document.author.len() > 0,
      message: what + " takes its writer from set document(author: \"…\"); set it once at the top")
    document.author.join(", ")
  }
}
