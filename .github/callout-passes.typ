// callout-passes.typ — two callouts whose footnotes send the second on to the next page, for
// .github/units-settle.sh, which counts the passes typst takes.
#import "/lib.typ": *

#show: brief.with(title: [Parts], author: "press")
#let note = footnote[A note of a line.]
#block(height: 565pt)[Words#note]
#for _ in range(2) { callout(label: [Mind])[One#note two#note. #lorem(60)] }
