// template-header.typ — the header brief and recipe print, for .github/template-header.sh.
// --input template= names the template, brief or recipe, and --input header= the header it is
// given: press's own (own), header.with(…) drawing its title, its meta and its rule each in a
// colour press never draws in (given), or none. A header that prints records its mark,
// <press-header>.
#import "/lib.typ": *

#let template = sys.inputs.at("template", default: "brief")
#let given = (
  own: (:),
  given: (header: header.with(fill: rgb("#e4007c"), meta-fill: rgb("#00a0e4"),
    color: rgb("#7cc400"))),
  "none": (header: none),
).at(sys.inputs.at("header", default: "own"))
// Each template's meta: brief's own argument, and a recipe's yield and method.
#let meta = (brief: (meta: [Site A]), recipe: (yield: [serves 8], method: [stovetop]))

#show: (brief: brief, recipe: recipe).at(template).with(title: [Probe], author: "press",
  ..meta.at(template), ..given)

The body.
