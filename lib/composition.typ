// press's composition vocabulary: the parts that hold a document's ideas and lay them out.

#import "tokens.typ": *
#import "parts.typ": *

// Generic by nature — a labelled bounded block, a state chip, a question awaiting its answer.

// The workhorse. A bounded unit of exactly one idea: a label to navigate by, a
// bold LEAD that is the highlight pre-made, and a body as long as the idea
// actually needs. There is no length cap on purpose — capping length lets the
// format decide what the reader is allowed to know.
// `caps` forwards to the label's `eyebrow` — see the note on it in parts.typ. This is the
// most-used call in the vocabulary, so it is where the uppercasing does the most
// damage: `unit([pH], "warn")` renders "PH" with nothing to indicate it happened. A unit is
// kept whole where it fits on a page, and let break where it is taller than one; `breakable` is
// as code()'s. One that breaks keeps its label with the lead, as a callout does. Its tone's shape
// goes before its label, as a callout's does, and `shape` changes it.
#let unit(label, tone, lead, body, caps: true, breakable: auto, shape: auto, fill: paper-tint,
  stroke: (start: 2.5pt), inset: (x: 8pt, y: 6.5pt), size: sz.fine, label-weight: 700,
  label-tracking: 1.2pt, color: auto, lead-weight: 700, gap: part-gap) = {
  let pair = tones.at(tone)
  let color = if color == auto { pair.at(0) } else { color }
  context {
    let presets = _presets()
    let pairs = _on-tint-in(presets, fill)
    _fit("unit", breakable, titled: true, (b, goes, body: body) => block(width: 100%, breakable: b,
          stroke: _stroked-in(presets, stroke, color), fill: _cal-in(presets, fill),
          inset: _sided(inset), _on-tint(presets, fill)[
      #let spacing = par.spacing
      #set par(spacing: gap)
      #text(size: size, block(sticky: true,
        [#_shaped("unit", tone, shape, pairs: pairs, color: color)#eyebrow(label, color: color,
          caps: caps, size: size, weight: label-weight, tracking: label-tracking)]))
      #v(2.5pt)
      #if body == none or _left-out(lead) { text(size: size, weight: lead-weight)[#lead] } else {
        text(size: size, weight: lead-weight, block(.._over-body(gap, goes))[#lead#parbreak()])
      }
      #if body != none [ #v(2.5pt) #text(size: size, _body(spacing, gap, body)) ]
    ]))
  }
}

// A state, shown by its tone's colour and its shape, the template's `shapes`: press's square is ok,
// its triangle warn, its octagon bad, and note has none. Boxed, it is a pill with its label, for a
// legend: `chip([MATCHES], "ok")`. `boxed: false` sets the shape and the label alone, bold in the
// tone's colour at the size of the text around it, for a value in a table whose every cell has a
// state, where a pill in each would be too heavy: `chip([4], "ok", boxed: false)`. The legend's
// pills draw the same shapes, so a reader matches a cell to its state on a grey printout too.
// `shape` changes the tone's shape, "circle", "triangle", "square", "diamond" or "octagon", and
// none leaves it out.
#let chip(label, tone, boxed: true, shape: auto, fill: auto, stroke: auto, inset: (x: 4pt, y: 2pt),
  radius: 1pt, size: auto, weight: 700, color: auto) = {
  let pair = tones.at(tone)
  let fill = if fill == auto { pair.at(1) } else { fill }
  let stroke = if stroke == auto { 0.5pt } else { stroke }
  let color = if color == auto { pair.at(0) } else { color }
  if boxed {
    context {
      let presets = _presets()
      let pairs = _on-tint-in(presets, fill)
      box(fill: _cal-in(presets, fill), stroke: _stroked-in(presets, stroke, color),
        inset: _sided(inset), radius: radius,
        text(size: if size == auto { sz.micro } else { size }, weight: weight, fill: color,
          _on-tint(presets, fill,
            [#_shaped("chip", tone, shape, gap: 0.3em, pairs: pairs, color: color)#label])))
    }
  } else {
    text(..if size != auto { (size: size) }, weight: weight, fill: color,
      [#_shaped("chip", tone, shape, gap: 0.3em, color: color)#label])
  }
}

// A question with its note, under its number in a filled badge — for anything the reader must
// answer. Kept whole where it fits on a page, and let break where it is taller than one;
// `breakable` is as code()'s. `color` is the badge's, and `number-fill` the number's in it, white:
// a badge in a light colour takes a dark one.
#let decision(n, q, note, color: bad, breakable: auto, size: sz.fine, weight: 700,
  number-fill: white, badge-inset: (x: 4.5pt, y: 3pt), badge-radius: 50%, note-fill: ink-soft,
  below: 5.5pt, gutter: 6pt, gap: part-gap) = context _fit("decision",
  breakable, titled: true, (b, goes, body: note) => block(width: 100%, breakable: b,
    inset: (bottom: below))[
  #let spacing = par.spacing
  #set par(spacing: gap)
  #grid(columns: (auto, 1fr), gutter: gutter, align: start + top,
    box(fill: _cal(color), radius: badge-radius, inset: _sided(badge-inset),
      _on-tint(_presets(), color, text(size: size, weight: weight, fill: number-fill)[#n])),
    [
      #if not _left-out(q) {
        text(size: size, weight: weight, block(.._over-body(gap, goes))[#q#parbreak()])
      }
      #v(1.5pt)
      #text(size: size, fill: note-fill, _body(spacing, gap, body))
    ])
])

// Room for a pen: ruled paper spaces its lines 7 to 9 mm apart, and 8 mm takes ordinary
// handwriting. A blank table row is otherwise only as tall as its inset, about 3 mm.
#let _pen = 8mm

// What is left of a page `full` tall, from here down, or from the place `at`, read in context. On
// typst's first pass nothing has a place, and typst gives the paper's top corner for one, above the
// page's text: there is never more left than a page, or a group a little taller than one would be
// laid out as one that fits, and typst, which gives up after five passes, would have one fewer to
// settle it in. `above` is how much of each page is above the part, as _above has it, which `full`
// is less by already.
#let _left(full, at: auto, above: 0pt) = {
  let at = if at == auto { here().position() } else { at }
  calc.min(full, full - (at.y - _margin("top") - above))
}

// How much less than the page's text a page `full` tall is. Read in context.
#let _short(full) = {
  let text-h = _text-height()
  if text-h == auto { 0pt } else { text-h - full }
}

// How far down a page the part that starts at `start` starts on one after its first, by `tops()`,
// or none where typst's last pass set it on one page.
#let _seen(start, tops) = {
  let on = tops().filter(p => p.page > start.page).map(p => p.y - _margin("top"))
  if on != () { calc.max(0pt, calc.min(..on)) }
}

// The same for a part `width` wide, on the page or the page's own column after the one its foot
// `at` is on.
#let _next-top(at, width, tops) = {
  let on = tops().filter(p => not _beside(p, at, width)).map(p => p.y - _margin("top"))
  if on != () { calc.max(0pt, calc.min(..on)) }
}

// How much of each page is above a part that starts at `start`, in a block with padding or a page's
// fixed height: typst gives such a part a page `full` tall, less than the page's text by what is
// above the part and what is below it, and does not say which. A part that ran on to another page
// on typst's last pass shows it, by where its columns start there: `tops()`, each a place. One that
// did not fits where it is, or typst has yet to place it, so all of it is taken to be above, or
// what the part gives as `unseen`: a part with notes, which can make `full` less themselves, gives
// what it last saw. A table's head repeated above the part is not in `full`, which then says
// nothing of it. Read in context.
#let _above(full, start, tops, unseen: auto) = {
  let less = _short(full)
  if less.pt() < 0.01 { return 0pt }
  let above = _seen(start, tops)
  if above == none { return if unseen == auto { less } else { calc.min(unseen, less) } }
  if above.pt() < less.pt() + 0.01 { above } else { 0pt }
}

// A page `full` tall, less the table's head that typst repeats above the part on each page and
// leaves out of the height it gives a cell: `above`, by _seen, is then more than `full` is
// short by. It is less the cell's padding above the part as well, which `full` does not tell from
// the padding below, so it is never more than the part has.
#let _under(full, above) = {
  if above != none and above.pt() > _short(full).pt() + 0.01 { full - above } else { full }
}

// Where the page a part starts on ended for it on typst's last pass, from the top of the page's
// text, with what the notes there take, `less()`, added back. In a cell that runs on to the next
// page, what is placed at the foot beside the part, `at`, is at the end of what typst gives the
// cell there, above a foot repeated on each page, the cell's padding and the notes. Elsewhere it
// can be at the end of what the part holds there, and says nothing: this is none then, and where
// the part did not run on. `pieces` are what the part holds, each its place and its height, or none
// for one that breaks and runs on from that page. One `width` wide can run on to the next of the
// page's own columns too.
#let _page-end(at, pieces, less, width: calc.inf * 1pt) = {
  if at == none { return none }
  let (on, off) = (pieces.filter(((p, _)) => _beside(p, at, width)),
    pieces.filter(((p, _)) => not _beside(p, at, width)))
  if on == () or off == () { return none }
  let low = on.map(((p, h)) => p.y + if h == none { 0pt } else { h })
  if at.y <= calc.max(..low) + 0.01pt { return none }
  at.y - _margin("top") + less()
}

// The same for the part `me`, `width` wide, with the notes of that page added back as typst printed
// them. A page's own columns each have notes of their own, which their places do not tell apart, so
// there it is none where the page has any.
#let _page-end-of(me, at, pieces, width) = if at != none {
  let on() = {
    let printed = query(footnote.entry)
    printed.slice(_from-page(printed, at.page), _from-page(printed, at.page + 1))
  }
  if page.columns == 1 or on() == () {
    _page-end(at, pieces, () => (_notes-printed(width, from: me.page() - 1).foot)(
      on().map(e => e.note)), width: width)
  }
}

// Whether a part that starts its columns at `tops`, `across` of them on a page, ran on from the
// first page, or the first of the page's own columns.
#let _ran-on(tops, across) = tops.len() > across or tops.dedup(key: p => p.page).len() > 1

// What a column of the part `me` holds, on the page the part starts on and on one after it:
// `rooms`, as press reckons both from the height typst gives the part, put right by what typst's
// last pass set there, for a part that ran on. What typst gives leaves out much that takes room on
// those pages: the notes of the words above the part, a head or a foot that a table repeats on each
// page, a cell's padding. The place at the foot beside the part, `foot`, shows where a page ends
// for it, as _page-end says, but not in a list or a block. There its columns do: where typst goes
// from one to the next of its own accord, all it set in the first fits there, and what it set at
// the top of the next does not.
//
// `pieces` are what the part holds, in order, each its place and its height, or none for one taller
// than a page, and `gap` is what is between two. `tops` are the places its columns start, `width`
// how wide they are together, and `breaks` the pieces that a column break of press's own was
// before.
#let _rooms(rooms, me, foot, pieces, tops, width, breaks, gap: 0pt) = {
  let start = tops.first()
  let end = if foot != none {
    // One that goes past the foot breaks there.
    let pieces = pieces.map(((p, h)) => (p, if h != none and p.y + h <= foot.y + 0.01pt { h }))
    _page-end-of(me, foot, pieces, width)
  }
  let top = if end != none { _next-top(foot, width, () => tops) }
  if top != none { return (foot.y - start.y, end - top) }

  // A place in a column can be further across it than its top is, and as much in each.
  let across = pieces.first().first().x - start.x
  let column(p) = {
    let on = range(tops.len()).filter(c => tops.at(c).page == p.page)
    if on != () { on.sorted(key: c => calc.abs(tops.at(c).x + across - p.x)).first() }
  }
  // At least and at most, on each of the two.
  let held = ((0pt, calc.inf * 1pt),) * 2
  for (i, ((p, h), (q, next))) in pieces.windows(2).enumerate() {
    let (from, to) = (column(p), column(q))
    if h == none or from == none or to == none or from == to or i + 1 in breaks { continue }
    // One that breaks, or that the next goes under the end of, does not show where its column ends.
    if calc.abs((q.y - tops.at(to).y).pt()) > 0.1 { continue }
    let top = tops.at(from)
    // In a page's own columns, the next is a page after the first, as wide as the part away.
    let k = int(top.page != start.page or calc.abs(top.x - start.x) >= width)
    let (end, (least, most)) = (p.y + h - top.y, held.at(k))
    held.at(k) = (calc.max(least, end),
      if next == none { most } else { calc.min(most, end + gap + next) })
  }
  // Where the part starts as far down its first page as on the next, the two have the same room,
  // and what either shows holds for both. A note on the first can be another cell's, and take only
  // its.
  let later = tops.find(p => p.page != start.page)
  if (later != none and calc.abs((later.y - start.y).pt()) < 0.1
    and query(footnote.entry).all(e => e.location().page() != start.page)) {
    held = ((calc.max(..held.map(h => h.at(0))), calc.min(..held.map(h => h.at(1)))),) * 2
  }
  rooms.zip(held).map(((room, (least, most))) =>
    calc.max(least, if room < most { room } else { most - 0.02pt }))
}

// The page that each of `hs`, units or rows, lands on, 0 the first, as typst's columns fill:
// `across` of them a page, `gap` apart down each, with room for `left` on the first page and `page`
// on those after it. A column takes what fits, and one on the first page too short for what comes
// next takes nothing. What is taller than a whole page's column goes where it is, as typst puts it
// there: broken, or past the column's foot.
#let _leaves(hs, left, page, across, gap: 0pt) = {
  let (leaf, col, used, on) = (0, 0, 0pt, ())
  for h in hs {
    while (used + h > (if leaf == 0 { left } else { page }) + 0.01pt
        and not (used == 0pt and leaf > 0)) {
      (col, used) = (col + 1, 0pt)
      if col == across { (leaf, col) = (leaf + 1, 0) }
    }
    on.push(leaf)
    used += h + gap
  }
  on
}

// Whether `of` is in a table's cell, which typst's first pass does not know.
#let _in-cell(of) = query(selector(of).within(table)) != ()

// A part in columns splits its last page level by where typst's last pass put it, so its end is
// right a pass after its start is. Were the next to take its own start from that, a document with
// four such parts would take more than the five passes typst has. So each says in a mark,
// `<press-run>`, where it ends by the room it starts with, and _room-now goes from one to the next
// on one pass.
//
// The mark at the start of the part `of`, `width` wide, holds, as typst's last pass had them:
// `foot`, how far down the paper its page ends, which a note can make less than on the pages after
// it; `top`, where its columns start on those, and `page`, how much they hold; `first`, the least
// room it starts in; `over`, the gap above it; and whether it is in a table's `cell`.
// `ends(left, page)` says how many pages on it ends with `left` of its first, and how far down, or
// is none where only typst knows, and `drawn` is what it said for the room the part was drawn in.
// The mark at its end holds `of`.
//
// In a table's cell, typst gives a part no more of the cell's last page than what is on it, and
// says nothing of a head or a foot it repeats, so one that has yet to run past a page there knows
// none of the first three, and holds none. One that did on an earlier pass holds what it saw then,
// or its mark would change on the last pass, where the part fits its page again.
//
// The lengths are rounded: press comes to one in more ways than one, and a mark that holds another
// last digit is another to typst, with no place for a pass.
#let _run(of, width, left: none, foot: none, top: none, page: 0pt, first: 0pt, ends: none) = {
  let to(h) = calc.round(h.to-absolute().pt(), digits: 2) * 1pt
  let ends = if ends != none { (..of) => { let (on, down) = ends(..of); (on, to(down)) } }
  let cell = _in-cell(of)
  let held = if cell and top == none {
    let was = query(<press-run>).find(m => m.value.of == of)
    if was == none or not was.value.cell { (foot: none, top: none, page: none) } else {
      let (top, page) = was.value
      (foot: if page != none { top + page }, top: top, page: page)
    }
  } else {
    let top = if top != none { top } else { _margin("top") + _padded-by(of, page).first() }
    (foot: to(if foot != none { foot } else { top + page }), top: to(top), page: to(page))
  }
  (of: of, width: to(width), ..held, first: to(first), cell: cell,
    over: to(if block.above == auto { par.spacing } else { block.above }), ends: ends,
    drawn: if left != none and ends != none { ends(left, page) })
}

