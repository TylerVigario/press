// A second number for one note, by the note's label, prints no note of its own, so there is none
// to be on another page. A document that sets its notes in the margin by a rule of its own shows
// typst's number nowhere, and one in a contents list is a note of its own.
#import "/lib.typ": *
#set page(width: 400pt, height: 400pt, margin: 50pt)
#set text(font: face-text, size: 10pt)
#set document(title: [A note numbered twice], author: "press")
#outline()
= Seals#footnote[The large ones.]
One#footnote[From the maker.] <maker>
#pagebreak()
Two#footnote(<maker>), and @maker.
#pagebreak()
#show footnote: it => place(end, dx: 30pt, box(width: 28pt, text(6pt, it.body)))
#show footnote.entry: none
Three#footnote[In the margin.]
