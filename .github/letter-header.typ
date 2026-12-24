// letter-header.typ — a letter of two pages or more for letter-header.sh: on the page --input preset=
// names, by the writer --input writer= names, set for the calibration --input calibration= names,
// and with no page-two header where --input header=none.
#import "/lib.typ": *

#let given(key, values) = values.at(sys.inputs.at(key))
#show: letter.with(
  title: [Letter], date: [24 December 2026], contact: ([Town],),
  author: given("writer", (
    short: "Sam Example",
    // 59 characters: too long to stand beside a centred date on one line.
    long: "The Law Offices of Somebody, Somebody Else and Partners, LLP",
    accents: "Élodie Ångström",
    hebrew: "ישראל ישראלי",
  )),
  preset: given("preset", (
    card: card, reading: reading, a4: (..card, paper: "a4"),
    // A top margin between the two, given as one for the top and the bottom.
    between: (..card, margin: (x: 1.05in, y: 0.85in)),
  )),
  calibration: given("calibration", (
    own: calibration,
    wide: (edges: (top: 1in, bottom: 1in, left: 0.48in, right: 0.48in)),
  )),
  lang: if sys.inputs.writer == "hebrew" { "he" } else { auto },
  ..if sys.inputs.at("header", default: "") == "none" { (header: none) },
)
#lorem(1100)