// Where typst's last pass set something, a page and how far down the paper.
#let _place-of(loc) = { let p = loc.position(); (leaf: p.page, x: p.x, y: p.y) }

// What is between the end of one part in columns, at `from`, and the start of the next, `run`, at
// `to`: each piece by `how` it goes on to a page, and how `tall` it is with the gap under it. Text
// "runs" on from page to page, a part of press's "breaks" or is kept "whole", and a heading
// "leads", and goes with what is under it. typst says only where each starts, so one that the next
// page starts after is measured, and says how much it left to `spare`, and how many `pages` on and
// how far down, `y`, the next is. What typst shows nothing of, as a block, is in the height of the
// piece before it.
#let _pieces-between(from, to, run) = {
  let inner = selector.or(par, heading, list)
  let things = query(selector.or(inner, enum, terms, table, figure, raw.where(block: true),
    math.equation.where(block: true), <press-fit-size>, <press-fit-end>).after(from).before(to))
  let pieces = ((at: _place-of(from), how: "gap"),)
  // The part of press's the next things are in, and how many of them a rule set in a heading.
  let (inside, skip) = (none, 0)
  for it in things {
    let at = _place-of(it.location())
    if skip > 0 { skip -= 1 } else if it.func() != metadata {
      if inside != none { continue }
      let leads = it.func() == heading
      if leads { skip = query(inner.within(it.location())).len() }
      pieces.push((at: at, how: if leads { "leads" } else { "runs" }, it: it))
    } else if inside == none and "size" in it.value {
      inside = it.value.of
      let tall = it.value.size.first()
      let whole = type(tall) == length and tall <= run.page
      pieces.push((at: at, how: if whole { "whole" } else { "breaks" }))
    } else if "size" not in it.value and it.value.of == inside {
      inside = none
      pieces.push((at: at, how: "gap"))
    }
  }
  // Where the part went on to another page alone, `of`, before its columns, stayed under the rest.
  let (at, before) = (_place-of(to), _place-of(run.of))
  if before.leaf != at.leaf { pieces.push((at: before, how: "gap")) }
  let foot = run.top + run.page
  pieces.zip(pieces.slice(1).map(p => p.at) + (at,)).map(((piece, next)) => {
    let (y, pages) = (piece.at.y, next.leaf - piece.at.leaf)
    let atop = next.y <= run.top + 3pt
    if pages == 0 or piece.how != "gap" and not atop {
      return (how: piece.how, tall: pages * run.page + next.y - y, spare: none)
    }
    let h = if "it" in piece {
      let it = text(size: _size-round(run.of), piece.it)
      calc.min(foot - y, measure(it, width: _notes-width(auto)).height)
    } else { 0pt }
    (how: piece.how, tall: h + run.over, pages: pages, y: next.y,
      spare: if atop { foot - y - h - run.over } else { calc.inf * 1pt })
  })
}

// Where `run` starts, where the part before it ends at `end`: the `pieces` between the two are set
// again from there.
#let _start-under(end, pieces, run) = {
  // How much of a page each has to have to start on it, and `run` itself, `first`, where some lines
  // of a text, `line` tall, do. From the last one back, as a heading has what is under it.
  let least(line) = pieces.rev().fold((run.first,), (under, p) => under + (
    if p.how == "gap" { 0pt } else if p.how == "leads" { p.tall + under.last() } else if (
      p.how == "whole") { p.tall } else {
        // A part of press's has its label and its padding with the lines.
        calc.min(p.tall, (if p.how == "breaks" { 5em } else { line }).to-absolute())
      },)).rev()
  let (some, most) = (least(1em), least(5em))
  let (leaf, y) = (end.leaf, end.y)
  let foot = run.top + run.page
  for (i, p) in pieces.enumerate() {
    if y + some.at(i) > foot { (leaf, y) = (leaf + 1, run.top) }
    y += p.tall
    while y - run.over > foot { (leaf, y) = (leaf + 1, y - run.page) }
    // typst shows no page break, only that what follows went on though there was room for it. It
    // stays at the page's top then, or under a block there that typst shows nothing of.
    if p.spare != none and p.spare > most.at(i + 1) { (leaf, y) = (leaf + p.pages, p.y) }
  }
  if y + run.first > foot { (leaf: leaf + 1, y: run.top) } else { (leaf: leaf, y: y) }
}

// The parts that start elsewhere on this pass than on typst's last, of those whose starts and ends
// `marks` are, in order: each its `of`, and the room it has `left` on the page it starts on.
#let _runs-moved(marks) = {
  let stands(a, b) = a.leaf == b.leaf and calc.abs((a.y - b.y).pt()) < 0.05
  // Whether a footnote is between two places: typst alone knows what room it takes, and where.
  let noted(from, to) = query(selector(footnote).after(from).before(to)) != ()
  // The start of the last part in a table's cell that showed its page, or of the first, which one
  // there that did not goes by.
  let shows(m) = m.value.at("cell", default: false) and m.value.page != none
  let like = marks.find(shows)
  // Where the last of the marks is, `was` on typst's last pass and `now`, and the parts so far.
  let (last, runs, moved) = (none, (), ())
  for m in marks {
    let (loc, run) = (m.location(), m.value)
    let at = _place-of(loc)
    let now = at
    if "page" in run {
      if shows(m) { like = m }
      // The mark of typst's first pass does not say that its part is in a cell.
      let unseen = run.page == none or run.drawn == none and _in-cell(run.of)
      if unseen and like != none {
        let (top, page) = like.value
        run += (top: top, page: page, foot: top + page)
      }
      let known = not unseen or like != none
      // One beside the last, as in the next cell of a row, does not move with it.
      if (known and last != none and not stands(last.was, last.now)
        and (at.leaf, at.y) > (last.was.leaf, last.was.y)
        and calc.abs((at.x - last.was.x).pt()) < run.width.pt() / 2 and not noted(last.loc, loc)) {
        now = _start-under(last.now, _pieces-between(last.loc, loc, run), run)
      }
      let left = if known {
        let foot = run.top + run.page
        (if now.leaf == at.leaf { calc.min(run.foot, foot) } else { foot }) - now.y
      }
      // Whether it ends where it did: it is drawn as it was, wherever press reckons that to end.
      let still = if not stands(at, now) {
        moved.push((of: run.of, left: left))
        false
      } else if not known { true } else if unseen {
        run.drawn != none and run.drawn.first() == 0
      } else { run.ends != none and run.drawn == (run.ends)(run.foot - at.y, run.page) }
      runs.push((..run, loc: loc, was: at, now: now, left: left, still: still))
    } else {
      let run = runs.find(r => r.of == run.of)
      if run != none and not run.still and not noted(run.loc, loc) {
        if run.ends == none {
          // As far past the last mark as it was, over as many pages.
          let (was, from) = if last == none { (run.was, run.now) } else { (last.was, last.now) }
          let y = from.y + (at.leaf - was.leaf) * run.page + at.y - was.y
          let on = calc.max(0, calc.ceil((y - run.top) / run.page - 1.0001))
          now = (leaf: from.leaf + on, y: y - on * run.page)
        } else {
          let (on, down) = (run.ends)(run.left, run.page)
          now = (leaf: run.now.leaf + on, y: (if on == 0 { run.now.y } else { run.top }) + down)
        }
      }
    }
    last = (loc: loc, was: at, now: now)
  }
  moved
}

// The room the part `me` has left on the page it starts on, or none where that is what typst's last
// pass shows. Each asks for the parts near it alone: of those further back in a long document, most
// stand by the time the near ones do, and asking for them all would take the memory of each again.
#let _room-now(me) = {
  let (marks, some) = (query(<press-run>), 64)
  let from = calc.quo(query(selector(<press-run>).before(me)).len(), some) * some
  let near = marks.slice(calc.max(0, from - some), calc.min(from + some, marks.len()))
  let mine = _runs-moved(near).find(m => m.of == me)
  if mine != none { mine.left }
}

// The least height that fits no page a group of units or a sheet is on, or none, by its `pieces`,
// its units or its rows, each its number, its place on typst's last pass and its height. One too
// tall for what is between the head and the foot a table repeats there, which `full`, the height
// typst gives, takes in, is drawn past the page's end, and all after it below. The `end` of them
// all is still at the page's, since typst makes nothing taller than its page. As _cut does, this
// reads the places only of what takes a good part of a page.
//
// In a page's own columns, the end can be in the one after a piece's, and says nothing of it, which
// _beside tells by how `width` wide the part is.
//
// typst draws a piece past the end only at the top of a page, so what is from there to the end of
// the page's text is a page's room at most. Any other piece too tall for that is found by it at
// once, and not a pass later each.
//
// `last` is the mark the pass before left where any of them was let break: `height`, what this gave
// then, or they would be kept whole again on the next, `broken`, their numbers, since a piece let
// break shows nothing of what one kept whole has room for, and `by`, the page's height typst gave
// then. Where it gives more now, what broke by that fits no page: typst gave it the height of a
// page after the cell's first, which is less the head and the foot, and measures by the first's,
// which is not. Notes on that page make its height less too, and they can go, but for a piece's
// `own`, which it takes along. So with another there, what the table leaves of a page says it.
#let _too-tall(pieces, full, width, end, last, own: _ => ()) = {
  let (height, broken, by) = if last == none { (none, (), none) } else { last.value }
  let less(i, h) = {
    if by == none or by >= full { return false }
    let at = last.location()
    let own = own(i).map(n => n.location())
    let others = query(footnote.entry)
      .filter(e => e.location().page() == at.page() and e.note.location() not in own)
    let (top, end) = _own-page(at, by)
    others == () or h > end - top + 0.01pt
  }
  let past = for (i, at, h) in pieces {
    if not _is-tall(h, full) { continue }
    if i in broken {
      if by != none and by < h - 0.01pt and h <= full and less(i, h) { (h,) }
      continue
    }
    let (p, end) = (at(), end())
    if p == none or end == none or not _beside(p, end, width) { continue }
    if p.y < end.y and p.y + h > end.y + 0.01pt {
      let page-h = _text-height()
      (calc.min(h, if page-h == auto { h } else { page-h - (p.y - _margin("top")) + 0.02pt }),)
    }
  }
  let heights = past + if height != none { (height,) }
  if heights not in (none, ()) { calc.min(..heights) }
}

// A table of any number of columns, two or twenty: `#sheet((auto, 1fr), ([Item], [Amount]), ..)`.
//
// `cols` is passed through to `table.columns` so the document keeps control of
// widths. The head is set in `head-weight` on `head-fill`, and every other row after it on
// `stripe-fill`, none for no stripes. `stroke` rules the cells given, none for no rules, and
// `blank-stroke` the blank ones, each a stroke or a dictionary of sides, a side it leaves out
// drawing none; a width alone draws in rule-hair. A table that is read draws no rule round its
// cells, since its head's fill and its stripes mark its rows, and a blank row draws one round
// each, a guide for the pen. `inset` is a cell's padding, a length or a dictionary of sides, a
// side it leaves out keeping press's.
//
// `size` exists because a fixed size pushed documents into writing their own per-cell
// wrapper just to get a different one.
//
// The header goes through `table.header`, so the PDF marks it as one, a screen reader reads it
// as the column labels rather than as data, and it repeats on every page the table spans.
// Without it a table crossing a page break leaves the reader with bare rows and no column
// labels — and on paper there is no scrolling back.
//
// A cell given as typst's `table.cell` keeps its span and its other fields, and a `table.hline`,
// `table.vline` or `table.footer` is drawn as in typst's table: a totals row is a footer,
// `table.footer(table.cell(colspan: 2)[Total], [82])`. The sheet places its cells in the order
// given, so a cell takes no `x` or `y`; rows a span ties together are kept together, as one row is.
// Under `across`, the footer closes the last column, and a line takes no `y`.
//
// A row is kept whole where it fits on a page. One that does not fit in what is left of the page
// starts the next, under the repeated header: split, the rest of it would open that page beside
// empty cells and read as a row of its own, with nothing in its first column. A row taller than a
// page splits, as it must, rather than run off the page's foot. typst knows a column's width only
// inside its cells, so each cell measures its words there, and the sheet reads the heights back
// on typst's next pass. `breakable: true` lets every row split, and `false` keeps every one
// whole, so that one taller than a page runs off its foot, as the audit then says.
//
// A row's footnotes stay on its page. typst alone can part them where a table breaks, and where it
// has, press breaks the sheet itself, and it is a table on each page: `paged`, below, says how, and
// where that is typst's to do.
//
// `blank` adds that many empty rows after the given ones, each `blank-height` tall, room to write
// in, for a log filled in by hand:
// `#sheet((auto, auto, 1fr), ([Date], [Size], [Notes]), blank: 6)`.
//
// `across` sets the sheet in that many columns, `gutter` apart, for a long, narrow list that would
// otherwise fill half the page's width: `#sheet((1fr, auto), ([Room], [Key]), across: 2, ..keys)`.
// It reads down each column, then the next, then the next page, with the header atop every column.
// typst flows the full pages, which keeps that order, but cannot balance columns, so where the sheet
// ends press splits its last rows between the columns by their measured height, not their count,
// and the columns end level, a row that wraps counted at its height. A sheet that fits on one page
// is balanced the same way.
// Each sheet's number is the audit's, which knows by it a head that typst prints again. The sheet
// knows its own marks by its place: typst has no number on its first pass, and a sheet that went by
// it learnt how tall its rows are a pass late.
#let _sheets = counter("press-sheet")

// A stroke's sides, as typst's table takes them, which it does unlike every other element. On a
// side a dictionary leaves out it draws a rule of its own, 1pt and black, or in a cell the table's,
// so each side left out is given as none. In a table read right to left it draws the side named
// left at the right and the one named right at the left, though not its insets', so there the two
// are given to it the other way about. Called in context.
#let _ruled(given) = {
  let given = _sided(given)
  if type(given) != dictionary or not given.keys().any(k => k in _side-names) { return given }
  let given = (rest: none, ..given)
  if _dir() == ltr { return given }
  given.pairs().map(((side, s)) => ((left: "right", right: "left").at(side, default: side), s))
    .to-dict()
}

