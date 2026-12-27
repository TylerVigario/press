// item-count.typ — documents that print an open item more than once, for item-count.sh: the one
// --input case= names. Each marks its items with words of their own but where it says otherwise.
#import "/lib.typ": *

#let est = unsourced.with(kind: "estimate")
#let small = (width: 14cm, height: 12cm, margin: 2cm)
#let rows(n, ..at) = range(n).map(i => at.named().at("r" + str(i), default: [#i]))

#let cases = (
  // A heading and two captions, each printed again in a list, and an item in a list's own title,
  // in the heading's words.
  lists: [
    #set document(title: [Lists])
    #set page(..small)
    #outline(title: [Contents #unsourced[address]])
    = Site *at #unsourced[address]*
    == Cost #est[\$5]
    #figure([A], caption: [Plan #unsourced[scale]])
    #figure([B], caption: [View])
    #outline(title: none, target: figure)
  ],
  // A sheet's head and foot, and two rows with an item in the same words as the head's.
  sheet: [
    #set document(title: [Sheet])
    #set page(..small)
    #sheet((1fr, 1fr), ([Item *#unsourced[unit]*], [Cost #unsourced[currency] #est[\$5]]),
      ..rows(60, r0: unsourced[unit], r41: unsourced[unit]),
      table.footer([Total], [#unsourced[total]]))
  ],
  // A sheet whose rows hold notes, drawn a page at a time, its head and foot by press on each.
  pages: [
    #set document(title: [Pages])
    #set page(..small)
    #sheet((1fr, 1fr), ([Item #unsourced[unit]], [Cost]),
      ..range(40).map(i => ([Row #i#if calc.even(i) { footnote[Note #i.] }], [1])).flatten(),
      table.footer([Total #est[9]], [#unsourced[total]]))
  ],
  // A sheet in columns, whose head prints twice a page, and another with the same words.
  columns: [
    #set document(title: [Columns])
    #set page(..small)
    #sheet((1fr, 1fr), ([Item #unsourced[unit]], [Cost]), across: 2, ..rows(170),
      table.footer([Total], [#unsourced[total]]))
    #sheet((1fr, 1fr), ([Item #unsourced[unit]], [Cost]), across: 2, ..rows(20))
  ],
  // typst's own table, under a line, with an item in a row in the same words as the head's.
  table: [
    #set document(title: [Table])
    #set page(..small)
    #show figure: set block(breakable: true)
    #figure(table(columns: 2, table.hline(), table.header([Item #unsourced[unit]], [Cost]),
      ..rows(60, r40: unsourced[unit]), table.footer([Total], [#unsourced[total]])))
  ],
  // A table's head that prints once, and a table in the same words after it.
  once: [
    #set document(title: [Once])
    #set page(..small)
    #table(columns: 2, table.header(repeat: false, [Item #unsourced[unit]], [Cost]),
      ..rows(50, r0: unsourced[a], r40: unsourced[b]))
    #table(columns: 2, table.header([Item #unsourced[unit]], [Cost]), ..rows(4))
  ],
  // A table that fills its last page, so typst ends it on the next, where the page's own header
  // prints an item and the table's head does not.
  filled: [
    #set document(title: [Filled])
    #set page(width: 12cm, height: 8cm, margin: 2cm, header: [Form #unsourced[number]])
    #table(columns: 1, table.header([Item #unsourced[unit]]), ..rows(10))
    After.
  ],
  // A page's own header, facing pages' apart, and its footer, with an item on the last page alone,
  // and one in the text in the header's words.
  page: [
    #set document(title: [Page])
    #set page(..small,
      header: context if calc.odd(here().page()) [Form #unsourced[number]] else {
        [#unsourced[number] #h(1fr) Form]
      },
      footer: context [Rate #est[\$5] #if here().page() == 3 { unsourced[signed] }])
    #lorem(330) #unsourced[number]
  ],
  // press's title-block() on every page, with its own note, and its footer, whose status is in bold.
  title-block: [
    #set document(title: text(fill: slate)[Form #unsourced[number]])
    #set page(..small, margin: 3cm, header: title-block(meta: [Site *#unsourced[address]*]),
      footer: footer(status: [*#unsourced[status]*]))
    #lorem(330)
  ],
  // title-block() at the head of each of two forms.
  forms: [
    #set document(title: [Form *#unsourced[number]*])
    #set page(..small)
    #title-block()
    One.
    #pagebreak()
    #title-block()
    Two.
  ],
  // press's footer alone, its title and its status each with an item in the words of one in the
  // text, on pages as long as what they hold.
  footer: [
    #set document(title: [Form *#unsourced[number]*])
    #set page(..small, height: auto, footer: footer(status: [Draft #unsourced[reviewer]]))
    #unsourced[number] #unsourced[reviewer]
    #pagebreak()
    Two.
    #pagebreak()
    Three.
  ],
  // A title and a section's name, each with its item in bold, and the running head's note. brief
  // prints its author nowhere.
  section: [
    #show: brief.with(title: [*Manual #unsourced[number]*], author: [*Sam #unsourced[surname]*],
      header: running-head(meta: [Edition #unsourced[edition]]))
    = *Safety #unsourced[scope]*
    #lorem(1300)
  ],
  // A letter's writer and date, each in bold, which its page-two header measures and prints.
  letter: [
    #show: letter.with(title: [Letter], author: [*Sam #unsourced[surname]*])
    #dateline[*12 May #unsourced[year]*]
    #lorem(1900)
    #signature()
  ],
  // A writer whose item is in a part that sets its words in context.
  writer: [
    #show: letter.with(title: [Letter], author: [Sam #context [#unsourced[surname]]],
      date: [12 May], contact: ([Town],))
    #lorem(900)
  ],
  // Two items in the same words.
  same: [
    #set document(title: [Same])
    #set page(..small)
    Account #unsourced[number]. Meter #unsourced[number]. Cost #est[\$5], and #est[\$5].
  ],
  // A table of several heads, each of which typst stops printing where the next takes its place.
  heads: [
    #set document(title: [Heads])
    #set page(..small)
    #table(columns: 1, table.header([#unsourced[a]]), ..rows(12), table.header([#unsourced[b]]),
      ..rows(30), table.header([#unsourced[c]]), ..rows(30))
  ],
  // A table whose head comes after two pages of its rows, one of them in the head's words.
  lower: [
    #set document(title: [Lower])
    #set page(..small)
    #table(columns: 1, ..rows(30, r0: unsourced[a], r12: unsourced[b]),
      table.header([#unsourced[a]]), ..rows(20))
  ],
  // A sheet in columns in the page's own header.
  heading: [
    #set document(title: [Heading])
    #set page(..small, margin: 3.5cm, header: sheet((1fr, 1fr), ([Item #unsourced[unit]], [Cost]),
      across: 2, ..rows(8)))
    #lorem(330)
  ],
)
#cases.at(sys.inputs.case)
