// The second row starts page two and leaves its footnote at the foot of page one, as typst does
// with a row that fits only without its note: the audit names both pages.
// expect: footnote 1 is on page 1, and its number on page 2
#import "/lib.typ": *
#set page(width: 400pt, height: 400pt, margin: 50pt)
#set text(font: face-text, size: 10pt)
#set document(title: [A note before its number], author: "press")
#block(height: 236pt)[Words.]
#table(columns: (1fr, auto), [Bolt], [2], [Seal#footnote[From the maker.]], [12], [Gasket], [4])
