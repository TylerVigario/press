// checkbox.typ — a checkbox at its default size, for .github/checkbox.sh, with an x beside it,
// alone on each page: inline in sz.micro text, inline in 24pt text, in a sheet()'s cell with the x
// in the next, and as a list's marker before an item that is the x. Nothing else on a page draws,
// so its only ink is the box and the x. On the last page, a line of g's in 6pt text, small enough
// that the box would rise into their descenders, and the box at the end of the next line.
#import "/lib.typ": *

#set page(width: 2in, height: 1in, margin: 0.25in)

#text(size: sz.micro)[#checkbox() x]
#pagebreak()
#text(size: 24pt)[#checkbox() x]
#pagebreak()
#sheet((auto, auto), ([], []), head-fill: none, stripe-fill: none, checkbox(), [x])
#pagebreak()
#set list(marker: checkbox(), body-indent: 0.6em)
- x
#pagebreak()
#text(size: 6pt)[gggggggggg \ #h(1fr) #checkbox()]
