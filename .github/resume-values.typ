// resume-values.typ — a résumé's headings and name, for .github/resume-values.sh. --input case=
// names what resume is given: nothing (own), one of the values it sets its headings or its name
// with, or a body size of 12pt alone (size) and with its headings set at 1.1 times it (size-1.1).
#import "/lib.typ": *

#let given = (
  own: (:),
  heading-size: (heading-size: 14pt),
  heading-weight: (heading-weight: 400),
  heading-tracking: (heading-tracking: 0pt),
  name-size: (name-size: 30pt),
  name-weight: (name-weight: 400),
  size: (size: 12pt),
  "size-1.1": (size: 12pt, heading-size: 1.1 * 12pt),
).at(sys.inputs.at("case", default: "own"))
#show: resume.with(title: [Probe], author: "Pat Example", ..given)

= Experience
#entry([Network technician], [Valley Broadband], [2021 – present])
