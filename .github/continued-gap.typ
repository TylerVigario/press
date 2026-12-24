// For continued-gap.sh: a letter whose pages after the first are half a point apart in width, twice
// over: from 10pt narrower than holds its writer's name, its date and its page on one line of
// continued()'s header to 10pt wider, and from 4pt narrower than holds the name beside a centred
// date to 24pt wider. So the name's end comes to every distance from the date: wrapped, on one line
// with the date beside the page, and on one with the date at the centre. The name and the date are
// words pdftotext gives a box each.
#import "/lib.typ": *

#show: letter.with(title: [Letter], author: "Writerone Writertwo Writerthree",
  date: [18 November 2026])

Body.
#context {
  let name = measure(text(size: sz.fine)[Writerone Writertwo Writerthree]).width
  let date = measure(text(size: sz.fine)[18 November 2026]).width
  let number = measure(text(size: sz.fine)[Page 20]).width
  let sheet(width) = page(width: width + 2in, height: 2in, margin: (x: 1in, y: 0.75in))[Body.]
  for i in range(-2, 39) { sheet(name + date + number + i * 0.5pt) }
  for i in range(-8, 49) { sheet(2 * name + date + i * 0.5pt) }
}
