// part-notes-alone.typ — a part press keeps whole that fits a page, or what its page has left, but
// for the notes of what it holds, for .github/part-notes.sh. It is drawn whole until typst has
// found the notes, and breaks only then, so a sheet or a group in it has fewer passes to settle in.
// Compiling asserts that each row is drawn once, that each note is on the page its number is on,
// that the notes are numbered in turn, and that no title is left on the page before what it heads.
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
// The first `skip` units hold no note.
#let units-of(rows, across: 1, every: 1, skip: 0, body: 5, note: 3) = units(across: across,
  ..range(rows).map(i => unit([Part], "note", [One#metadata(i)<row>],
    [#lorem(body)#if i >= skip and calc.rem(i, every) == 0 { footnote(lorem(note)) }])))
#let lead = [Lead#metadata(none)<title>]
#let part(body) = unit([Label], "note", lead, body)
#let step(body) = steps((lead, body), ([Next], [Words.]))
#let listed(body) = list([Words. #part(body)], [Next])
#let cell(..rows) = table(columns: 1fr, ..rows)
// A group of a unit for each of `words`, so many words each, with a note in those of `noted`, after
// its first word or its last.
#let group(words, noted, across: 2, last: false) = units(across: across,
  ..words.enumerate().map(((i, w)) => {
    let note = if i in noted { footnote[Note.] }
    unit([Part], "note", [One#metadata(i)<row>],
      [Word#if not last { note }. #lorem(w)#if last { note }])
  }))
// The same of words that are no part of press's, with a note in the first two.
#let plain(first) = units(across: 2, ..(first, 20, 20).enumerate().map(((i, w)) =>
  [One#metadata(i)<row>#if i < 2 { footnote[Note.] } #lorem(w)]))
// A group whose first unit has several notes, each unit given as its words and how many notes it
// has, or the first as how many rows a sheet has.
#let several(first, ..rest, across: 2) = {
  let sheet = type(first) == int
  let units-from = if sheet { first } else { 0 }
  units(across: across, ..if sheet { (sheet-of(first),) },
    ..(if not sheet { (first,) } + rest.pos()).enumerate(start: units-from)
      .map(((i, (words, notes))) => unit([Part], "note", [One#metadata(i)<row>],
        [#lorem(words)#for _ in range(notes) [ word#footnote[Note.]]])))
}
// On a letter page, as brief sets it, `down` from under its title: that far, or under paragraphs of
// so many words each.
#let open(down, body) = brief(title: [Probe], author: "press", if type(down) == array {
  down.map(lorem).join(parbreak()) + parbreak()
} else { block(height: down * 1pt)[Words.] } + body)
#let letter(down, ..rows) = open(down, table(columns: 1, ..rows))

// What holds the rows, how many there are, how far down the page it is, the page's own size where
// it is not 320pt by 280pt, and "stays" where no page has room for the title too, or typst no pass
// left to take it along. An array is how many rows are on each page that has any.
#let cases = (
  // A sheet on each page of a part that breaks.
  (item(1, lead, sheet-of(10, across: 2)), 10, 10),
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
  (part(part[Shut it#metadata(none)<under>#footnote[Tag.], and it#footnote[Tag.].]
    + sheet-of(8, across: 2)), 8, 126),
  // The titles over a sheet or a group go on to the next page with it, and take their room there.
  (part(part(sheet-of(5))), 5, 90),
  (listed(sheet-of(12, across: 2)), 12, 110),
  (listed(part(words-of(8))), 8, 124),
  (item(1, lead, part(sheet-of(7, across: 2))), 7, 110),
  (part(units-of(4, across: 2)), 4, 104),
  (step(units-of(3)), 3, 185),
  ([== Head] + part(units-of(4, across: 2)), 4, 90),
  (part(part(units-of(3, across: 3))), 3, 20),
  (listed(units-of(5, across: 2, body: 14, note: 12)), 5, 20),
  (listed(units-of(5, across: 2, body: 14, note: 12)), 5, 110),
  (item(1, lead, part(units-of(2, across: 2, body: 14, note: 12))), 2, 20),
  (part(item(1, lead, units-of(5, body: 66))), 5, 5, (width: 420pt, height: 400pt)),
  // One whose first unit no page has room for with its note breaks under its title.
  (part(part(units-of(3, across: 2, body: 27))), 3, 0),
  (part(units-of(2, across: 2, body: 30)), 2, 110),
  (item(1, lead, part(units-of(2, across: 2, body: 30))), 2, 20),
  // One whose first unit holds no note, with a part after it that waits for the group to settle.
  (part(units-of(3, across: 2, skip: 1, body: 4, note: 12)) + block(height: 90pt)[Words.]
    + part(part(words-of(4, from: 3))), 7, 78),
  // A sheet goes on with its title in a table's cell too.
  (table(columns: 1, table.header[Head], [First.], part(sheet-of(9)), [Next.]), 9, 90),
  // A group in a table's cell breaks so that the titles over it go along with its first unit: where
  // a later one holds the note, in one column, and where the first holds it.
  (cell(part(part(units-of(3, across: 2, skip: 2, body: 22)))), 3, 80),
  (cell(part(units-of(2, skip: 1, body: 56))), 2, 80),
  (cell(part(units-of(3, every: 3, body: 20))), 3, 80),
  (cell(part(units-of(3, across: 2, every: 3, body: 25))), 3, 120),
  // Under a head the table repeats, whose height typst leaves out of what it gives the group.
  (cell(table.header[Head], part(units-of(3, across: 2, skip: 2, body: 21))), 3, 80),
  (cell(table.header[Head], part(units-of(3, across: 2, skip: 2, body: 23))), 3, 40),
  (cell(table.header[Head], part(units-of(3, across: 2, skip: 2, body: 30))), 3, 80),
  (cell(table.header[Head], item(1, lead, [#item(1, lead, [#item(1, lead, breakable: true,
    units-of(3, across: 3, skip: 2, body: 8))]) Words.])), 3, 60),
  // In padding of the document's own, which no part of press's says.
  (cell(table.header[Head], block(inset: 8pt, [Above it. #v(30pt)]
    + units-of(3, across: 2, skip: 2, body: 22))), 3, 80),
  // Over a part with words and a note after it, and a group of words, which are no part of press's.
  (cell(part([#part([One#metadata(0)<row> #lorem(64)]) Words after#footnote[Note.].])), 1, 40),
  (cell(part(plain(30))), 3, 60),
  // In a grid's cell, where a unit's own note is not what it leaves behind.
  (grid(columns: 1fr, part(group((24, 6, 6), (2,), last: true))), 3, 120),
  // On a letter page: a foot in text larger than the part's, three titles that typst drew in a pile
  // on the cell's last page, and units that fit a column but for a note at their end.
  (letter(0, part(group((150, 165, 39), (1, 2), across: 3) + lorem(27)), table.footer[Foot]), 3, 0),
  (letter(0, table.header[Head], item(1, lead, [#item(1, lead, [#item(1, lead, breakable: true,
    group((97, 156, 181), (2,), across: 3)) #lorem(6)])])), 3, 0),
  (letter(0, item(1, lead, group((199, 199, 199), (1, 2), across: 3, last: true))), 3, 0),
  (letter(0, item(1, lead, group((202, 202, 202), (1, 2), across: 3, last: true))), 3, 0),
  // On the open page, in a list and under a heading, a group goes on with the titles over it, and
  // typst is not to set it back by the first of several notes and leave those behind.
  (open(340, item(1, lead, several((70, 13), (200, 0), (200, 0)))), 3, 0),
  (open(340, item(1, lead, several(13, (200, 0), (200, 0)))), 15, 0),
  (open(340, part(item(1, lead, several((70, 13), (200, 0), (200, 0))))), 3, 0),
  (open(340, [= Head
    #item(1, lead, several((70, 13), (200, 0), (200, 0)))]), 3, 0),
  (open(340, list(item(1, lead, several((70, 13), (200, 0), (200, 0))))), 3, 0),
  // So it is in a table's cell, between what the table repeats, and under a heading there.
  (letter(360, item(1, lead, several((70, 8), (200, 0), (200, 0)))), 3, 0),
  (letter(340, table.header[Head], item(1, lead, several((70, 8), (200, 0), (200, 0))),
    table.footer[Foot]), 3, 0),
  (letter((276, 40), item(1, lead, several((60, 5), (71, 0), (110, 0), (152, 2))),
    table.footer[Foot]), 4, 0),
  (letter(240, [== Head
    #item(1, lead, several((70, 3), (200, 0), (200, 0)))]), 3, 0, (1, 2)),
  // Where the page before is known to have room for it and all its notes, it goes back there.
  (open((201, 40), list(decision(1, lead, several(9, (71, 0), (110, 0), (152, 6))))), 12, 0,
    (10, 2)),
  (open((188, 40), [= Head
    #item(1, lead, several(9, (71, 0), (110, 0), (152, 6)))]), 12, 0, (10, 2)),
  (open((253, 47), [= Head
    #item(1, lead, several((60, 5), (71, 0), (110, 0), (152, 2)))]), 4, 0, (3, 1)),
  // What keeps it there is no taller than its page has room for.
  ([= Head
    #part(several((4, 5), (20, 0)))], 2, 100),
  // It goes back where the page it left has room for its first unit and that unit's notes.
  (open(330, item(1, lead, several(10, (101, 2), (90, 6), (121, 1)))), 13, 0, (10, 3)),
  ([= Head
    #part(several((4, 3), (7, 0), (20, 1)))], 3, 20),
  // As many units go beside the first as would without it.
  (open(434, [= Head
    #item(1, lead, several((101, 4), (137, 0), (70, 3), (85, 2)))]), 4, 0, (3, 1)),
  (open(470, enum(part(several((133, 8), (128, 2), (103, 6), (130, 2))))), 4, 0, (2, 2)),
  (open((49, 105, 92, 53, 37), enum(callout(label: lead, panel(label: lead,
    several((150, 14), (57, 0), (30, 2), (124, 0)))))), 4, 0, (3, 1)),
  // Where the title stays, each note is still with its number.
  (part(part(units-of(3, across: 2, body: 22))), 3, 10, "stays"),
  (part(part(units-of(3, across: 2, body: 31))), 3, 0, (height: 370pt), "stays"),
  (listed(units-of(3, across: 2, body: 26, note: 12)), 3, 110, "stays"),
  (step(units-of(3, across: 3, body: 14, note: 12)), 3, 20, "stays"),
  (cell(part([#part([One#metadata(0)<row> #lorem(48)]) Words after#footnote[Note.].])), 1, 40,
    "stays"),
  (cell(part(part(plain(23)))), 3, 0, "stays"),
  (cell(part(part(units-of(3, across: 2, every: 3, body: 10)))), 3, 0, "stays"),
  (cell(item(1, lead, units(across: 2, sheet-of(3), ..range(3, 5).map(i =>
    unit([Part], "note", [One#metadata(i)<row>], lorem(16)))))), 5, 100, "stays"),
)
#metadata(cases.len())<cases>

#let (body, rows, down, ..rest) = cases.at(int(sys.inputs.at("case", default: "0")))
#set page(width: 320pt, height: 280pt, margin: 36pt)
#set page(..rest.filter(a => type(a) == dictionary).sum(default: (:)))
#block(height: down * 1pt, below: 0pt)[Words.]
#body

#context {
  assert(query(<row>).map(m => m.value) == range(rows), message: "a row is missing, or drawn twice")
  let pages = query(<row>).map(m => m.location().page())
  for held in rest.filter(a => type(a) == array) {
    let on = pages.dedup().map(p => pages.filter(q => q == p).len())
    assert(on == held, message: "a page holds other rows: " + repr(on))
  }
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
  // What a title heads is another title or a row, but in the one case that opens with words.
  for title in if "stays" in rest { () } else { query(<title>) } {
    let under = query(selector(<title>).or(<row>).or(<under>).after(title.location())).at(1)
    let (on, next) = (title.location().page(), under.location().page())
    assert(on == next, message: "a title is on page " + str(on) + ", and what it heads on page "
      + str(next))
  }
}
