// safety-message.typ — safety-message() for .github/safety-message.sh, as --input case= names it:
// each signal word's message on a page of its own, the first under the template's head (words); the
// same in words of the document's own (own-words), under a calibration whose palest even fill is
// 2:1 (fill), in a script read from the right (rtl), with no symbol (bare), and with a symbol of
// the document's own (symbol); and a signal, a symbol or words it does not take, each of which must stop the build (bad-signal,
// bad-symbol, bad-words). --input template= names the template. Each message is "Message", at the
// size a document's text is.
#import "/lib.typ": *

#let case = sys.inputs.at("case", default: "words")
#let template = (base: base, brief: brief, letter: letter, recipe: recipe, resume: resume).at(
  sys.inputs.at("template", default: "base"))
#let given = if case == "fill" { (calibration: (fill: 2)) } else { (:) }
#show: template.with(title: [Probe], author: "press", ..given)
#set text(dir: if case == "rtl" { rtl } else { ltr })

#let args = (
  own-words: (words: (danger: [Gefahr], warning: [Warnung], caution: [Vorsicht],
    notice: [Hinweis])),
  bare: (symbol: none),
  symbol: (symbol: [Own]),
  bad-symbol: (symbol: "triangle"),
  bad-words: (words: (danger: [Gefahr])),
).at(case, default: (:))
#if case == "bad-signal" { safety-message("warn")[Message] }
#(("danger", "warning", "caution", "notice").map(signal => safety-message(signal, ..args)[Message])
  .join(pagebreak()))
