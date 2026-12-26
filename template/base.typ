// A document that lays out its own page, from press's base template. It imports press and applies
// base(), which sets the page, the type and the rules for code and links, and draws nothing; the
// rest is placeholder for your own. Use it as it is, apply your repository's own template that
// wraps base(), or copy base() into your repository and change your copy: press prefers none of
// them.
//
//   sh third_party/press/tools/new.sh docs/<name> base    (or `just new docs/<name> base`)
//
// copies it to docs/<name>/main.typ, with the import below rewritten to where press sits.
// In press's own tree the import is relative, ../lib.typ, so the starter compiles there.
//
// What only you can supply, a name, a date, an address, is marked unsourced(): it prints in
// red, and every build says how many are left until each is replaced. The rest is an example to
// rewrite.
//
// ---------------------------------------------------------------------------
// What a document on base does here:
//
//   1. IT NAMES ITSELF ONCE, to base(): a PDF viewer shows the title and lists the file by it,
//      and title() and footer() print it from there.
//   2. IT SETS ITS OWN PAGE, above all that prints: a page rule written after something has
//      printed starts a new page. `preset:` gives base() another page, `preset: reading`.
//   3. ITS RULES COME AFTER BASE'S, and win over them: `#set par(leading: 0.58em)`.
// ---------------------------------------------------------------------------

#import "../lib.typ": *

#show: base.with(
  title: unsourced[Document title],
  author: unsourced[Your name],
)
#set page(numbering: "1 / 1", footer: footer(status: unsourced[status]))

#title()

What this page is for, in a sentence. base draws nothing, so everything on the page from here is
yours to lay out: press's parts, typst's own, or both.
