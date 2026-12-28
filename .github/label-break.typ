// A labelled callout, panel, safety message, unit and list of sources under brief, then a titled
// unit, item, step and decision, two of them with footnotes, for label-break.sh: each starts below
// a spacer that leaves room at the page's foot for its label or title and not for the line under
// it. Then what the block that keeps a title there must not change: how wide a title is set, what
// one left out takes, and that it is a paragraph.
#import "/lib.typ": *

#show: brief.with(title: [Probe], author: "press")

#pagebreak()
#block(height: 9in, width: 100%)
#callout(label: [Callout label])[Callout body begins. #lorem(40)]

#pagebreak()
#block(height: 9in, width: 100%)
#panel(label: [Panel label])[Panel body begins. #lorem(40)]

#pagebreak()
#block(height: 9in, width: 100%)
#safety-message("notice", breakable: true, words: (danger: [Danger], warning: [Warning],
  caution: [Caution], notice: [Message label]))[Message body begins. #lorem(40)]

#pagebreak()
#block(height: 9.22in, width: 100%)
#unit([Unit label], "note", [Unit lead begins.], [#lorem(40)], breakable: true)

#pagebreak()
#block(height: 9.4in, width: 100%)
#sources(label: [Sources label], ("one", [Sources list begins], "https://example.org/one"),
  ("two", [A second source], "https://example.org/two"))

#pagebreak()
#block(height: 9.05in, width: 100%)
#unit([Daily], "note", [Unit title], [Unit body begins. #lorem(40)], breakable: true)

#pagebreak()
#block(height: 9.3in, width: 100%)
#item(1, [Item title], [Item body begins. #lorem(40)], breakable: true)

#pagebreak()
#block(height: 9.3in, width: 100%)
#steps(([Step title], [Step body begins. #lorem(40)]), breakable: true)

#pagebreak()
#block(height: 9.3in, width: 100%)
#decision(1, [Decision title], [Decision body begins. #lorem(40)], breakable: true)

// With notes in the part, the title goes on too: with one in its first words, and with a group that
// holds the first note, but does not come first.
#pagebreak()
#block(height: 9.05in, width: 100%)
#unit([Daily], "note", [Noted title], [Noted body begins.#footnote[A note.] #lorem(40)],
  breakable: true)

#pagebreak()
#block(height: 9.3in, width: 100%)
#item(1, [Grouped title], [Grouped body begins. #lorem(30)
  #units(..range(60).map(i => unit([Part], "note", [One#if i == 0 { footnote[A note.] }],
    lorem(12))))])

#pagebreak()

// A title over the same words, set alike and justified: each word stands as far along its line in
// one as in the other.
#[
  #set par(justify: true)
  #let words = lorem(60).split(" ").map(w => [#[#metadata(none)<word>]#w]).join[ ]
  #unit([Wide], "note", words, words, lead-weight: 400)
  #decision(1, words, words, weight: 400)
  #steps((words, words), weight: 400)
]
#context {
  let along = query(<word>).map(m => m.location().position().x)
  assert(along.len() == 6 * 60, message: str(along.len()) + " words are marked, and not 360")
  for (i, part) in ("unit", "decision", "steps").enumerate() {
    let title = along.slice(i * 120, count: 60)
    let body = along.slice(i * 120 + 60, count: 60)
    assert(title.dedup().len() > 20, message: part + "'s title is too short to be justified")
    assert(title.zip(body).all(((a, b)) => calc.abs(a - b) < 0.01pt),
      message: part + "'s title is not set as wide as its body")
  }
}

// A title left out takes no gap: with one, the part is taller by more than the title's line.
#context for (name, part) in (
  ("unit", title => unit([Label], "note", title, lorem(30))),
  ("decision", title => decision(1, title, lorem(30))),
  ("steps", title => steps((title, lorem(30)))),
) {
  let tall(title) = measure(width: 200pt, part(title)).height
  let size = if name == "steps" { 1em } else { sz.fine }
  let line = measure(text(size: size, weight: 700)[Title]).height
  assert(tall([Title]) - tall([]) > line + 1pt,
    message: name + "() leaves a gap where its title is left out")
}

// A title is a paragraph, for a rule of the document's own and for a tagged PDF.
#[
  #show par: it => [#metadata(repr(it.body).contains("Title"))<paragraph>#it]
  #unit([Label], "note", [Title], [Body])
  #item(1, [Title], [Body])
  #decision(1, [Title], [Body])
  #steps(([Title], [Body]))
]
#context {
  let found = query(<paragraph>).filter(m => m.value).len()
  assert(found == 4, message: str(found) + " of 4 titles are paragraphs")
}
