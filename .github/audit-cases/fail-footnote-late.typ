// The second row stays on page one and its footnote starts on page two, as typst does with a note
// that fits only without its row: the audit names both pages.
// expect: footnote 1 is on page 2, and its number on page 1
#import "/lib.typ": *
#set page(width: 400pt, height: 400pt, margin: 50pt)
#set text(font: face-text, size: 10pt)
#set document(title: [A note after its number], author: "press")
#block(height: 246pt)[Words.]
#table(columns: (1fr, auto), [Bolt], [2], [Seal#footnote[From the maker.]], [12], [Gasket], [4])
