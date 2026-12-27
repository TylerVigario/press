// part-values-alone.typ — each value drawn in a document of its own, for .github/part-values.sh,
// which compares the page drawn with the defaults and with one value given: a template sets the
// page, and a list of sources numbers on from every list before it and gives each key once, so
// neither can be drawn twice on part-values.typ's pages. --input part= names it, brief, recipe,
// letter, resume or sources, and --input arg= the value given, or none for the defaults: a
// template's gap, the gap between its title block and what is under it, and brief's gutter, between its
// legend's note and its chips; letter's letterhead, with a value of its own; the values resume sets
// its head and a heading's rule with; a list's label's color, caps, label-size, label-weight and
// label-tracking, and its gap, above the list.
#import "/lib.typ": *

#let part = sys.inputs.at("part", default: "brief")
#let arg = sys.inputs.at("arg", default: "none")
#let given = if arg == "none" { (:) } else if arg == "no-rule-stroke" { (rule-stroke: none) } else {
  let mag = rgb("#e4007c")
  ((arg): (gap: 2em, gutter: 5in, color: mag, caps: false, label-size: 14pt, label-weight: 400,
    label-tracking: 0pt, letterhead: letterhead.with(contact-fill: mag), headline-size: 20pt,
    contact-size: 20pt, contact-fill: mag, dot-fill: mag, rule-stroke: 2pt).at(arg))
}
// What each template's head holds: under its title block, a brief's legend and a recipe's introduction;
// under the writer's name, a letter's and a résumé's contact line.
#let head = (
  brief: (meta: [Site A], legend: ([Colour is state.], chip([SETTLED], "ok"))),
  recipe: (yield: [serves 8], method: [stovetop], intro: [A pot of beans for the week.]),
  letter: (contact: ([Town], [555-0100])),
  resume: (headline: [What the writer does], contact: ([Town], [555-0100])),
  sources: (:),
)

#show: (brief: brief, recipe: recipe, letter: letter, resume: resume, sources: brief).at(part).with(title: [Probe],
  author: "press", ..head.at(part), ..if part != "sources" { given })

#if part == "sources" {
  sources(label: [Sources], ("one", [A source], "https://example.org/one"),
    ("two", [Another source], "https://example.org/two"), ..given)
} else if part == "resume" [
  = A heading
  The body.
] else [The body.]