#let sheet(cols, head, size: sz.micro, blank: 0, across: 1, gutter: 9pt, breakable: auto,
  stroke: none, blank-stroke: 0.4pt + rule-hair, inset: (x: 5pt, y: 4pt), head-fill: slate-tint,
  stripe-fill: paper-tint, head-weight: 700, blank-height: _pen, gap: part-gap, ..rows) = {
  assert(type(across) == int and across >= 1,
    message: "sheet(across:) takes a number of columns, 1 or more; got " + repr(across))
  assert(breakable in (auto, true, false),
    message: "sheet(breakable:) takes auto, true or false; got " + repr(breakable))
  // The sheet reads its padding side by side, so typst never sees a side it would refuse.
  let unknown = if type(inset) == dictionary {
    inset.keys().filter(k => k not in (.._side-names, "start", "end"))
  } else { () }
  assert(unknown.len() == 0, message: "sheet(inset:) takes no side named "
    + unknown.map(repr).join(", ", last: " or ") + "; a side is start, end, "
    + _side-names.join(", ", last: " or "))
  // A cell's padding at each of its sides. typst's table gives a side a dictionary leaves out its
  // own, 5pt, so the sheet gives each one: the side's own, its axis's, the rest's, or press's.
  let padding(inset) = {
    let given = if type(inset) == dictionary { inset } else { (rest: inset) }
    let own = (left: 5pt, right: 5pt, top: 4pt, bottom: 4pt)
    own.keys().map(side => {
      let axis = if side in ("left", "right") { "x" } else { "y" }
      let v = given.at(side, default: given.at(axis, default: given.at("rest",
        default: own.at(side))))
      assert(type(v) == length, message: "sheet(inset:) takes a length, or a dictionary of "
        + "sides, each a length: (x: 5pt, y: 4pt); got " + repr(inset))
      (side, v)
    }).to-dict()
  }
  // The padding above and below a cell's words, which a row's height takes in.
  let pad = { let p = padding(inset); p.top + p.bottom }
  let n = if type(cols) == int { cols } else { cols.len() }
  // A cell's code is set at the sheet's size, as its words are.
  let at-size(c, ..style) = {
    show raw: set text(size: size)
    set par(spacing: gap)
    text(size: size, ..style, c)
  }
  let is-a(c, ..kinds) = type(c) == content and kinds.pos().contains(c.func())
  // A cell given as typst's table.cell keeps its span and its other fields, its body set at the
  // sheet's size as every cell's is. A sheet places its cells in the order given.
  let unpack(c, ..style) = if is-a(c, table.cell) {
    let fields = c.fields()
    let body = fields.remove("body")
    assert("x" not in fields and "y" not in fields, message: "a sheet places its cells in the "
      + "order given, so its table.cell takes no x or y; typst's table places a cell by position")
    (body: at-size(body, ..style), fields: fields)
  } else { (body: at-size(..style)[#c], fields: (:)) }
  // The head's first cell, and the foot's, marks each print of it, on every page and in every
  // column, with the sheet's number, so the audit counts an item in it once. One that is only
  // measured is given none and marks nothing.
  let head-cells(me, number) = head.enumerate().map(((i, h)) => {
    let (body, fields) = unpack(h, weight: head-weight)
    assert(fields.at("rowspan", default: 1) == 1, message: "a sheet's head is one row")
    table.cell(..fields, if i > 0 or me == none { body } else {
      [#metadata("press-sheet-head " + str(number))]
      [#metadata((sheet: me, group: "head"))<press-sheet-edge>#body]
    })
  })
  // Each cell, with the place typst's table gives it: the next free one, along the rows, past
  // any a cell above spans down into. A span past the last column or over another cell is
  // typst's to refuse. A line or a footer of typst's table goes with the rows before it; a
  // footer closes the sheet.
  let entries = ()
  let foot = none
  let foot-of(foot, me, number) = {
    let (fields, kids) = foot
    let marked = me == none
    table.footer(..fields, ..for k in kids {
      if "line" in k { (k.line,) } else {
        (table.cell(..k.fields, if marked { k.body } else {
          [#metadata("press-sheet-foot " + str(number))]
          [#metadata((sheet: me, group: "foot"))<press-sheet-edge>#k.body]
        }),)
        marked = true
      }
    })
  }
  let taken = (:)
  let at = 0
  let place-of(i) = str(calc.rem(i, n)) + "," + str(calc.quo(i, n))
  let given = _positional("sheet", rows)
  for (i, c) in (..given, ..range(blank * n)).enumerate() {
    if i < given.len() and is-a(c, table.hline, table.vline) {
      let cell = entries.rev().find(e => "row" in e)
      let after = if cell == none { 0 } else {
        cell.col + cell.fields.at("colspan", default: 1)
      }
      entries.push((line: c, after: after))
      continue
    }
    if i < given.len() and is-a(c, table.footer) {
      let fields = c.fields()
      let kids = fields.remove("children")
      foot = (fields: fields, kids: kids.map(k => if is-a(k, table.hline, table.vline) {
        (line: k)
      } else { unpack(k) }))
      continue
    }
    let (body, fields) = if i < given.len() { unpack(c) }
      else { (body: box(height: calc.max(0pt, blank-height - pad)), fields: (:)) }
    while place-of(at) in taken { at += 1 }
    let (x, y) = (calc.rem(at, n), calc.quo(at, n))
    let (w, h) = (fields.at("colspan", default: 1), fields.at("rowspan", default: 1))
    for dx in range(w) { for dy in range(h) { taken.insert(place-of(at + dx + dy * n), true) } }
    entries.push((body: body, fields: fields, col: x, row: y, rows: h, blank: i >= given.len()))
  }
  // The rows a span ties together are kept together, as one group: a group is what a row is
  // alone, kept whole where it fits on a page, and in `across`, moved between columns whole.
  let groups = ((first: 0, entries: ()),)
  let end = -1
  for e in entries {
    if "row" in e {
      if end >= 0 and e.row > end { groups.push((first: e.row, entries: ())) }
      end = calc.max(end, e.row + e.rows - 1)
    }
    groups.last().entries.push(e)
  }
  assert(across == 1 or entries.all(e => "line" not in e or e.line.func() != table.hline
      or e.line.fields().at("y", default: auto) == auto),
    message: "sheet(across:) draws a table.hline where it is given among the rows, so it takes "
      + "no y")
  let rows-n = entries.filter(e => "row" in e).fold(0, (n, e) => calc.max(n, e.row + e.rows))
  // The sheet, or the part of it a column holds: `before` rows come ahead of these, so the
  // stripes run on from column to column. `me` is the sheet's place and `number` its number, where
  // the part is drawn.
  // Called in context, for its colours.
  let part(cells, before: 0, last: true, me: none, number: none, cols: cols) = {
    let (head, stripe) = (_cal(head-fill), _cal(stripe-fill))
    let presets = _presets()
    show table.cell: it => if it.y == 0 { _on-tint(presets, head-fill, it) }
      else if calc.odd(it.y + before) { _on-tint(presets, stripe-fill, it) } else { it }
    table(
      columns: cols,
      stroke: _stroked-in(presets, _ruled(stroke), rule-hair),
      inset: padding(_sided(inset)),
      fill: (_, y) => if y == 0 { head } else if calc.odd(y + before) { stripe } else { none },
      table.header(..head-cells(me, number)),
      ..cells,
      ..if last and foot != none { (foot-of(foot, me, number),) },
    )
  }
  // A line the table draws where its own fields say, whatever cells it is given among: down the
  // table, or across it at a row it names. In a part of the sheet that holds the rows from `from`
  // up to `to`, it is drawn as far as it runs there; the head, row 0, is in each. One that names no
  // column goes after the cell before it.
  let fixed(e) = e.line.func() == table.vline or e.line.fields().at("y", default: auto) != auto
  let lines-of(from, to) = for e in entries.filter(e => "line" in e and fixed(e)) {
    let fields = e.line.fields()
    let row(y) = if y <= 1 { y } else { calc.clamp(y - from, 1, to - from + 1) }
    if e.line.func() == table.vline {
      if fields.at("x", default: auto) == auto { fields.insert("x", e.after) }
      let (start, end) = (fields.at("start", default: 0), fields.at("end", default: none))
      let (top, foot) = (row(start), if end != none { row(end) })
      if foot != none { fields.insert("end", foot) }
      if foot == none and start <= to or foot != none and top < foot {
        (table.vline(..fields, start: top),)
      }
    } else if fields.y <= 1 or fields.y > from + 1 and (fields.y <= to + 1 or to == rows-n) {
      (table.hline(..fields, y: if fields.y <= 1 { fields.y } else { fields.y - from }),)
    }
  }
  // The cells of a group, let break where it is `over`, each holding what `probe` makes of it: a
  // mark, or a measure of itself in a place(), which takes no room. typst sets a cell's words by an
  // empty place() as it does by a full one, and not as by none, so a cell that measures itself keeps
  // it wherever it is drawn.
  let cells-of(group, over: false, probe: _ => none, lines: true) = {
    // A blank row's cells are ruled round, whatever rules the cells given.
    let ruled = _stroked-in(_presets(), _ruled(blank-stroke), rule-hair)
    group.entries.filter(e => lines or "row" in e or not fixed(e)).map(e => {
      if "line" in e { return e.line }
      let fields = e.fields
      if e.blank { fields.insert("stroke", ruled) }
      let own = fields.remove("breakable", default: auto)
      let b = if own != auto { own } else if breakable != auto { breakable } else { over }
      table.cell(..fields, breakable: b, {
        if breakable == auto { place(probe(e)) } else { probe(e) }
        e.body
      })
    })
  }
  // How many columns rows `rest` tall fill, none taller than `most` but for a row that is itself.
  let slack = 0.01pt
  let needs(rest, most) = {
    let count = 1
    let held = 0pt
    for h in rest {
      if held > 0pt and held + h > most + slack { count += 1; held = 0pt }
      held += h
    }
    count
  }
  // The rows shared between the columns of a page by height, each column's as a range of them.
  // `most` is the shortest the tallest column can be, found by halving between what an even share
  // would be and all of them. Then each column takes rows until it holds its share of what is left,
  // never past `most`, so where the rows cannot come out even, an earlier column is the longer.
  let shared(rest) = {
    let total = rest.sum()
    let low = calc.max(..rest, total / across)
    let most = total
    for _ in range(24) {
      let mid = (low + most) / 2
      if needs(rest, mid) <= across { most = mid } else { low = mid }
    }
    let shares = ()
    let i = 0
    for c in range(across) {
      let share = rest.slice(i).sum(default: 0pt) / (across - c)
      let held = 0pt
      let from = i
      while i < rest.len() and (c == across - 1
          or (held < share - slack and held + rest.at(i) <= most + slack)) {
        held += rest.at(i)
        i += 1
      }
      shares.push(range(from, i))
    }
    shares
  }

  // The width of each column where the sheet is `w` wide, as typst gives it: an auto column as wide
  // as its widest cell, a span counted in the last of the auto columns it crosses, and all of them
  // cut down alike where they do not fit. A sheet drawn a page at a time is a table on each, and
  // typst would size each one's columns by its own rows.
  let widths(w) = {
    let specs = if type(cols) == int { (auto,) * cols } else { cols }
    if auto not in specs { return specs }
    let is-fr(c) = type(c) == fraction
    let known = specs.map(c => if c == auto or is-fr(c) { 0pt } else {
      let c = 0pt + 0% + c
      c.ratio * w + c.length.to-absolute()
    })
    let room = w - known.sum()
    if room < 0pt { return specs }
    let row-of(cells) = {
      let at = 0
      for (body, fields) in cells {
        ((col: calc.rem(at, n), body: body, fields: fields),)
        at += fields.at("colspan", default: 1)
      }
    }
    let cells = (row-of(head.map(h => unpack(h, weight: head-weight)))
      + entries.filter(e => "row" in e)
      + if foot != none { row-of(foot.kids.filter(k => "body" in k)) } else { () })
    let crossed(e) = range(e.col, calc.min(n, e.col + e.fields.at("colspan", default: 1)))
    let frs = range(n).filter(x => is-fr(specs.at(x)))
    for x in range(n).filter(x => specs.at(x) == auto) {
      let own = cells.filter(e => {
        let over = crossed(e)
        over.rev().find(x => specs.at(x) == auto) == x and (over.len() == 1 or frs == ()
          or not frs.all(x => x in over))
      })
      known.at(x) = own.fold(0pt, (widest, e) => {
        let fields = e.fields
        for name in ("colspan", "rowspan") { let _ = fields.remove(name, default: none) }
        let alone = table(columns: 1, stroke: none, inset: padding(_sided(inset)),
          table.cell(..fields, e.body))
        calc.max(widest, measure(alone, width: room).width - crossed(e).map(x => known.at(x)).sum())
      })
    }
    let autos = range(n).filter(x => specs.at(x) == auto)
    if autos.map(x => known.at(x)).sum() > room {
      let (wide, left, fair) = (autos, room, 0pt)
      while wide != () {
        fair = left / wide.len()
        let within = wide.filter(x => known.at(x) <= fair)
        if within == () { break }
        left -= within.map(x => known.at(x)).sum()
        wide = wide.filter(x => x not in within)
      }
      for x in wide { known.at(x) = fair }
    }
    specs.enumerate().map(((x, c)) => if c == auto { known.at(x) } else { c })
  }

  // Where typst's last pass set each group of the sheet `me`, from the top of its first cell, with
  // how tall `tall` says it is.
  let groups-of(me, tall) = query(selector(<press-sheet-cell>).after(me))
    .filter(m => m.value.sheet == me).dedup(key: m => m.value.group).map(m => {
      let p = m.location().position()
      (p + (y: p.y - padding(inset).top), tall.at(m.value.group))
    })

  // Where typst's last pass set the foot of the page beside the sheet `me`, or none.
  let foot-of(me) = {
    let foot = query(selector(<press-sheet-foot>).after(me)).find(m => m.value.sheet == me)
    if foot != none { foot.location().position() }
  }

  // Where the sheet `me` set its columns' tops on typst's last pass, by the head each one has.
  let tops-of(me) = query(selector(<press-sheet-edge>).after(me))
    .filter(m => m.value.sheet == me and m.value.group == "head").map(m => {
      let p = m.location().position()
      p + (y: p.y - padding(inset).top)
    })

  // The least height that fits no page the sheet `me` is on, as _too-tall has it, or none, by how
  // tall each group is with the footer under it.
  let cut-from(me, tall, full, width, head-h) = if tall.any(h => _is-tall(h, full)) {
    let own(name) = query(selector(name).after(me)).find(m => m.value.sheet == me)
    let (last, end) = (own(<press-sheet-cut>), own(<press-sheet-end>))
    let broken = if last == none { () } else { last.value.broken }
    let pieces = groups-of(me, tall)
    let by-rows = _too-tall(pieces.enumerate().map(((g, (p, h))) => (g, () => p, h)), full, width,
      () => if end != none { end.location().position() }, last)
    // Where the sheet ran on, where its page ended shows a page's room as well, and to every row at
    // once: a sheet of many tall rows would not settle by what each shows of itself.
    let foot = foot-of(me)
    let page-end = _page-end-of(me, foot, pieces.enumerate().map(((g, (p, h))) =>
      (p, if g not in broken { h })), width)
    let top = if page-end != none { _next-top(foot, width, () => tops-of(me)) }
    let by-page = if top != none { page-end - top - head-h + 0.02pt }
    let least = (by-rows, by-page).filter(h => h != none)
    if least != () { calc.min(..least) }
  }

  // The pages of a sheet whose rows hold footnotes, each as its columns' groups; none for typst to
  // break it, and "kept" where what holds it is kept whole, and nothing in it can break. Read in
  // context, by typst's last pass.
  //
  // typst sets the notes of all that fits a page first, then lays the page out again in the room
  // they leave. A table's rows that no longer fit start the next page and leave their notes behind,
  // and a note that does not fit goes there without its row (typst/typst#5314). So where one did, press
  // breaks the sheet itself, by the room each row's notes take, and draws each page's rows as a
  // block kept whole, which typst moves with its notes. It goes on so once it has begun, since the
  // notes are then right, and typst alone would part them again.
  let paged(me) = {
    if (breakable == true or _is-held() or entries.len() == 0
        or query(footnote) == ()) { return none }
    // Set to the middle or the foot of a page, it starts wherever its rows leave it.
    if align.alignment.y in (horizon, bottom) { return none }
    let own(name) = query(selector(name).after(me)).filter(m => m.value.sheet == me)
    let (end, sizes) = (own(<press-sheet-end>), own(<press-sheet-size>))
    if end == () or sizes == () { return none }
    // Once a row splits for its notes, it does for good: with its notes right, nothing says why.
    let said = own(<press-sheet-cut>).at(0, default: none)
    if said != none and said.value.split != () { return said.value.split }
    let size-mark = sizes.first()
    let width = size-mark.value.width
    let page-of(it) = it.location().page()
    let last = own(<press-sheet-page>)
    // How many of `marks` the fullest page has. More pages of the sheet's than the page has columns
    // are in a block kept whole, where the column break between them does nothing, or in columns()
    // that share a page's notes, and typst breaks those. That costs it passes to find, so what the
    // sheet shows sooner is read below.
    let on-one(marks) = calc.max(0, ..marks.map(p => marks.filter(q => q == p).len()))
    let columns = page.columns
    if own(<press-sheet-kept>) != () or on-one(last.map(page-of)) > columns { return "kept" }

    // The document's notes as typst printed them, in the order of their pages, and those from the
    // page before `me` on. A long document has many, and each of its sheets reads only its own.
    let printed = query(footnote.entry)
    let from-page = _from-page.with(printed)
    let near = from-page(me.page() - 1)
    // Each group's notes, and the first head's and foot's, which every page prints its own of.
    let notes = (head: (), foot: ())
    for g in range(groups.len()) { notes.insert(str(g), ()) }
    let (owner, start, seen, parted, noted, drawn) = (none, none, (), false, (), 0)
    let firsts = ()
    let held = selector.or(footnote, <press-sheet-cell>, <press-sheet-edge>)
    for m in query(held.after(me).before(end.first().location())) {
      if m.func() == footnote {
        if type(m.body) == label { continue }
        // Notes print in the order of their numbers, so its own is most often the next.
        let is-its(e) = e.note.location() == m.location()
        if near >= printed.len() or not is-its(printed.at(near)) {
          let on-from = printed.slice(calc.min(near, printed.len())).position(is-its)
          near = if on-from != none { near + on-from } else { printed.position(is-its) }
        }
        let on = if near == none { page-of(m) } else { page-of(printed.at(near)) }
        near = if near == none { printed.len() } else { near + 1 }
        if on != page-of(m) { parted = true }
        noted.push(on)
        if owner != none { notes.at(owner).push(m) }
      } else if m.value.sheet == me {
        owner = str(m.value.group)
        if start == none and owner == "0" { start = m.location().position() }
        if type(m.value.group) == int and page-of(m) == start.page { drawn = m.value.group + 1 }
        if m.value.at("first", default: false) { firsts.push(m.location().position()) }
        if owner in ("head", "foot") {
          if owner in seen { owner = none } else { seen.push(owner) }
        }
      }
    }
    // Across columns, press shares the last page's rows, and which rows are its own takes what the
    // notes of the rest leave of their pages: so it breaks such a sheet itself wherever it runs on.
    let runs = across > 1 and firsts.map(f => f.page).dedup().len() > 1
    if start == none or last == () and not parted and (not runs or notes.values().flatten() == ()) {
      return none
    }
    // In a unit() or a list that breaks, typst finds a page's notes only once it has set the page.
    // A first page of the sheet's that fits there but for its notes then goes on to the next and
    // leaves them behind, or stays, and its notes go on. So press sends it on itself, by what comes
    // before it, `sent`: a block taller than the page has left, which a space takes back, or a
    // column break. typst takes what is alone above the sheet along with a block, a list item's
    // number or a heading, and a break leaves it. A mark before that, and one in it, show where the
    // sheet began. What each pass finds, the size mark tells the next.
    let told(name) = size-mark.value.at(name, default: none)
    let spot(name) = own(name).first().location().position()
    let sent = told("sent")
    let behind = noted.any(page => page < start.page)
    // Whether what is above the sheet stayed on the page it left, or what sends it on did.
    let stayed = last != () and spot(<press-sheet-above>).page < start.page
    let pinned = sent != none and spot(<press-sheet-began>).page < start.page
    let away = pinned or stayed
    let from = if pinned { spot(<press-sheet-began>) } else if away { spot(<press-sheet-above>) }
    if away {
      // typst drops the gap before what it takes to the next page.
      let gap = if pinned { 0pt } else if block.above == auto { par.spacing } else { block.above }
      start = from + (y: from.y + gap.to-absolute())
    }
    // The notes above the sheet on its first page. A note of something beside it, in a grid's next
    // cell or a float, takes room on a page of its own, and typst shares that out. Neither is more
    // than a page away.
    let (closing, whole) = (end.first().location(), selector(footnote))
    let above-it = ()
    for f in query(whole.before(me)).rev() {
      if page-of(f) > start.page { return "kept" }
      if page-of(f) < start.page - 1 { break }
      if type(f.body) != label and page-of(f) == start.page { above-it.push(f) }
    }
    let foot-of-it = closing.position()
    for f in query(whole.after(closing)) {
      let at = f.location().position()
      if at.page > foot-of-it.page + 1 { break }
      if (at.page < foot-of-it.page
          or at.page == foot-of-it.page and at.y < foot-of-it.y - slack) { return "kept" }
    }

    let (height: height-of, rule, foot: under) = _notes-printed(width, from: me.page() - 1,
      known: () => _size-round(me))
    let foot-on(page) = under(printed.slice(from-page(page), from-page(page + 1)).map(e => e.note))
    // A page's height with no note on it. typst gives what it breaks a page after its first less
    // the notes there, and the last page of a table's cell as tall as what is on it: so none it
    // gave the sheet, its notes added back, is more than the page, and the sheet keeps the most it
    // saw.
    let tops = tops-of(me)
    let above(full, ..unseen) = _above(full, start, () => tops, ..unseen)
    // One that has not run on shows no more than how much less its page is.
    let above-here(full) = {
      let ran-on = _short(full) <= 0.01pt or _seen(start, () => tops) != none
      above(full, unseen: if ran-on { auto } else { _padded-by(me, full).first() })
    }
    let full = calc.max(size-mark.value.at("page", default: 0pt), ..sizes.map(m => {
      let (full, foot) = (m.value.full, () => foot-on(page-of(m)))
      let page = if page-of(m) > page-of(size-mark) { full + calc.min(_short(full), foot()) } else {
        _page-full(full, foot, above: above(full, unseen: 0pt))
      }
      _under(page, _seen(start, () => tops))
    }))

    let w = ((width - gutter * (across - 1)) / across).to-absolute()
    let cols = widths(w)
    let height(cells, ..given) = measure(block(width: w, part(cells, ..given, cols: cols))).height
    let head-h = height((), last: false)
    let foot-h = height(()) - head-h
    // Across one column, a footer typst repeats is on every page, and otherwise it closes the last.
    let each = across == 1 and foot != none and foot.fields.at("repeat", default: true)
    let tall = groups.map(g => height(cells-of(g, lines: false), last: false) - head-h)
    if not each { tall.last() += foot-h }
    let around = head-h + if each { foot-h } else { 0pt }
    // typst leaves a foot that a table round the sheet repeats out of all of those. A page the
    // sheet broke itself has nothing of it but where it began, and shows its end all the same.
    let with-foot = tall.map(h => h + around - head-h)
    let pieces = if away { ((from, 0pt),) } + groups-of(me, with-foot)
    // The top of the sheet, which its first row's cell is under.
    if not away { start.y -= padding(inset).top + head-h }
    // In a table's cell typst gives a page without what the table repeats on it, and the last one
    // as only what is there. So a sheet there goes by the table, which it reads once: the tables
    // before it change as the sheets above it settle. Its foot says less: in a list in the cell, it
    // can stand no lower than what the sheet had on the page when typst first measured it.
    let cell = told("cell")
    if cell == none { cell = _table-ends(me) }
    if cell != none {
      // How far down a page the sheet starts, on the next where it ran on: words can be above it on
      // its first.
      let at = _seen(start, () => tops)
      if at == none { at = start.y - _margin("top") }
      cell = _padded(cell, size-mark.value.full, at: at)
    }
    let end = if cell == none {
      _page-end(foot-of(me), pieces, () => foot-on(foot-of(me).page))
    }
    if cell != none { full = cell.at(1) - cell.first() }
    if end != none { full = end - _seen(start, () => tops) }
    // A sheet on one page all the same, in a figure or too tall for it, is in a block kept whole.
    // Its rows in more columns of a page than it and the page have are in columns().
    let stood = firsts.map(f => (f.page, f.x)).dedup()
    let in-figure = query(selector(<press-sheet-end>).within(figure)).any(m => m.value.sheet == me)
    if last == () and (on-one(stood.map(((p, _)) => p)) > across * columns
        or stood.map(((p, _)) => p).dedup().len() == 1 and stood.len() <= across
        and (in-figure or needs(tall, full - around) > across)) { return "kept" }

    let taken = range(groups.len()).map(g => height-of(notes.at(str(g))))
    let (on-head, on-foot) = (height-of(notes.head), height-of(notes.foot))
    // What the tallest column of a page can hold beside the notes of its rows, which take `taken`,
    // and of the head in each column. It is less by twice the slack a fit is given, or a note that
    // fits only by rounding goes to the next page alone.
    let left(room, taken) = {
      let taken = taken + on-head * across + on-foot
      room - around - 2 * slack - if taken == 0pt { 0pt } else { taken + rule }
    }
    // A row too tall for a page with its notes splits.
    let too-tall(room) = tall.zip(taken).enumerate()
      .filter(((_, (h, n))) => h > left(room, n) + slack).map(((g, _)) => g)
    let split = if breakable == auto { too-tall(full) } else { () }
    if split != () { return split }
    if too-tall(full) != () { return none }
    // Nor where one is too tall for what a table round the sheet leaves of it.
    let cut = cut-from(me, with-foot, full, width, head-h)
    if cut != none and with-foot.any(h => h > cut - slack) { return none }

    // A page holds as many groups as fit its columns above their notes, shared between them. The
    // first is what is left of the page the sheet starts on, under notes already on it; or where
    // its first row does not fit there with its own, the next page, where typst will move it.
    let before = height-of(above-it)
    let over = if cell != none { cell.first() } else { above-here(full) }
    // The titles over it go along to the page it goes on to, and take their room there: those
    // typst's last pass left on the page before, and all of them where it goes on from here.
    let titles = _titles(me, start)
    let titles-to(page) = titles.filter(t => t.page < page).map(t => t.height).sum(default: 0pt)
    let room = _left(full, at: start, above: over) - titles-to(start.page)
    let next = tall.first() > left(room, before + taken.first()) + slack
    let here = room
    let fill(room, before) = {
      let (pages, t) = ((), 0)
      while t < tall.len() {
        let fits(k) = {
          let rest = tall.slice(t, t + k)
          let most = left(room, before + taken.slice(t, t + k).sum())
          calc.max(..rest) <= most + slack and needs(rest, most) <= across
        }
        // The most that fit, by halving: one more only ever takes more.
        let (k, over) = (1, tall.len() - t + 1)
        while over - k > 1 {
          let mid = calc.quo(k + over, 2)
          if fits(mid) { k = mid } else { over = mid }
        }
        pages.push(shared(tall.slice(t, t + k)).filter(s => s != ()).map(s => s.map(i => t + i)))
        (t, room, before) = (t + k, full, 0pt)
      }
      pages
    }
    let pages = if not next { fill(here, before) }
    // One that has gone on from here with as many rows as fit it now does so again.
    if away and not next and pages.first().flatten().len() == told("tried") { next = true }
    let on-next = full - titles-to(start.page + 1)
    if next { pages = fill(on-next, 0pt) }
    // Notes left behind can be of a row too many, as where a heading came along to the page and
    // took its room, and fewer rows then settle it.
    let fewer = pages.first().flatten().len() < drawn
    // What sends the sheet on is at `least` as tall as what the page has left, and at `most` as
    // what the next has above the notes there. It is between the two, since press can take either
    // for less than it is: typst can have set a note on two pages. Where the next page has no room
    // for it, it is a break.
    let most = {
      let on = pages.first().flatten().map(g => notes.at(str(g))).flatten()
      on-next - under(notes.head + on + notes.foot) - 0.1pt
    }
    // Where no page has room for the first row under the titles, with its notes, a block would take
    // them to one all the same. A break leaves them.
    let under-titles = titles == () or tall.first() <= left(on-next, taken.first()) + slack
    let send(least) = if under-titles and least <= most { (least + most) / 2 } else { auto }
    // The page the sheet left, and how many it is after the last part or note before the sheet: a
    // sheet above can take a page more from one pass to the next.
    let from-on = calc.min(start.page, ..noted)
    let after() = {
      let before = query(selector.or(footnote, <press-fit-end>, <press-sheet-end>).before(me))
      from-on - if before == () { 0 } else { page-of(before.last()) }
    }
    let short = if last != () { told("short") } else if behind or next { after() }
    // Where the sheet opens a part's body, _body's mark says whether it left the title there.
    if sent == none and last != () and behind and not stayed {
      let before(name) = query(selector(name).before(me)).at(-1, default: none)
      let (body, first) = (before(<press-body>), before(<press-first>))
      if body != none and page-of(body) < start.page and query(selector(<press-fit-end>)
        .after(body.location()).before(me)) == () {
        let (at, top) = (spot(<press-sheet-above>), first.location().position())
        stayed = (at.page == top.page and calc.abs(at.x - top.x) < 1pt
          and calc.abs(at.y - top.y) < 1pt)
      }
    }
    let by = if sent == none {
      if last == () or not (behind and not fewer or next and parted) { none
      } else if behind and (stayed or drawn > 1 and short != after()) {
        // A break leaves nothing alone where something above the sheet stayed. And where the first
        // row was not too tall for the page the sheet left, `short`, it had too many rows for it,
        // and a break shows where it began. One row can only be too tall.
        auto
      } else {
        let there = printed.slice(from-page(from-on), from-page(from-on + 1)).map(e => e.note)
        let own = notes.head + notes.foot + notes.at("0")
        let need = around + tall.first() + under((there + own).dedup(key: f => f.location()))
        send(0.1pt + if behind { need } else { calc.min(need, here) })
      }
    } else if behind and sent.by != auto and not fewer {
      // The block and the sheet went on and left the notes: the next page had no room for both.
      auto
    } else if away and not next { none
    } else if away and sent.by == auto and not sent.last { send(here + 0.1pt) } else { sent.by }
    // With how many rows it left the page, though as many fit it.
    let tried = if last != () and behind and not fewer { drawn } else { told("tried") }
    (pages: pages, cols: cols, each: each, page: full, cell: cell,
      sent: if sent != none and by == sent.by { sent } else if by != none {
        (by: by, last: sent != none or stayed)
      }, short: short, tried: tried)
  }

  _sheets.step()
  context {
    // A sheet knows its own marks by its place, which typst has from its first pass on; its number
    // is for the audit, which reads it in the head.
    let (me, number) = (here(), _sheets.get().first())
    let mark(name, ..held) = [#metadata((sheet: me, ..held.named()))#name]
    let plan = paged(me)
    mark(<press-sheet-from>)
    place(bottom + left, mark(<press-sheet-foot>))
    if type(plan) == dictionary {
      let firsts = groups.map(g => g.first)
      for (i, page-cols) in plan.pages.enumerate() {
        let by = if i == 0 and plan.sent != none { plan.sent.by }
        if i == 0 {
          place(left, mark(<press-sheet-above>))
          if by != none {
            block(.._bare, breakable: false, height: if by == auto { 0pt } else { by },
              mark(<press-sheet-began>))
          }
          if type(by) == length { v(-by) }
        }
        if i > 0 or by == auto { colbreak() }
        let parts = page-cols.enumerate().map(((c, on)) => {
          let (from, to) = (firsts.at(on.first()), firsts.at(on.last() + 1, default: rows-n))
          part(lines-of(from, to) + on.map(g => cells-of(groups.at(g), lines: false,
              probe: _ => mark(<press-sheet-cell>, group: g))).flatten(),
            before: from, me: me, number: number, cols: plan.cols, last: plan.each or to == rows-n)
        })
        // Only the first can have a heading before it.
        block(.._bare, ..if i == 0 { _led } else { (breakable: false) },
          ..if type(by) == length { (above: 0pt) }, _held({
          place(layout(s => mark(<press-sheet-size>, width: s.width, full: s.height,
            page: plan.page, cell: plan.cell, sent: plan.sent, short: plan.short,
            tried: plan.tried)))
          mark(<press-sheet-page>)
          if across == 1 { parts.first() }
            else { grid(columns: (1fr,) * across, gutter: gutter, align: top, ..parts) }
        }))
        if i == 0 { _led-end }
      }
    } else {
      let split = if type(plan) == array { plan } else { () }
      layout(region => context {
        let number = _sheets.get().first()
        let w = (region.width - gutter * (across - 1)) / across
        // A page's height. Measured, as inside units(), or in a block kept whole, it has no end:
        // every row fits, and the sheet is one page.
        let full = if _is-held() { calc.inf * 1pt } else { region.height }
        let endless = full.pt() == calc.inf
        let above = if endless { 0pt } else { _above(full, here().position(), () => tops-of(me)) }
        let head-h = measure(block(width: w, part((), last: false))).height
        // A footer typst repeats takes its room on every page, as the header does.
        let foot-h = if foot != none and foot.fields.at("repeat", default: true) {
          measure(block(width: w, part(()))).height - head-h
        } else { 0pt }
        // Each row's tallest cell, and each span's height, as the cells measured themselves on
        // typst's last pass. On its first there are none, and every group is kept whole.
        let rows-h = (:)
        let spans-h = (:)
        if breakable == auto and not endless {
          for m in query(<press-sheet-cell>) {
            if m.value.sheet == me and "height" in m.value {
              let (into, key) = if m.value.rows == 1 { (rows-h, str(m.value.row)) }
                else { (spans-h, str(m.value.group)) }
              let h = calc.max(into.at(key, default: 0pt), m.value.height + pad * m.value.rows)
              if m.value.rows == 1 { rows-h.insert(key, h) } else { spans-h.insert(key, h) }
            }
          }
        }
        // A group splits where it is taller than a page holds under the header: its rows' tallest
        // cells stacked, or a span, whichever is taller.
        let groups-h = groups.enumerate().map(((g, group)) => {
          let placed = group.entries.filter(e => "row" in e)
          let span = placed.fold(group.first, (a, e) => calc.max(a, e.row + e.rows)) - group.first
          calc.max(spans-h.at(str(g), default: 0pt), range(group.first, group.first + span).map(r =>
            rows-h.at(str(r), default: pad)).sum(default: 0pt))
        })
        let cut-from = if breakable == auto {
          cut-from(me, groups-h.map(h => h + foot-h), full, region.width, head-h)
        }
        let cut(h) = cut-from != none and h + foot-h > cut-from - slack
        let over(h) = h > full - head-h - foot-h or cut(h)
        let broken = groups-h.enumerate().filter(((g, h)) => over(h) or g in split)
          .map(((g, _)) => g)
        if breakable == auto and broken != () {
          mark(<press-sheet-cut>, height: cut-from, broken: broken, by: full, split: split)
        }
        // Each cell measures itself for it, `marked`, and says whose the footnotes after it are. A
        // cell does not where the page has no end, or where it is only measured: that would measure
        // it twice over, and again each time what holds the sheet is measured.
        let set-cells(marked) = groups.enumerate().map(((g, group)) => {
          cells-of(group, over: g in broken, probe: e => {
            if not marked { none } else if breakable != auto {
              [#metadata((sheet: me, group: g, first: e.col == 0))<press-sheet-cell>]
            } else {
              layout(s => [#metadata((sheet: me, group: g, first: e.col == 0,
                row: e.row, rows: e.rows,
                height: measure(block(width: s.width, e.body)).height))<press-sheet-cell>])
            }
          })
        })
        let lines = set-cells(not endless)
        // A part that is drawn, and so marked, as one that is only measured is not.
        let marked = part.with(me: me, number: number)
        if across == 1 or entries.len() == 0 { marked(lines.flatten()) } else {
          let firsts = groups.map(g => g.first)
          let tall = set-cells(false).enumerate().map(((i, l)) =>
            measure(block(width: w, part(l, last: i == lines.len() - 1))).height - head-h)
          // What a column holds under its head, on the page the sheet starts on and on one after,
          // by the rows typst's last pass set there where the sheet ran on.
          let rooms = (if endless { full } else { _left(full, above: above) }, full)
            .map(room => room - head-h)
          let tops = if endless { () } else { tops-of(me) }
          if _ran-on(tops, across) {
            let own(name) = query(selector(name).after(me)).filter(m => m.value.sheet == me)
            let fits(h) = h <= full - head-h and not cut(h)
            let pieces = groups-of(me, tall).map(((p, h)) => (p, if fits(h) { h }))
            let breaks = own(<press-sheet-breaks>).map(m => m.value.before).flatten()
            rooms = _rooms(rooms, me, foot-of(me), pieces, tops.map(p => p + (y: p.y + head-h)),
              region.width, breaks)
          }

          // By where the sheet starts on this pass, which the parts before it can have moved.
          let column = rooms.at(1) + head-h
          let foot = if tops != () { tops.first().y + head-h + rooms.first() }
          let now = if not endless { _room-now(me) }
          if now != none { rooms.first() = calc.min(now, column) - head-h }
          let height-of(rest) = calc.max(..shared(rest).map(on =>
            on.map(i => rest.at(i)).sum(default: 0pt)))
          if not endless {
            let next = tops.find(p => p.page != tops.first().page)
            [#metadata(_run(me, region.width, left: if tops != () { rooms.first() + head-h },
              foot: foot, top: if next != none { next.y }, page: column,
              first: head-h + tall.first(),
              ends: (left, page) => {
                let on = _leaves(tall, left - head-h, page - head-h, across)
                (on.last(), head-h + height-of(tall.slice(on.position(l => l == on.last()))))
              }))<press-run>]
          }

          // The page each row lands on. Under breakable: false, a row taller than a page's column
          // goes past its foot.
          let on = _leaves(tall, ..rooms, across)
          let leaf = on.last()

          // The last page's rows, shared between its columns by height.
          let t = on.position(p => p == leaf)
          let rest = tall.slice(t)
          let shares = shared(rest)
          let fits = shares.all(s => s.map(i => rest.at(i)).sum(default: 0pt)
            <= rooms.at(calc.min(leaf, 1)) + slack)

          // The rows before them run on into the first of those columns, which typst goes to of its
          // own accord: did press break the column there, what fits before it would not show. It
          // does where a row can split, or one would and leave that column a row short. Where they
          // do not fit, typst fills the page's columns.
          let starts = if fits { shares.filter(s => s != ()).map(s => t + s.first()) } else { (t,) }
          let split = breakable == true or calc.max(..tall) > rooms.at(1)
          let starts = (0,) + starts.slice(if t > 0 and split { 0 } else { 1 })
          mark(<press-sheet-breaks>, before: starts)
          let runs = starts.zip(starts.slice(1) + (lines.len(),)).map(((from, to)) =>
            marked(lines.slice(from, to).flatten(), before: firsts.at(from),
              last: to == lines.len()))
          columns(across, gutter: gutter, runs.join(colbreak()))
          if not endless { [#metadata((of: me))<press-run>] }
        }
        if not endless {
          mark(<press-sheet-size>, width: region.width, full: region.height)
        }
      })
      if plan == "kept" { mark(<press-sheet-kept>) }
    }
    mark(<press-sheet-end>)
  }
}

// Lines to write on by hand, `n` of them, `pitch` apart, each after `label` where one is given:
// `#writein(3, label: [date])` for dated notes. They print; a PDF viewer cannot fill them, since
// typst writes no PDF form fields.
#let writein(n, label: none, pitch: _pen, label-size: sz.micro, label-fill: ink-soft,
  stroke: 0.5pt + ink) = {
  assert(type(n) == int and n > 0, message: "writein() needs a number of lines, 1 or more")
  let ruled = _rule(stroke, ink)
  let row = if label == none { (ruled,) } else {
    (text(size: label-size, fill: label-fill, label), ruled)
  }
  grid(columns: if label == none { (1fr,) } else { (auto, 1fr) },
    rows: pitch, column-gutter: 6pt, align: bottom,
    ..range(n).map(_ => row).flatten())
}

// A box to tick by hand, 4mm square in any text it sits in, the box the Australian Bureau of
// Statistics' forms standard gives a closed question: a smaller box is hard to tick, and people
// write in a larger one. It goes inline, in a sheet() cell, or as a list's marker, where the list
// gives a checklist its hanging indent. As a marker it is wider than a bullet, so the list sets
// its text further from it, `body-indent: 0.6em`.
// It is centred on the face's x-height, measured, so it sits with the lowercase beside it in any
// face. A box taller than its line rises past the line's top, into the leading the line above
// leaves under its descenders, rather than pushing the line down, so in a sheet() the text of the
// row's other cells, which keep their own lines, sits beside it too; past that room the line
// grows, as it grows below by as much as the box hangs under it. press draws it because ☐ is in
// no vendored face. `checked: true` marks it with an X, as tick() does, for a copy filled in ahead
// of time. The audit does not count an empty box, unlike an open item: on paper, an empty box is
// what the reader is there to fill.
//
//   #set list(marker: checkbox(), body-indent: 0.6em)
//   - Shut the water off at the street.
#let checkbox(checked: false, size: 4mm, stroke: 0.6pt + ink, radius: 1pt) = context {
  let size = size.to-absolute()
  let stroke = _sided(stroke)
  let x = measure(text(top-edge: "x-height", bottom-edge: "baseline")[x]).height
  let low = size / 2 - x / 2
  // A stroke given as a width and one colour is drawn as press draws its own.
  let plain = (type(stroke) == std.stroke and type(stroke.thickness) == length
    and type(stroke.paint) == color)
  let drawn = if plain { _stroke(stroke.thickness, stroke.paint) } else { stroke }
  // How far it rises past its line's top: no farther than its line, half of which is drawn above
  // its edge, reaches the descender line of the line above.
  let edge = if type(drawn) == dictionary and drawn.keys().any(k => k in _side-names) {
    drawn.at("top", default: drawn.at("y", default: drawn.at("rest", default: none)))
  } else { drawn }
  let width = if edge == none { 0pt } else { std.stroke(edge).thickness }
  let width = if width == auto { 1pt } else { width.to-absolute() }
  let top = measure(text(bottom-edge: "baseline")[X]).height
  let depth = measure(text(top-edge: "baseline", bottom-edge: "descender")[g]).height
  let rise = calc.min(calc.max(size - low - top, 0pt),
    calc.max(par.leading.to-absolute() - depth - width / 2, 0pt))
  box(width: size, height: size - rise, baseline: low, place(bottom,
    box(width: size, height: size, stroke: drawn, radius: radius,
      if checked { place(center + horizon,
        text(size: size, weight: 700, top-edge: "cap-height", bottom-edge: "baseline")[X]) })))
}

// Where a document is signed, with its closing (`closing: [Sincerely,]`) kept on the same page, so
// a page break never strands it. Under each of press's templates the paragraph before it is kept
// there too, whole, so the page signed on carries the document's text: the template's _signed
// sets it in a block that sticks to the signature. By default, space for an ink signature over a
// line with the signer's name beneath, and beside it a line to date by hand (`dated: false`
// leaves that out).
// For a document sent as a file, `signed: false` is a typed sign-off: the name alone.
//
// `name` is who signs, the document's author unless it is given. A document several people sign
// calls it once for each, with their names, and places them itself. With its date line beside, a
// signature is 4.4in wide, too wide for two side by side, so the arrangement is the document's:
//
//   `width` is the ink line's length, 2.6in by default. A relative width is of the room the line
//   has, which beside a date line is what the date leaves: `width: 100%` fills a grid's cell.
//   `height` is the room to sign above it, and `stroke` draws it and the date's.
//   `dated` is true for the date line beside the name's, `gutter` from it, "below" for it under the
//   name, with `date-height`, a pen's room, above it, or false for none. The date line is
//   `date-width` either way, 1.4in, so it never reads as a second line to sign.
//
// Two signers side by side, each with a date, fit any of press's measures:
//
//   #grid(columns: (1fr, 1fr), gutter: 22pt,
//     signature(name: [Pat Example], width: 100%, dated: "below"),
//     signature(name: [Sam Example], width: 100%, dated: "below"))
//
//   #signature(name: [Pat Example])
//   #signature(name: [Sam Example], dated: false)
#let signature(
  name: auto, closing: none, signed: true, dated: true, width: 2.6in, height: 0.55in,
  stroke: 0.5pt + ink, caption-gap: 5pt, date-width: 1.4in, date-height: _pen, gutter: 0.4in,
  gap: part-gap, words: (date: [Date]),
) = block(breakable: false, context {
  // An unknown arrangement fails rather than falling through to one that looks deliberate.
  assert(dated in (true, false, "below"),
    message: "signature(dated:) expects true, false or \"below\"; got " + repr(dated))
  assert(type(width) in (length, ratio, relative),
    message: "signature(width:) takes a length or a relative width: width: 2.9in, width: 100%")
  let name = if name == auto { _writer(what: "signature(), given no name,") } else { name }
  // The paragraph kept on this page, for the template's _signed: the last before the signature,
  // where no list, table, figure, heading, block of code or equation, or other signature lies
  // between them.
  let before = query(selector(par).before(here()))
  let kept = if before.len() > 0 {
    let last = before.last().location()
    let between = selector.or(list, enum, terms, table, figure, heading, raw.where(block: true),
      math.equation.where(block: true), <press-signature-end>)
    if query(between.after(last).before(here())).len() == 0 { last }
  }
  [#metadata(kept)<press-signature>]
  set par(spacing: gap)
  if closing != none { closing }
  if not signed {
    if closing != none { parbreak() }
    name
  } else {
    let rule = _rule(stroke, ink)
    let slot(caption) = stack(spacing: caption-gap, ..if rule != none { (rule,) }, caption)
    let date = slot(_words("signature", words, "date").date)
    v(height)
    layout(size => {
      // The room the ink line has: all of it, or what a date line beside it leaves.
      let room = if dated == true { size.width - gutter - date-width } else { size.width }
      let ink = if type(width) == ratio { width * room }
        else if type(width) == relative { width.ratio * room + width.length.to-absolute() }
        else { width.to-absolute() }
      if dated == "below" {
        stack(block(width: ink, slot(name)), date-height, block(width: date-width, date))
      } else {
        grid(columns: if dated { (ink, gutter, date-width) } else { (ink,) },
          slot(name), ..if dated { ([], date) } else { () })
      }
    })
  }
  [#metadata(none)<press-signature-end>]
})

// The units of a group in columns, "stacks" as units() describes it, read in context.
//
// typst alone fills the columns of a group with no footnotes. Of one with some it would set all the
// notes that fit a page first, and then move units that no longer fit above them to the next, away
// from their notes, so press breaks its columns itself, by the room each unit's notes take. Which
// notes are in which unit, typst knows only once it has laid them out: on its first pass, press
// draws every group as one with none.
#let _stacks(us, across, gutter, spacing) = {
  let me = here()
  // In a block kept whole a group is laid out as it is measured, in one piece. So is one with notes
  // on the first pass after, once what held it breaks: where its units stood while it was held says
  // nothing of where they go, and it would part their notes by it.
  let in-whole = _is-held()
  let held = in-whole or query(footnote) != () and {
    let last = query(selector(<press-units-size>).after(me)).find(m => m.value.group == me)
    last != none and last.value.held
  }
  // A mark takes no room and names this group, and is found again on typst's next pass by its name
  // and what it holds. What typst finds holding something new it takes for another, nowhere yet,
  // and a layout() holds all its function uses from outside it: so a group reads its place from a
  // mark, and its layout() finds that, and its notes, for itself, by functions that stay the same.
  let mark(name, held: me) = place(left, [#metadata(held)#name])
  let marks(name) = query(selector(name).after(me)).filter(m => m.value == me)
    .map(m => m.location().position())
  let start-of() = marks(<press-units-start>).at(0, default: (page: 1, x: 0pt, y: 0pt))
  // Each unit's footnotes, between the mark it starts with and the next one's, the last of which
  // closes the group. A block kept whole keeps its own.
  let count = us.len()
  let notes-of() = {
    let ends = if held or query(footnote) == () { () } else {
      query(selector(<press-unit>).after(me)).filter(m => m.value.group == me)
        .map(m => m.location())
    }
    if ends.len() <= count { ((),) * count } else {
      ends.windows(2).map(((from, to)) => _notes(from, to))
    }
  }
  let us = us.enumerate().map(((i, u)) => [#metadata((group: me, unit: i))<press-unit>#u])
  // The room typst's print of notes takes, for a group so wide. By it, `before` is what those
  // already on the page the group starts on take, and `foot` adds the rule to what a page's take.
  let printed(width) = _notes-printed(width, from: me.page() - 1, known: () => _size-round(me))
  let noted-on(page) = query(selector(footnote).before(me)).filter(f => type(f.body) != label
    and f.location().page() == page)
  let before(printed) = (printed.height)(noted-on(start-of().page))
  let foot(notes, printed) = if notes == 0pt { 0pt } else { notes + printed.rule }
  // Whether the group's first note is on a page before the group. A group on the next page has a
  // page's room, and what it puts beside its first unit there can fit the page before too, until
  // its notes do, and all of it moves on again without them. So it puts nothing there for a pass,
  // or no more than fits above the notes too, and its first unit stays where it fits with its own,
  // and is read from there. One that still leaves its note behind does not fit there, and is
  // pushed. Where the group starts no later than the note's page, a unit further on left the note
  // there, which says nothing of the first.
  let parted() = {
    let note = notes-of().flatten().at(0, default: none)
    note != none and query(footnote.entry).any(e => e.note.location() == note.location()
      and e.location().page() < calc.min(note.location().page(), start-of().page))
  }
  // The page a group moved on from, what is `left` of it, and the `gap` over the group there, or
  // none where it moved from none, or typst does not say. The mark before the group stays under
  // what is on that page. At the top of a part's body it goes along with the group, and the mark
  // before the body, which is past the gap, says; "along" where the part takes the group on with
  // its notes. `tall` is what the group takes, and `less(page)` what the notes on a page do. `end`
  // is where that page ends, down its text, or none where nothing shows it.
  let room(tall, less) = {
    let on = start-of().page
    let from = marks(<press-units-from>).at(0, default: none)
    if from == none { return none }
    let gap = (if block.above == auto { par.spacing } else { block.above }).to-absolute()
    if from.page == on {
      let body = query(selector(<press-body>).before(me)).at(-1, default: none)
      // One that has closed holds nothing of the group.
      if (body == none
        or query(selector(<press-fit-end>).after(body.location()).before(me)) != ()) { return none }
      (from, gap) = (body.location().position(), 0pt)
      if from.page == on {
        // Where the mark before that part stayed, or before one round it, that one takes its notes
        // along, as _whole-on says, and the group with them.
        let marks = query(selector(<press-fit-from>).before(body.location()))
        if marks == () { return none }
        let round = (marks.last().value.of, .._round(me).map(part => part.of))
        let part = marks.rev().find(m => m.value.of in round and m.location().page() < on)
        if part == none { return none }
        let of = part.value.of
        // One round it that starts on that page itself goes on from there, and the group in it.
        if part != marks.last() and _titles(me, start-of()).all(t => t.of != of or t.page < on) {
          return "gone"
        }
        // It breaks the column before it from the pass after it finds them parted, where they
        // still are.
        let has(name) = query(selector(name).after(of).before(me)).any(m => m.value.of == of)
        let breaks = has(<press-sent>) or has(<press-parted>) and parted()
        return if breaks { "gone" } else { "along" }
      }
    }
    if from.page < on {
      let top = from.y - _margin("top")
      // In a cell, what is placed at the foot shows where the page ended, above a foot repeated
      // there and its notes. Elsewhere it is under what is on the page, and shows less than the
      // group takes, which typst had set there but for its notes.
      let foot = marks(<press-units-foot>).at(0, default: none)
      let end = if foot != none and foot.page == from.page {
        let shown = foot.y - _margin("top") + less(from.page)
        if shown - top >= gap + tall { shown }
      }
      (page: from.page, left: (if end == none { _text-height() } else { end }) - top, gap: gap,
        end: end)
    }
  }
  // The same of the page the titles over the group left with it: it took what they all take, and
  // not what the group splits into, so typst sets it there again if its first unit fits. `under` is
  // what it had under the titles, were there no gap over them.
  //
  // The mark before the outermost stays there, but in a list or a table's cell, or under a heading
  // that starts the page, where it went along with all the rest. There only the `most` that page
  // can have left is known, by where the last thing starts on it that typst can find, and only if
  // `guess`; and the `least` it has for the group, under all that goes back there with it, by how
  // tall that last thing is, where it holds no part of this.
  let room-under(guess: false) = {
    let titles = _titles(me, start-of())
    let on = start-of().page
    if titles == () or titles.any(t => t.page != on) { return none }
    let of = titles.last().of
    let from = query(selector(<press-fit-from>).before(me)).find(m => m.value.of == of)
    let pads = _pads(me)
    let over = pads.top + titles.map(t => t.height).sum()
    let down(y) = y - _margin("top")
    // In a table's cell, between what the table repeats on each page.
    let cell = _table-ends(me)
    let (top, end, ..) = if cell != none { cell } else { (pads.top, _text-height() - pads.bottom) }
    let given(top, gap) = {
      let left = end - top
      (page: on - 1, left: left, gap: gap + over, under: left - over, end: none, most: guess,
        least: 0pt)
    }
    if from != none and from.location().page() < on {
      let gap = (if block.above == auto { par.spacing } else { block.above }).to-absolute()
      return given(down(from.location().position().y), gap) + (page: from.location().page(),
        most: false)
    }
    if not guess or on == 1 { return none }
    let heading-at = query(selector(heading).before(of)).at(-1, default: none)
    let at = if heading-at != none { heading-at.location().position() }
    let starts(y) = down(y) < top - pads.top + 0.1pt
    let headed = at != none and at.page == on and starts(at.y)
    if not headed and not (starts(start-of().y - over) and (cell != none or _listed(me))) {
      return none
    }
    let last = query(selector.or(par, heading, list, enum, terms, table, figure,
      raw.where(block: true), math.equation.where(block: true), <press-fit-end>).before(of))
      .rev().find(it => it.location().page() < on)
    if last == none or last.location().page() < on - 1 { return given(0pt, 0pt) }
    let there = given(down(last.location().position().y), 0pt)
    if query(selector(me).within(last.location())) != () { return there }
    let height(it) = {
      measure(text(size: _size-round(me), it), width: _notes-width(auto)).height
    }
    // A heading can leave space of its own there, which it takes again where it goes back.
    let between = par.spacing.to-absolute()
    if headed {
      let under = height(last + heading-at + block()) - height(last)
      between = calc.max(between, under - (start-of().y - over - at.y))
    }
    there + (least: there.left - height(last) - between - down(start-of().y))
  }
  // Whether that is less than the group's first unit takes, `first` tall, with its `notes` and
  // those on that page already: then the group is pushed at once, a pass sooner than parted() has
  // it.
  let crowded(room, first, notes, printed) = {
    (type(room) == dictionary
      and room.gap + first + (printed.foot)(noted-on(room.page) + notes) > room.left)
  }

  // How tall a push it takes to keep the group on the page it went on to with the titles over it,
  // or none where it takes none. Once the group has notes, typst sets it back on the page it left,
  // where what moves of it, `tall`, fits there with the first of its `notes`. The rest do not fit,
  // so it moves on again, and leaves those that did behind: that shows on the pass after, and under
  // a title typst has none left to put it right. So the group is pushed before that. `left` is what
  // its page has from where it starts, for the push to fit too, above the notes.
  let set-back(tall, notes, printed, left) = {
    // One that left a note there can have room there for its first unit alone, and tries that.
    let there = room-under(guess: not parted())
    if there == none or there.gap + tall > there.left { return none }
    let foot = (printed.foot)(notes)
    let by = calc.min(there.under + 0.1pt, left - foot)
    if there.most {
      // One that page has room for with all its notes goes back to it, and is not to be pushed.
      let room = there + (left: there.least, gap: 0pt)
      if not crowded(room, tall, notes, printed) { return none }
      // No taller than what that page would have to hold: a unit beside the first needs the rest.
      by = calc.min(by, tall + foot + 0.1pt)
      if by > tall { by }
    } else if crowded(there, tall, notes, printed) and by > there.left - there.gap { by }
  }

  // Where the last pass put the unit `i`.
  let marked(i) = {
    let mark = query(selector(<press-unit>).after(me)).find(m => m.value == (group: me, unit: i))
    if mark != none { mark.location().position() }
  }
  // What the unit `i`, taller than a column `w` wide, takes where it starts, to keep its first note
  // with its number: down to that, and as much under it as a line and a unit's padding are, and the
  // note. None where it has no note, or the number is past the column it starts in.
  let head(i, w) = {
    let note = notes-of().at(i).at(0, default: none)
    let from = marked(i)
    if note == none or from == none { return none }
    let to = note.location().position()
    if to.page == from.page and to.y >= from.y and calc.abs(to.x - from.x) <= w {
      (to.y - from.y + 2em.to-absolute(), (note,))
    }
  }
  // The same of the group's first unit, `first` tall, which is all of it unless it `breaks`.
  let opening(first, breaks, w) = if breaks { head(0, w) } else { (first, notes-of().first()) }

  // What the notes on a page take, for a group so wide.
  let less-by(width) = page => {
    let entries = query(footnote.entry).filter(e => e.location().page() == page)
    if entries == () { 0pt } else { (printed(width).foot)(entries.map(e => e.note)) }
  }
  // What the group's layout() measured on the last pass, and the page's height where it did.
  let sized() = {
    let last = query(selector(<press-units-size>).after(me)).find(m => m.value.group == me)
    if last == none { return none }
    let value = last.value
    let page-of(it) = it.location().page()
    let less = less-by(value.width)
    // What is above the group on each page after its first, its padding or a head repeated there,
    // which the last pass shows where the group ran on to another page.
    let seen = _seen(start-of(), () => marks(<press-units-top>))
    // The most typst has given it, and what it gave last with the notes of that pass added back.
    let full = calc.max(value.full, _page-full(value.given, () => less(page-of(last)),
      above: if seen == none { value.above } else { seen }))
    // Where a page ends for the group, by the one it starts on. It says nothing where a number
    // there has its note on a later page, since typst kept room for that. It reads the page of
    // every note in the document, which takes time in a long one, so only for a group that ran on.
    let units = query(selector(<press-unit>).after(me)).filter(m => m.value.group == me
      and m.value.unit < count).map(m => {
        let h = value.heights.at(m.value.unit)
        (m.location().position(), if h <= value.full { h })
      })
    let foot = marks(<press-units-foot>).at(0, default: none)
    let end = _page-end(foot, units, () => less(foot.page))
    if end != none and query(footnote.entry).any(e =>
      page-of(e.note) == foot.page and page-of(e) > foot.page) { end = none }
    if end == none { end = value.end }
    // What a page after the group's first has for it. A group that fits its first page shows
    // nothing of the next, so it goes by what an earlier pass saw there: a unit that broke for its
    // notes would otherwise be whole again as soon as the group fits.
    let top = if seen == none { value.top } else { seen }
    // In a table's cell, before any of that shows, it goes by what the table repeats on each page.
    // Where that is more than typst gave it, either the document pads the group there by what does
    // not show, and it keeps to what typst gave, or it was on the cell's last page, which typst
    // makes only as tall as what is on it, and too low for any unit.
    let cell = if end == none and notes-of().any(n => n != ()) { _table-ends(me) }
    if cell != none {
      let at = if seen == none { start-of().y - _margin("top") } else { seen }
      let ends = _padded(cell, full, at: at)
      let hidden = cell.at(1) - cell.first() + cell.last() - full
      if hidden < 0.1pt or ends != cell or full < calc.min(..value.heights) {
        (top, end, ..) = ends
      }
    }
    let page = if end == none { _under(full, top) } else {
      end - if top == none { 0pt } else { top }
    }
    // Where typst gave it less than a page, but by less than the notes there take, it did not take
    // those off, and what is missing is padding.
    let short = _short(value.given)
    let above = if value.above == 0pt and short < less(page-of(last)) { short / 2 } else {
      value.above
    }
    value + (full: full, end: end, top: top, page: page, above: above)
  }
  // How tall the units were where typst's last pass set them, or `hs`, as tall as they are now,
  // where none has. One can gain lines on the second pass: typst's first has nothing in a contents
  // list, and sets every footnote's number one digit wide. By its height now it would then seem to
  // run past the end of the page it was on, and the group would take it to fit none, for good.
  let heights-then(hs) = {
    let last = query(selector(<press-units-size>).after(me)).find(m => m.value.group == me)
    if last == none or last.value.heights.len() != count { hs } else { last.value.heights }
  }
  // The least height that fits no page the group is on, as _too-tall has it, by its units' heights
  // where they were set.
  let cut-from(hs, full, width) = _too-tall(
    hs.enumerate().map(((i, h)) => (i, () => marked(i), h)), full, width, () => marked(count),
    query(selector(<press-units-cut>).after(me)).find(m => m.value.group == me),
    own: i => notes-of().at(i))

  // What the page the group starts on has left, from there down.
  let left-of(last, above) = if last != none and last.end != none {
    last.end - (start-of().y - _margin("top"))
  } else { _left(last.full, at: start-of(), above: above) }

  // What is above the group on each page, by where its columns started on the last pass.
  let above(full, unseen: auto) = _above(full, start-of(), () => marks(<press-units-top>),
    unseen: unseen)

  // What the titles over the group take on `page`, where they go along to it: those the last pass
  // left on a page before.
  let titles-to(page) = _titles(me, start-of()).filter(t => t.page < page).map(t => t.height)
    .sum(default: 0pt)

  // How a group with notes is drawn, by its measure on the last pass. "whole", one that fits what
  // is left of its page with its notes, in one block, which typst keeps with them, as _fit says;
  // "led", one that runs past its page, its first unit in such a block and the rest from beside it
  // on; or "run", one whose first unit is taller than a page with its notes, and breaks. Before
  // that block comes what _pushed gives, by the first unit's notes, or by the first of one that
  // breaks, and one pushed for the first time has a page of its own to fit. `tell` is what the
  // group tells itself by _let-break, how tall and how it breaks, where no push keeps its notes
  // with it.
  let (how, push, kept, tell, pushed-by) = {
    let notes = notes-of()
    let last = sized()
    if last == none or notes.all(n => n == ()) { ("run", none, (:), none, 0pt) } else {
      let (first, tallest, full, page, width, heights, ..) = last
      let printed = printed(width)
      let on = start-of().page
      let left = left-of(last, above(full, unseen: last.above)) - titles-to(on)
      let cut = cut-from(heights, full, width)
      if cut != none { page = calc.min(page, cut - 0.02pt) }
      // One told to break, as drawn() says, breaks here too.
      let opened = _told()(first) == 1
      let runs = opened or first + (printed.foot)(notes.first()) > page
      // In a cell typst takes the group on and leaves its notes, as it does a part, and what is
      // before it shows nothing of the page they are on: so it is pushed as a part is, or its first
      // unit let break, where no push keeps it with its notes.
      let room = room(tallest, less-by(width))
      let need(tall, notes, before) = tall + foot(before + (printed.height)(notes), printed)
      let before = before(printed)
      let fits = count == 1 or need(tallest, notes.flatten(), before) <= left
      let gone = room == "gone"
      let along = room == "along"
      if type(room) == str { room = none }
      let by = if room != none { room.left }
      // One that fits its page moves as one, with all its notes.
      let (moved, held, how) = if fits { (tallest, notes.flatten(), 3) } else {
        (first, notes.first(), 1)
      }
      let sent = if not gone and not runs and (fits or last.tried) and parted() {
        let short = room == none and not along or last.tried or crowded(room, moved, held, printed)
        _pushed(me, held, moved, width, full, short: short, room: by, breaks: false, cuts: true,
          end: if room != none and room.end != none { room.end } else { last.end },
          above: start-of().y - _margin("top"))
      }
      let tell = if sent != none and sent.last() { (moved, how) }
      if tell != none {
        page = calc.min(page, moved + (printed.foot)(held) - 0.02pt)
        runs = opened or first + (printed.foot)(notes.first()) > page
        fits = false
      }
      let opening = opening(first, runs, width)
      if opening == none { ("run", none, (:), tell, 0pt) } else {
        let (first, own) = opening
        // One that breaks can start with less of it once its notes are known, and go back there.
        let short = (need(first, own, before) > left
          or (runs or parted()) and crowded(room, first, own, printed)
          or not runs and parted() and last.tried)
        let (tall, all) = if fits { (moved, held) } else { (first, own) }
        let kept-by = if not gone and room == none and all != () {
          set-back(tall, all, printed, left)
        }
        let (push, kept, by, _) = if gone { (none, _led, 0pt, false) } else if (sent != none
          and tell == none) { sent } else if kept-by != none {
          _pushed(me, all, tall, width, full, by: kept-by)
        } else {
          _pushed(me, own, first, width, full, short: short, room: by)
        }
        // One pushed before typst sets it back is on its own page already.
        if (push != none and kept-by == none
          and query(<press-pushed>).all(m => m.value.of != me)) {
          (left, before) = (page - titles-to(on + 1), 0pt)
        }
        let fits = tell == none and (count == 1
          or need(tallest, notes.flatten(), before) <= left)
        if runs {
          ("run", push, if "above" in kept { (above: 0pt) } else { (:) }, tell, by)
        } else {
          (if fits { "whole" } else { "led" }, push, kept, tell, by)
        }
      }
    }
  }
  mark(<press-units-from>)
  push
  if how == "led" {
    // The rest, from beside it on, ends what _led begins.
    block(.._bare, width: 100%, ..kept, mark(<press-units-start>) + grid(columns: (1fr,) * across,
      gutter: gutter, _held(us.first())))
  }

  // Beside the group's block, not in it, since a block is as tall as what it holds: with its first
  // unit, on the page the group starts on.
  place(bottom + left, mark(<press-units-foot>))

  let drawn(size) = {
    let (start, notes) = (start-of(), notes-of())
    let noted = notes.any(n => n != ())
    let printed = if noted { printed(size.width) } else { (height: notes => 0pt, rule: 0pt) }
    // The gutter as a length, a percentage of it being of the width the group is set in.
    let given = 0pt + 0% + gutter
    let gutter = given.ratio * size.width + given.length.to-absolute()
    let w = (size.width - gutter * (across - 1)) / across
    let hs = us.map(u => measure(box(width: w, _held(u))).height)
    // A column's height on a full page, and on the page the group starts on, what is left of it.
    // Measured, as inside another group, or in a block kept whole, the height has no end, and the
    // group is one page.
    //
    // typst lays a page out again as it finds the notes on it, and gives what is in a list or a
    // grid less room each time. It knows a note by where its unit stands, so a group that filled
    // its columns otherwise each time would leave the notes of each on the page, over no number.
    // So one with notes takes the height it had on the last pass, the same each time. It records
    // the height typst gives it even where it is kept whole for a pass, and finds none of its
    // notes: the part it is in may break on the next.
    let region-h = if held { calc.inf * 1pt } else { size.height }
    let endless = region-h.pt() == calc.inf
    let slack = 0.01pt
    let seen = if noted or held { sized() }
    let last = if not endless { seen }
    let full = if last == none { region-h } else { last.full }
    let page = if last == none { region-h } else { last.page }
    let above = if endless { 0pt } else {
      above(full, unseen: if last == none { auto } else { last.above })
    }
    // Whether its first unit has its page's columns to itself, as parted() says, which it has once.
    // Where room() knows what the page it moved on from, `there`, has left, the group fills that.
    let tried = last != none and last.tried
    let first-led = how == "led" and last != none and not tried
    let sent = first-led and parted()
    let there = if sent { room(last.tallest, less-by(size.width)) } else if first-led {
      room-under()
    }
    let apart = ((sent or there != none)
      and not crowded(there, hs.first(), notes.first(), printed))
    let back = apart and type(there) == dictionary
    let first = if endless { full } else if back { there.left - there.gap } else if apart {
      hs.first() + foot(before(printed) + (printed.height)(notes.first()), printed)
    } else if last == none { _left(full, at: start, above: above) } else {
      left-of(last, above) - titles-to(start.page)
    }
    // The gap between two units, as the grid below sets it: an em is of the text's size, and a
    // percentage of the height the group is set in, where that has an end.
    let given = 0pt + 0% + spacing
    let gap-h = given.ratio * (if endless { 0pt } else { full }) + given.length.to-absolute()
    let cut = if not endless { cut-from(heights-then(hs), full, size.width) }
    let told = _told()
    // Whether its first unit breaks though a page has room for it: under the title of a part whose
    // body the group opens there is none, or no push keeps it with its notes. The rest go on to
    // pages with no title over them, so that says nothing of theirs, nor of what a page holds.
    // typst's first pass shows none of it, and the group goes by what it is told of those titles.
    let opened = told(hs.first()) == 1 or _tight(hs.first(), page)
    let least = if last != none and told(last.tallest) == 3 {
      last.tallest + foot((printed.height)(notes.flatten()), printed)
    }
    if least != none { cut = if cut == none { least } else { calc.min(cut, least) } }
    // What it holds is told nothing.
    set text(features: (PRSS: 0, PRSU: 0)) if "PRSS" in text.features or "PRSU" in text.features
    if cut != none {
      page = calc.min(page, cut - 2 * slack)
      first = calc.min(first, page)
    }
    // One with no notes takes both by the units typst's last pass set there, where it ran on.
    let tops = if noted or endless { () } else { marks(<press-units-top>) }
    if _ran-on(tops, across) {
      let own(name) = query(selector(name).after(me)).filter(m => m.value.group == me)
      let pieces = own(<press-unit>).filter(m => m.value.unit < count).map(m => {
        let h = hs.at(m.value.unit)
        (m.location().position(), if h <= page { h })
      })
      let breaks = own(<press-units-breaks>).map(m => m.value.before).flatten()
      let foot = marks(<press-units-foot>).at(0, default: none)
      (first, page) = _rooms((first, page), me, foot, pieces, tops, size.width, breaks, gap: gap-h)
    }
    // The same by where the group starts on this pass, which the parts before it can have moved.
    let placed = marks(<press-units-start>) != ()
    let run-foot = if placed { start.y + first }
    let now = if not endless and not noted { _room-now(me) }
    if now != none { first = calc.min(now, page) }
    // The page it starts on can show a page's room, where typst left the title on the one before.
    if opened { first = calc.min(first, hs.first() - 2 * slack) }
    // What the notes already on that page take. A group whose first unit does not fit there goes on
    // to the next, which it has to itself.
    let taken = notes.map(printed.height)
    let over = hs.zip(taken).map(((h, n)) => h + foot(n, printed) > page + slack)
    if opened { over.at(0) = true }
    let before = if back { (printed.height)(noted-on(there.page)) } else if noted {
      before(printed)
    } else { 0pt }
    let opening = if noted { opening(hs.first(), over.first(), w) }
    if opening != none {
      let need(before) = opening.at(0) + foot(before + (printed.height)(opening.at(1)), printed)
      if need(before) > first + slack and need(0pt) <= page {
        (first, before) = (page - titles-to(start.page + 1), 0pt)
      }
    }
    // How `hs` splits into `n` columns, or one for each unit where there are fewer: the height of
    // the tallest, and the unit each column starts with. `lead` is what the first column holds
    // above its units: nothing, or on a last page, the tail of a unit taller than a page and the
    // gap after it. The first pass finds the shortest the tallest column can be, so where that
    // does not fit a page no split does. The second takes the most level split no taller, the one
    // whose columns' heights, squared, come to the least, and of two as level, within what
    // rounding leaves, the one whose last column starts later, so an earlier column is the longer.
    // It takes both: the most level split of the units so far need not begin the best of them all.
    // Heights are in points, as typst multiplies no two lengths.
    let level(hs, n, lead: 0pt) = {
      let (count, slack) = (hs.len(), slack.pt())
      let upto = (0.0,)
      for h in hs { upto.push(upto.last() + h.pt() + gap-h.pt()) }
      // A column of the units from `i` up to `j`, as tall as they are and the gaps between them.
      let tall(i, j) = upto.at(j) - upto.at(i) - gap-h.pt() + if i == 0 { lead.pt() } else { 0 }
      let ends = range(1, count + 1)
      // Under each number of units, from one on, what the columns so far make of them.
      let least = ends.map(j => tall(0, j))
      for c in range(1, calc.min(n, count)) {
        least = ends.map(j => range(c, j).fold(calc.inf, (low, i) =>
          calc.min(low, calc.max(least.at(i - 1), tall(i, j)))))
      }
      let most = least.last() + slack
      let best = ends.map(j => if tall(0, j) <= most { (calc.pow(tall(0, j), 2), (0,)) })
      for c in range(1, calc.min(n, count)) {
        best = ends.map(j => range(c, j).fold(none, (won, i) => {
          let (held, t) = (best.at(i - 1), tall(i, j))
          if held == none or t > most { return won }
          let squares = held.at(0) + t * t
          if won != none and squares > won.at(0) + slack { won } else {
            (squares, held.at(1) + (i,))
          }
        }))
      }
      (tallest: least.last() * 1pt, starts: best.last().at(1))
    }
    // One column of units, `spacing` apart, under a mark at its top, which a head drawn again on
    // each page is. Its gutter is the gap: units set one after another as blocks would take the
    // paragraph gap around each as well. typst knows a part from one pass to the next by the line
    // that made it, so every column is drawn by this one, whatever starts where. A unit another
    // line drew, once the group knows where its last page is, would have no place for a pass, and a
    // sheet in it would be laid out anew from the paper's top.
    let stack(col) = grid(columns: (1fr,), row-gutter: (0pt, spacing),
      grid.header(mark(<press-units-top>)), ..col)
    // Each column of a split, `made` of the units, or of their cells, it holds.
    let columns-of(cells, starts, made) = {
      starts.zip(starts.slice(1) + (cells.len(),)).map(((i, j)) => made(cells.slice(i, j)))
    }
    let whole = level(hs, across)
    let fits = how == "whole" or not noted and (endless or whole.tallest <= first + slack)
    if not endless {
      // The least room it starts in. One that fits a page starts where the first unit of each of
      // its columns does, since typst sets those side by side, and goes on whole to the next page
      // where one does not. Taken to start here, it would be split here, and stay so.
      let needs = if over.first() { 0pt } else if whole.tallest > page + slack { hs.first() } else {
        calc.max(..whole.starts.map(i => hs.at(i)))
      }
      let next = tops.find(p => p.page != start.page)
      mark(<press-run>, held: _run(me, size.width, left: if placed { first }, foot: run-foot,
        top: if next != none { next.y }, page: page, first: needs,
        ends: if not noted and not over.any(o => o) {
          (left, page) => {
            let on = _leaves(hs, left, page, across, gap: gap-h)
            (on.last(), level(hs.slice(on.position(l => l == on.last())), across).tallest)
          }
        }))
    }
    mark(<press-units-size>, held: (group: me, held: in-whole, first: hs.first(),
      tallest: whole.tallest,
      given: size.height,
      full: if seen == none { size.height } else { calc.max(size.height, seen.full) },
      width: size.width, above: if last != none { above } else if held {
        // No note has made the height less yet: what it is short by is padding.
        _padded-by(me, size.height).first()
      } else { 0pt },
      end: if last != none { last.end }, top: if last != none { last.top }, heights: hs,
      tried: tried or apart))
    let broken = range(count).filter(i => over.at(i))
    if broken != () {
      mark(<press-units-cut>, held: (group: me, height: cut, broken: broken, by: full))
    }
    if fits {
      // Its first unit is kept whole, so the group starts on the page that unit fits on, as one
      // that runs past its page does below. Were it to break, a group moved to the next page, where
      // it fits, would start on the page before again, where it does not, and typst would go from
      // one to the other and give up without settling it.
      let kept = block(width: 100%, breakable: false, _held(us.first()))
      mark(<press-units-breaks>, held: (group: me, before: whole.starts))
      grid(columns: (1fr,) * across, gutter: gutter, align: top,
        ..columns-of((kept,) + us.slice(1).map(_held), whole.starts, stack))
      if not endless { mark(<press-run>, held: (of: me)) }
      return
    }

    // A group that runs past what is left of its page fills each page's columns in turn, as
    // sheet(across:) does, so it reads in the order given from page to page. A unit is kept whole
    // where it fits in a column, and let break where it is taller than one, as it is on a page. The
    // group says which, by its own measure of a page: a row of typst's grid breaks wherever its
    // column ends, and in the first page's columns after the first typst tells a part that what is
    // left of the page is all of it, so a unit that fits would split there.
    //
    // Where a unit taller than a column ends, only typst knows, once it has broken it: each piece
    // takes the unit's padding again, and a line that does not fit at a column's end leaves its
    // room empty. So each such unit, one of `talls`, has a mark where it ends, and a head drawn
    // again in each column marks the column's top, which in a padded block is not the page's. The
    // units after it go on from where it ended in the layout before, and until it has, typst fills
    // the columns with them. Those from `after` on, after the last, are split level on the last
    // page.
    let talls = range(us.len()).filter(i => over.at(i))
    let after = talls.at(-1, default: -1) + 1
    // A first unit drawn already leaves its room here, unless it filled its page and the rest
    // starts on the next.
    let beside = how == "led" and marks(<press-units-rest>).all(p => p.page == start.page)
    let next = if how == "led" and not beside { 1 } else { 0 }
    let cells = us.enumerate().map(((i, u)) => grid.cell(
      breakable: if over.at(i) { auto } else { false }, {
        if i == 0 and beside { block(height: hs.first()) }
          else if over.at(i) {
            // In a group with notes, typst has no pass left for one that starts under a unit kept
            // whole to be broken where it stands. One with a note of its own cannot go by its own
            // measure: this block is new to typst on the pass that finds the note, so the unit has
            // no place yet, knows of no note, and would go on to a column it takes itself to fit.
            let own = noted and notes.at(i) == () and not over.slice(0, i).all(o => o)
            block(.._bare, width: 100%, spacing: 0pt,
              _let-break(u, hs.at(i), if own { 2 } else { 1 }))
            mark(<press-units-tail>)
          }
          else { _held(u) }
      }))

    // Where `n` units from `i` on start, split between a page's columns as a group that fits is.
    // The first of them starts at the top of a column, or under the tail of a unit taller than one,
    // which the column holds above it, and they are split between that column and those after it.
    let split(i, n, (leaf, col, lead)) = {
      let (starts,) = level(hs.slice(i, i + n), across - col, lead: lead)
      range(n).map(k => (leaf, col + starts.filter(s => s <= k).len() - 1, 0pt))
    }
    // The same of a unit that breaks, as head() has it. One that fits a page, but not with its
    // note, takes a page to itself: its last line can have gone on to the next column with the
    // number, where head() says nothing, and the unit would go back beside those before it. One
    // that started further down its column, under the end of another, ran on for that, and stays
    // there while its note does.
    let start-of-tall(i) = {
      let found = head(i, w)
      if found != none or notes.at(i) == () or hs.at(i) > page + slack { return found }
      let (from, note) = (marked(i), notes.at(i).first())
      let top = marks(<press-units-top>).find(t => from != none and (t.page, t.x) == (from.page,
        from.x))
      if (top == none or from.y - top.y <= slack or query(footnote.entry).any(e =>
        e.note.location() == note.location() and e.location().page() != note.location().page())) {
        (hs.at(i), (note,))
      }
    }
    // Where the units from `i` on start, up to the first that breaks, and that one too where it has
    // a note to keep, by what head() gives: left to typst, it would start where it fits but for its
    // note, and leave that behind. Each one's page, 0 the group's own, its column, 0 the first
    // read, and how far down it. They start `at`, from what is left of the group's page, where the
    // first is `placed` already, or from where a unit that breaks ends, and `notes` is what the
    // notes there take already. `grown` gives how much lower that unit ends for the notes of a
    // page. A column takes units while they fit, as typst's do, and every column on a page ends
    // above the notes of all of them: so each page takes the most units that its columns hold above
    // their notes. Were a column to take what fits above the notes so far, the first would leave no
    // room for the notes of any beside it. Where the group has notes, a page that is full is split
    // as the last one is.
    let fill(i, at, notes, placed: false, grown: notes => 0pt) = {
      let (i, (leaf, col, down), notes, placed, grown, out) = (i, at, notes, placed, grown, ())
      let breaks = range(i, us.len()).find(i => over.at(i))
      let end = if breaks == none { us.len() } else { breaks }
      let (hs, taken) = (hs.slice(0, end), taken.slice(0, end))
      let head = if breaks != none { start-of-tall(breaks) }
      if head != none {
        hs.push(head.at(0))
        taken.push((printed.height)(head.at(1)))
        end += 1
      }
      while true {
        // The first of a page goes at its top whatever rounding says.
        let least = calc.min(end - i, int(placed or leaf > 0 and down == 0pt and col == 0))
        // `n` units from `i` on in the page's columns, or none where they do not fit.
        let fitted(n) = {
          let notes = notes + taken.slice(i, i + n).sum(default: 0pt)
          let room = (if leaf == 0 { first } else { page }) + slack - foot(notes, printed)
          let (col, down, out) = (col, down + if n > 0 { grown(notes) }, ())
          // What pushed the group on has to fit this page too, above all the notes there.
          if n > least and leaf == 0 and pushed-by + foot(notes, printed) > first + slack {
            return none
          }
          // The unit above them that breaks still ends in this column with their notes there.
          if n > least and down - gap-h > room { return none }
          for h in hs.slice(i, i + n) {
            if n > least and down + h > room {
              (col, down) = (col + 1, 0pt)
              if col == across or h > room { return none }
            }
            out.push((leaf, col, down))
            down += h + gap-h
          }
          out
        }
        let (n, most) = (least, end - i)
        while n < most {
          let half = calc.quo(n + most + 1, 2)
          if fitted(half) == none { most = half - 1 } else { n = half }
        }
        let full = i + n < end
        let on = fitted(n)
        out += if noted and full and n > 0 { split(i, n, on.first()) } else { on }
        if not full { return out }
        (i, leaf, col, down, notes, placed) = (i + n, leaf + 1, 0, 0pt, 0pt, false)
        grown = notes => 0pt
      }
    }
    // The last page's units, of those from `i` on, are split so too. `t` is the first of them.
    let ended(i, at) = {
      let t = at.position(a => a.at(0) == at.last().at(0))
      (i + t, at.slice(0, t) + split(i + t, at.len() - t, at.at(t)))
    }
    // The unit each column starts with, from the first, which runs on from the units before it:
    // every column where the group has notes, one of no units among them, and otherwise the last
    // page's, which typst fills up to there.
    let starts() = {
      let starts = (next,)
      // The columns that start with the units from `i` on, placed `at`, after the column `from`.
      let breaks(i, at, from) = {
        let (t, at) = if i >= after { ended(i, at) } else { (i, at) }
        let (i, at, from) = if noted { (i, at, from) } else { (t, at.slice(t - i), at.at(t - i)) }
        for (k, a) in at.enumerate() {
          (i + k,) * ((a.at(0) - from.at(0)) * across + a.at(1) - from.at(1))
          from = a
        }
      }
      if noted or after == 0 {
        let taken = if next == 0 { before } else { 0pt }
        let at = fill(next, (next, 0, 0pt), taken, placed: true)
        starts += breaks(next, at, (next, 0))
      }
      // The units after one that breaks go on from where it ends, under it where they fit there
      // with their notes. Left to typst, one that fits but for its note would be set there first,
      // with its note, and go on without it. In a group with no notes typst places all but those of
      // the last page, which go on from where it put the first of them.
      for (k, t) in talls.enumerate().filter(((_, t)) => noted or t + 1 == after) {
        let p = if noted { marks(<press-units-tail>).at(k, default: none) } else { marked(t + 1) }
        let top = marks(<press-units-top>).find(t => p != none and t.page == p.page and t.x == p.x)
        if top == none or t + 1 == us.len() { return starts }
        let leaf = p.page - start.page
        let column(x) = {
          let col = int(calc.round((x - start.x) / (w + gutter)))
          if _dir() == rtl { across - 1 - col } else { col }
        }
        let col = column(p.x)
        // In a page's own columns the group runs on beside itself, in none of its own.
        if col not in range(across) { return starts }
        let tail = (printed.height)(notes.slice(0, t + 1).flatten().filter(f =>
          f.location().page() == p.page))
        if leaf == 0 { tail += before }
        // What the notes on a page took, and how many of its columns came before this unit there.
        let from = marked(t)
        let took(page) = if noted { (printed.foot)(query(footnote.entry).filter(e =>
          e.location().page() == page).map(e => e.note)) } else { 0pt }
        let passed(page) = if from.page == page { column(from.x) } else { 0 }
        // How much further down it ends where the page's notes take more than they did: each column
        // of the page it runs on from loses as much, and a line.
        let line = 1.5em.to-absolute()
        let had = took(p.page)
        let grown(notes) = {
          let more = foot(notes, printed) - had
          if more > slack { (col - passed(p.page)) * (more + line) } else { 0pt }
        }
        let down = p.y - top.y + if noted { gap-h } else { 0pt }
        // Where only the notes of the page before sent its end on to this one, typst, which has yet
        // to find them, sets what follows it on that page while it fits, and the notes of that stay
        // there. So where a unit with a note would fit, and left its note there or is already in
        // the next column for it, what follows starts that column.
        let next = marked(t + 1)
        let left-note() = notes.slice(t + 1).flatten().any(n => n.location().page() == p.page
          and query(footnote.entry).any(e => e.note.location() == n.location()
            and e.location().page() < p.page))
        let spilt = noted and col == 0 and from.page < p.page and {
          (next.page, column(next.x)) != (p.page, col) or left-note()
        } and {
          let left = (across - passed(p.page - 1)) * (took(p.page - 1) + line) - down
          let fits = us.len()
          for i in range(t + 1, us.len()) {
            let head = if over.at(i) { start-of-tall(i) }
            left -= if head != none { head.at(0) } else { hs.at(i) }
            if left < 0pt { fits = i; break }
            left -= gap-h
          }
          notes.slice(t + 1, fits).any(n => n != ())
        }
        let at = if spilt { fill(t + 1, (leaf, 1, 0pt), tail) } else {
          fill(t + 1, (leaf, col, down), tail, placed: not noted, grown: grown)
        }
        starts += breaks(t + 1, at, (leaf, col))
      }
      starts
    }
    if beside { v(-hs.first()) }
    let starts = starts()
    mark(<press-units-breaks>, held: (group: me, before: starts))
    columns(across, gutter: gutter, columns-of(cells, starts, stack).join(colbreak()))
    if not endless { mark(<press-run>, held: (of: me)) }
  }
  let given = if how == "led" { (above: 0pt) } else { kept }
  show: it => if tell != none { _let-break(it, ..tell) } else { it }
  block(.._bare, width: 100%, breakable: true, ..given, layout(size =>
    mark(if how == "led" { <press-units-rest> } else { <press-units-start> }) + drawn(size)))
  if how == "whole" { _led-end }
  [#metadata((group: me, unit: us.len()))<press-unit>]
}

// Lay out a set of units. This sets no page; it owns only how a GROUP packs,
// which is the one thing every document was re-deriving by hand.
//
// `across` is how many columns they are in, two unless it says otherwise and one for `across: 1`,
// `gutter` apart, as sheet(across:)'s are. `pack` is how they fill them:
//
//   "stacks"  the units in the order given, down each column and then the next,
//             split between units where the tallest column's MEASURED height is the
//             shortest it can be and the columns, so held, are most nearly level;
//             where two splits are as level, an earlier column is the longer.
//             Nothing is padded to match a neighbour, which is the failure of a row
//             grid: a row is as tall as its tallest cell, so a short unit beside a
//             long one leaves the gap under it. A group that runs past its page
//             fills each page's columns in turn, as sheet(across:) does, and its
//             last page is split as a group that fits is. There a unit is kept
//             whole where it fits in a column, and let break where it is taller
//             than one. The first breaks too where it fits one, but not under the
//             title of a part whose body the group opens.
//   "grid"    row-major cells. Keeps units aligned across a row — correct when
//             the pairing means something, and the source of that gap when it
//             does not. A row is kept whole where it fits on a page. In one
//             that is taller, every unit breaks from where the row starts.
//
// A unit's footnotes go on the page it is on, and take their room there: a page of a group with
// notes takes the most units that fit its columns above the notes of all of them, and is split as
// the last page is.
//
// Balancing measures at the real column width inside `layout`, because a unit's
// height depends on where it wraps. Counting source lines guesses at that and is
// wrong wherever prose wraps differently from markup.
#let units(..items, pack: "stacks", across: 2, gutter: 9pt, spacing: 6pt) = {
  // Fail on an unknown value rather than falling through. `pack: "stack"` would
  // otherwise render the default and look deliberate, which is the failure mode
  // press is meant to make loud.
  assert(pack != "single", message: "units(pack: \"single\") is units(across: 1)")
  assert(pack in ("stacks", "grid"),
    message: "units(pack:) expects \"stacks\" or \"grid\"; got " + repr(pack))
  assert(type(across) == int and across >= 1,
    message: "units(across:) takes a number of columns, 1 or more; got " + repr(across))
  let us = _positional("units", items)
  if us.len() == 0 { return }
  if across > 1 and pack == "stacks" { return context _stacks(us, across, gutter, spacing) }
  // One under another, each in the page itself and in no grid, which would part a unit from its
  // footnotes, as _fit says. The gap between two is a weak one, which takes the place of the
  // paragraph gap round each.
  let rows = if across == 1 { us } else if us.any(u => u.func() == grid.cell) {
    // A cell can span rows, so typst's grid places them.
    (grid(columns: (1fr,) * across, gutter: gutter, row-gutter: spacing, ..us),)
  } else {
    // Each unit of a row that breaks does so where the row starts. On its own it could go on to the
    // next page, away from those beside it, and spend passes on a page for it and its notes.
    let told(u) = layout(region =>
      _let-break(u, measure(block(width: region.width, _held(u))).height, 1))
    us.chunks(across).map(row => _fit("units", auto, b => block(width: 100%, breakable: b,
      grid(columns: (1fr,) * across, gutter: gutter, ..if b { row.map(told) } else { row }))))
  }
  parbreak() + rows.join(v(spacing, weak: true)) + parbreak()
}
