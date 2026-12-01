// A finding the document accepts, with its reason: it prints, and does not fail.
// press: accept ink-margin — kept as sent; a record is not restyled
#import "/lib.typ": *
#set document(title: [Accepted finding], author: "press")
#set page(..card)
#set text(font: face-text, size: sz.body)
#place(top + left, dx: 0.25in - card.margin.x, dy: 1in)[Set too near the edge]
