// document-face.typ — a document set in a face and at a size of its own, for
// .github/document-face.sh. --input template= names the template, or none for a document that
// applies none and sets its own text; --input given=1 gives it Noto Sans Mono at 20pt. Compiling
// asserts the size each part sets its text at: a part set at the body's size, the document's; a
// part inside another, that of the text around it; and a part smaller than the body, press's step.
// "Before" and "After" stand either side of a heading, with no gap of their own, and page two opens
// with a heading 22pt down, which is within a line and a half of its top at 20pt and not at 11pt.
#import "/lib.typ": *

#let name = sys.inputs.at("template")
#let given = sys.inputs.at("given", default: "") == "1"
#let (face, size) = if given { ("Noto Sans Mono", 20pt) } else { (face-text, sz.body) }
#let own = if given { (face: face, size: size) }

// Text that asserts the size it is set at: `want`, or that of the text around the part, `around`.
#let sized(where, want) = context {
  assert(calc.abs(text.size.pt() - want.pt()) < 0.001, message: name + ": " + where
    + " sets its text at " + repr(text.size) + ", not " + repr(want))
  [set]
}
#let among(where) = context {
  let around = text.size
  [text #callout(sized("a callout in " + where, around))
    #safety-message("notice", sized("a safety message in " + where, around))
    #item(1, sized("an item in " + where, around), sized("an item in " + where, around))
    #steps((sized("a step in " + where, around), sized("a step in " + where, around)))
    #flow(sized("a flow in " + where, around), [on])]
}

#let head = (
  base: (:),
  brief: (meta: sized("a title's meta", sz.fine), header: running-head(meta: [Head]),
    legend: (sized("a legend", sz.micro), chip([OK], "ok")),
    footer: footer(status: sized("a footer", sz.micro))),
  recipe: (yield: [serves 8], intro: sized("an introduction", sz.micro)),
  letter: (contact: (sized("a contact line", sz.small),), date: [25 December 2026]),
  resume: (headline: sized("a headline", 1.1 * size), contact: ([Town, ST],)),
)
#let templates = (base: base, brief: brief, recipe: recipe, letter: letter, resume: resume)
#show: body => if name == "none" {
  set document(title: [Own face], author: "Sam Example")
  set page(..card, header: context if here().page() > 1 { running-head(meta: [Head]) })
  set text(font: face, size: size)
  title-block(meta: [Site A])
  body
} else {
  templates.at(name)(title: [Own face], author: "Sam Example", ..head.at(name), ..own, body)
}

#sized("the body", size)
#among("the body")
#sheet((1fr,), ([Head],), among("a table"))
#unit([Label], "ok", [Lead], among("a unit"))
#panel(label: [Label], among("a panel"))
#callout(size: 9pt, label: [Label], among("a callout of 9pt"))
#eyebrow(sized("a label", sz.fine)) #chip(sized("a chip", sz.micro), "ok")
#block(below: 0pt, text(size: 8pt)[Before])
= Section
#block(above: 0pt, text(size: 8pt)[After])
#show heading: set block(above: 0pt)
#pagebreak()
#v(22pt)
= Later
Text.
