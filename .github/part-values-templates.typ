// part-values-templates.typ — each value a template sets its head with, for .github/part-values.sh,
// which compares the page drawn with the template's defaults and with one of them given. --input
// template= names the template, brief or recipe, and --input arg= the value given: gap, the gap
// between the header and what is under it, gutter, the space between a brief's legend's note and
// its chips, or none for the defaults.
#import "/lib.typ": *

#let template = sys.inputs.at("template", default: "brief")
#let given = (("none": (:), gap: (gap: 2em), gutter: (gutter: 5in))
  .at(sys.inputs.at("arg", default: "none")))
// What each template's head holds under its header: a brief's legend and a recipe's introduction.
#let head = (
  brief: (meta: [Site A], legend: ([Colour is state.], chip([SETTLED], "ok"))),
  recipe: (yield: [serves 8], method: [stovetop], intro: [A pot of beans for the week.]),
)

#show: (brief: brief, recipe: recipe).at(template).with(title: [Probe], author: "press",
  ..head.at(template), ..given)

The body.
