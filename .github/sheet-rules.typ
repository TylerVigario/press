// sheet-rules.typ — a sheet at its rules' defaults, for .github/sheet-rules.sh: on page 1 a parts
// list, read and not filled in, and on page 2 the same list with two blank rows after it, a log
// filled in by hand. Neither has a fill, so the only long lines on a page are a sheet's rules.
#import "/lib.typ": *

#set page(width: 6in, height: 3in, margin: 0.5in)
#let parts(..a) = sheet((1fr, auto, auto), ([Part], [Count], [Cost]), head-fill: none,
  stripe-fill: none, ..a,
  [Breaker, 20 A], [4], [\$38.00],
  [Breaker, 30 A], [2], [\$41.50],
  [Wire, 12 AWG, 50 ft], [3], [\$64.20],
  [Box, single gang], [6], [\$2.10],
)

#parts()
#pagebreak()
#parts(blank: 2)
