// shop.typ — a page set for a print shop, for .github/bleed.sh: a band through the bleed, and words
// 0.22in inside the cut, which press's own calibration lets pass and print-shop's distance does not.
#import "/lib.typ": *
#show: base.with(title: [A page for a print shop], author: "press", calibration: print-shop)
#banner(height: 2in)[On the band]
#place(top + left, dx: 0.22in - 1.05in, dy: 4in)[Words near the cut]
