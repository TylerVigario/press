// part-notes-alone.typ — a part press keeps whole that fits a page, or what its page has left, but
// for the notes of what it holds, for .github/part-notes.sh. It is drawn whole until typst has
// found the notes, and breaks only then, so a sheet or a group in it has fewer passes to settle in.
// Compiling asserts that each row is drawn once, that each note is on the page its number is on,
// and that the notes are numbered in turn.
//
// Each stands alone in its document, by the input `case`, as a part before it would change what
// typst finds on each pass. `<cases>` says how many there are.
#import "/lib.typ": *

#set document(title: [Probe], author: "press")
#set text(font: face-text, size: 9pt)

#let sheet-of(rows, across: 1) = sheet((1fr, auto), ([Part], [No.]), across: across,
  ..range(rows).map(i => ([Row #i#metadata(i)<row>#footnote[Note.]], [#i])).flatten())
#let words-of(rows, from: 0) = {
  range(from, from + rows).map(i => [Row #i#metadata(i)<row>#footnote[Note.]]).join(linebreak())
}
#let units-of(rows, across: 1, every: 1, body: 5, note: 3) = units(across: across,
  ..range(rows).map(i => unit([Part], "note", [One#metadata(i)<row>],
    [#lorem(body)#if calc.rem(i, every) == 0 { footnote(lorem(note)) }])))
#let part(body) = unit([Label], "note", [Lead], body)
#let step(body) = steps(([Lead], body), ([Next], [Words.]))
#let listed(body) = list([Words. #part(body)], [Next])

// What holds the rows, how many there are, how far down the page it is, and the page's own height
// where it is not 280pt.
#let cases = (
  // A sheet on each page of a part that breaks.
  (item(1, [Lead], sheet-of(10, across: 2)), 10, 10),
  (part(sheet-of(12, across: 2)), 12, 90),
  (part(sheet-of(9)), 9, 130),
  (step(sheet-of(7)), 7, 10),
  (step(sheet-of(8, across: 2)), 8, 50),
  (step(sheet-of(10, across: 2)), 10, 70),
  (step(sheet-of(12, across: 2)), 12, 130),
  // In a list's item typst leaves the notes of a part behind, and gives a page less by its notes.
  (listed(sheet-of(5)), 5, 10),
  (listed(sheet-of(5)), 5, 50),
  (listed(sheet-of(6, across: 2)), 6, 50),
  (listed(sheet-of(8, across: 2)), 8, 50),
  // A part no push moves with its notes goes on to the next page by a break, where one can be.
  (listed(words-of(6)), 6, 30),
  (table(columns: 1, table.header[Head], [First.], enum[Words. #part(words-of(5))]), 5, 6),
  // The height typst gives the last page of a part in a list or a step is only what is on it. The
  // last page of a table's cell is as the table leaves it.
  (decision([D], [N], steps(([One], [Words.]),
    ([Two], units-of(7, body: 20, note: 10)))), 7, 0),
  (decision([D], [N], steps(([One], [Words.]),
    ([Two], units-of(7, body: 20, note: 6)))), 7, 60),
  (table(columns: 1, table.header[Head], [First.], enum[Words. #part(words-of(7))]), 7, 6,
    (height: 340pt)),
  // Where the units of a group stood in a part kept whole says nothing of where they go once it
  // breaks, nor does where a part in one did.
  (step(units-of(2, across: 3, every: 2, note: 8) + part(words-of(3, from: 2))), 5, 66),
  (step(units-of(4, across: 2, every: 2, body: 8, note: 10)), 4, 26),
  (part(part[Shut it#footnote[Tag.], and it#footnote[Tag.].] + sheet-of(8, across: 2)), 8, 126),
)
#metadata(cases.len())<cases>

#let (body, rows, down, ..page-args) = cases.at(int(sys.inputs.at("case", default: "0")))
#set page(width: 320pt, height: 280pt, margin: 36pt)
#set page(..page-args.at(0, default: (:)))
#block(height: down * 1pt, below: 0pt)[Words.]
#body

#context {
  assert(query(<row>).map(m => m.value) == range(rows), message: "a row is missing, or drawn twice")
  let entries = query(footnote.entry)
  let numbers = query(footnote)
  assert(entries.len() == numbers.len(), message: "a note is missing, or printed twice")
  for e in entries {
    let (on, number) = (e.location().page(), e.note.location().page())
    assert(on == number, message: "a note is on page " + str(on) + ", and its number on page "
      + str(number))
  }
  let printed = numbers.map(n => counter(footnote).at(n.location()).first())
  assert(printed == range(1, numbers.len() + 1), message: "the notes are not numbered in turn")
}
