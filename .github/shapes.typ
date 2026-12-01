// shapes.typ — the shape each state draws, for .github/shapes.sh. --input template= names the
// template, and --input shapes= what it is given: nothing, so press's `shapes` (own), or
// (ok: "circle", bad: "diamond", note: "triangle") (given), which leaves warn out to keep press's;
// or shapes it must refuse, a tone it does not have (tone), a shape it does not draw (shape), or
// a shape alone (bare). Each case is a page of its own, and records <shape-case>: its page, its
// name and the shape it must draw, or none.
#import "/lib.typ": *

#let template = sys.inputs.at("template", default: "brief")
#let given = (
  own: (:),
  given: (shapes: (ok: "circle", bad: "diamond", note: "triangle")),
  tone: (shapes: (oops: "circle")),
  shape: (shapes: (ok: "star")),
  bare: (shapes: "circle"),
).at(sys.inputs.at("shapes", default: "own"))
// press's own, written out, so a change to press's `shapes` fails here as well as in its README.
#let own = (note: none, ok: "square", warn: "triangle", bad: "octagon")
#let expect = given.at("shapes", default: (:))
#let expect = own + if type(expect) == dictionary { expect } else { (:) }

#show: (base: base, brief: brief, letter: letter, recipe: recipe, resume: resume).at(template).with(
  title: [Probe], author: "press", ..given)
// Every template draws a section's headings as brief does here, so each reads its shapes there.
#show heading.where(level: 1): heading-band
#show heading.where(level: 2): heading-label

#let case(name, shape, body) = {
  body
  context [#metadata((page: here().page(), name: name, expect: shape))<shape-case>]
  pagebreak(weak: true)
}

#for tone in tones.keys() {
  let t = repr(tone)
  case("chip([…], " + t + ")", expect.at(tone), chip([State], tone))
  case("chip([…], " + t + ", boxed: false)", expect.at(tone), chip([4], tone, boxed: false))
  case("unit([…], " + t + ", …)", expect.at(tone), unit([Label], tone, [Lead.], [Body.]))
  case("callout(tone: " + t + ")", expect.at(tone), callout(tone: tone, label: [Label])[Body.])
}
// A section's headings draw its state's shape where its colour is one, and none in slate, note's
// colour and every heading's, whatever shape note draws.
#for (tone, colour) in (ok: ok, warn: warn, bad: bad, note: slate) {
  let shape = if tone == "note" { none } else { expect.at(tone) }
  case("heading-band in section(color: " + tone + ")", shape,
    section(color: colour)[= Heading])
  case("heading-label in section(color: " + tone + ")", shape,
    section(color: colour)[== Heading])
}
// A part's own shape is drawn whatever the template's.
#case("chip([…], \"ok\", shape: \"octagon\")", "octagon", chip([State], "ok", shape: "octagon"))
#case("chip([…], \"warn\", shape: none)", none, chip([State], "warn", shape: none))
#case("unit([…], \"bad\", …, shape: \"square\")", "square",
  unit([Label], "bad", [Lead.], [Body.], shape: "square"))
#case("callout(tone: \"note\", shape: \"circle\")", "circle",
  callout(tone: "note", label: [Label], shape: "circle")[Body.])
