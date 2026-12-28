// heading-number.typ — headings a document numbers, in the template --input template= names, read
// left to right, or right to left with --input dir=rtl, for .github/heading-number.sh: at four
// levels, in a section with a state's colour and in none, each too long for a line. The numbering
// leaves the fourth level out, as a document's own can. Compiling asserts that each heading has its
// number, once, before its words and in its own case, and that its second line starts under them.
#import "/lib.typ": *

#let name = sys.inputs.template
#let templates = (base: base, brief: brief, letter: letter, recipe: recipe, resume: resume)
// The levels a template draws by a rule of its own. The rest are typst's, and where they stand in a
// document read right to left is not press's.
#let own = (brief: (1, 2), recipe: (1, 2), resume: (1, 2, 3)).at(name, default: ())
#let rtl-read = sys.inputs.at("dir", default: "ltr") == "rtl"

#show: templates.at(name).with(author: "press", ..if name != "letter" { (title: [Probe]) })
#set text(dir: if rtl-read { rtl } else { ltr })
// Each number is marked, with whether a letter in it is set as a capital.
#set heading(numbering: (..n) => if n.pos().len() < 4 { context [#metadata(measure[a].width
  == measure(upper[a]).width)<number>#numbering("1.a", ..n)] })

#let word = box(width: 300pt, height: 4pt)[#metadata(none)<word>]
#for color in (slate, bad) {
  section(color: color, for level in range(1, 5) { heading(level: level)[#word #word] })
}

#context {
  let headings = query(heading)
  let words = query(<word>).map(m => m.location().position())
  assert(words.len() == 16, message: "a heading's words print other than once")
  for (i, it) in headings.enumerate() {
    let what = name + ", level " + str(it.level) + ": "
    let (first, second) = words.slice(2 * i, count: 2)
    assert(second.y > first.y, message: what + "the heading takes one line")
    let from-here = selector(<number>).after(it.location())
    let own-numbers = query(if i + 1 == headings.len() { from-here } else {
      from-here.before(headings.at(i + 1).location()) })
    if it.level == 4 {
      assert(own-numbers == (), message: what + "a number prints where the numbering gives none")
      continue
    }
    assert(own-numbers.len() == 1, message: what + "its number prints " + str(own-numbers.len())
      + " times")
    let number = own-numbers.first()
    assert(not number.value, message: what + "its number is in capitals")
    if rtl-read and it.level not in own { continue }
    let at = number.location().position()
    assert(calc.abs((at.y - first.y).pt()) < 15 and if rtl-read { at.x > first.x + 1pt } else {
      at.x < first.x - 1pt }, message: what + "its number is not before its words")
    assert(calc.abs((second.x - first.x).pt()) < 0.01, message: what + "its second line starts "
      + repr(second.x - first.x) + " from its words")
  }
}
