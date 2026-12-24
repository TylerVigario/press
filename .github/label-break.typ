// A labelled callout, panel, safety message, unit and list of sources under brief, for label-break.sh: each starts
// below a spacer that leaves room at the page's foot for its label and not for the line under it.
#import "/lib.typ": *

#show: brief.with(title: [Probe], author: "press")

#pagebreak()
#block(height: 9in, width: 100%)
#callout(label: [Callout label])[Callout body begins. #lorem(40)]

#pagebreak()
#block(height: 9in, width: 100%)
#panel(label: [Panel label])[Panel body begins. #lorem(40)]

#pagebreak()
#block(height: 9in, width: 100%)
#safety-message("notice", breakable: true, words: (danger: [Danger], warning: [Warning],
  caution: [Caution], notice: [Message label]))[Message body begins. #lorem(40)]

#pagebreak()
#block(height: 9.22in, width: 100%)
#unit([Unit label], "note", [Unit lead begins.], [#lorem(40)], breakable: true)

#pagebreak()
#block(height: 9.4in, width: 100%)
#sources(label: [Sources label], ("one", [Sources list begins], "https://example.org/one"),
  ("two", [A second source], "https://example.org/two"))
