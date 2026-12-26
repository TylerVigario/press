// template-title-block.typ — the title block brief and recipe print, for
// .github/template-title-block.sh. --input template= names the template, brief or recipe, and
// --input title-block= the title block it is given: press's own (own), title-block.with(…) drawing
// its title, its meta and its rule each in a colour press never draws in (given), or none. A title
// block that prints records its mark, <press-title-block>.
#import "/lib.typ": *

#let template = sys.inputs.at("template", default: "brief")
#let given = (
  own: (:),
  given: (title-block: title-block.with(fill: rgb("#e4007c"),
    meta-fill: rgb("#00a0e4"), color: rgb("#7cc400"))),
  "none": (title-block: none),
).at(sys.inputs.at("title-block", default: "own"))
// Each template's meta: brief's own argument, and a recipe's yield and method.
#let meta = (brief: (meta: [Site A]), recipe: (yield: [serves 8], method: [stovetop]))

#show: (brief: brief, recipe: recipe).at(template).with(title: [Probe], author: "press",
  ..meta.at(template), ..given)

The body.
