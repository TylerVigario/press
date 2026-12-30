// list-number.typ — each part press sends on to the next page to keep its footnote, first in a
// list's item, set down a page in steps to its foot, for .github/list-number.sh: in a numbered
// list, a bulleted one, one in another's item, one in a table's cell and one in a document that
// styles its boxes, read each way. Compiling asserts that each part is sent on at some step, and
// that its item's number is as far above its words there, and at every other step, as at the top of
// a page. A part that starts with a grid, as a decision() does, has no first line that typst sets a
// number by, so its number stands at its top on every page.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 10pt)
#set page(width: 300pt, height: 300pt, margin: 50pt)

#let mark(name) = [#metadata(name)<at>]
#let words = [Check#mark("words")#footnote[Note.] it.]
#let parts = (
  callout: callout(words),
  callout-label: callout(label: [Mind], words),
  callout-sizes: callout[#words #text(size: 20pt)[Then] the gauge, and read it twice again.],
  panel: panel(words),
  panel-label: panel(label: [Tools], words),
  addendum: addendum([2026], words),
  unit: unit([Pump], "note", [Lead], words),
  item: item(1, [Title], words, size: 16pt),
  safety: safety-message("danger", words),
  decision: decision(1, [Question], words),
  units: units(across: 1, unit([Pump], "note", [Lead], words),
    unit([Tank], "note", [Lead], [Two.])),
  nested: panel(callout(words)),
  nested-unit: panel(unit([Pump], "note", [Lead], words)),
)
#let number = [1.#mark("number")]
#let holds = (
  enum: part => enum(numbering: _ => number, part),
  list: part => list(marker: [–#mark("number")], part),
  sub: part => enum(numbering: _ => [1.], [Over it. #enum(numbering: _ => number, part)]),
  cell: part => table(columns: 1fr, enum(numbering: _ => number, part)),
  boxes: part => { set box(inset: 3pt, baseline: 2pt); enum(numbering: _ => number, part) },
)
#let cases(within, names) = for hold in within {
  for (i, name) in names.enumerate() {
    // The first is at the top of a page.
    for (k, down) in (0, ..range(70, 180, step: 8)).enumerate() {
      set text(dir: if calc.rem(i + k, 3) == 1 { rtl } else { ltr })
      [#metadata((hold + ", " + name, down))<case>]
      if down != 0 { block(height: down * 1pt)[Words] }
      holds.at(hold)(parts.at(name))
      pagebreak(weak: true)
    }
  }
}
#cases(("enum",), parts.keys())
#cases(("list", "sub", "cell", "boxes"), ("callout", "unit"))

#context {
  let all = query(selector.or(<case>, <at>, <press-pushed>))
  let starts = all.enumerate().filter(((_, m)) => m.label == <case>).map(((i, _)) => i)
  let (level, sent) = ((:), ())
  let wrong = ()
  for (i, start) in starts.enumerate() {
    let own = all.slice(start + 1, starts.at(i + 1, default: all.len()))
    let (name, down) = all.at(start).value
    let at(value) = own.find(m => m.label == <at> and m.value == value).location().position()
    let (number, words) = (at("number"), at("words"))
    let below = words.y - number.y
    if down == 0 { level.insert(name, below); continue }
    if own.any(m => m.label == <press-pushed> and m.value.by != none) { sent.push(name) }
    if number.page != words.page {
      wrong.push(name + ", " + str(down) + "pt down: its number is on another page")
    } else if calc.abs(below - level.at(name)) > 0.1pt {
      wrong.push(name + ", " + str(down) + "pt down: its number is "
        + str(calc.round((below - level.at(name)).pt(), digits: 2)) + "pt above its place")
    }
  }
  for name in level.keys() { if name not in sent { wrong.push(name + " is never sent on") } }
  if wrong != () { panic(wrong.join("; ")) }
}
