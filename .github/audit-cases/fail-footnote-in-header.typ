// typst sets no footnote from a page's header, and prints its number all the same.
// expect: footnote 1 on page 1 has a number and no note
#import "/lib.typ": *
#set page(width: 400pt, height: 400pt, margin: 50pt)
#set text(font: face-text, size: 10pt)
#set page(header: [Parts#footnote[From the maker.]])
#set document(title: [A note in a header], author: "press")
Words.
