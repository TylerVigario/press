# press — instructions for an agent working on press

press is a scaffolding kit for Typst documents: a folder of files a repository holds and
imports by path. This file is for changing press itself. **Using press in a repository is
README.md's** — it ships in every release, and an agent in a consuming repository reads that.

Read this whole file before changing anything. Every trap listed has already happened.

---

## What press is, and what it is not

**A kit of files, imported by path.** A document writes `#import "/third_party/press/lib.typ": *`
and builds with plain typst and press's fonts. There is no namespace and no version in any
import; the copy a repository holds is the version it builds with.

**Universal.** A repository takes press with the tools its system already has — the
installers README.md gives one line each — and builds from whatever runner it already uses. It
never adopts just, or anything else, for press. `press.just` is one adapter, for repositories
that use just already; underneath it are plain typst and the `sh` scripts in `tools/`, which
any runner calls.

**One output for screen and print.** Every part must work in both media: a part that works in
only one is not finished.

**Additive.** press sets no page and installs no show rule of its own accord: nothing takes effect
until a document calls it. Its templates, `base`, `brief`, `letter`, `recipe` and `resume`, each in
a file of its own in `lib/`, are functions a document applies with `#show:`, each press's universal
default for a kind of document. A repository imports one as it is, applies it through a shared
template of its own, or copies one and changes its copy; press says nothing about which.

press grows from the documents that use it: a template or part is added when a real document
needs it, built for both media, and offered to every document from the next release.

---

## The tree

| | what |
|---|---|
| `lib.typ` | the one file a document imports, which imports every file in `lib/` |
| `lib/` | `tokens.typ` (colours, faces, sizes, gaps, presets, the calibration and `printer()`, the version), `parts.typ`, `composition.typ`, and a file for each template, with the parts only it uses: `letter.typ` holds the letter's, `resume.typ` the résumé's `entry` |
| `press.toml` | `version`, the version last released, and `typst`, the oldest typst press works with |
| `template/` | the starters `tools/new.sh` copies, one for each template, named for it: `base.typ` applies `base`, and `brief.typ`, `letter.typ`, `recipe.typ` and `resume.typ` theirs; each imports `../lib.typ` so it compiles in place |
| `calibration.typ` | the print calibration sheet, for US Letter or the paper its input `paper` names; imports `lib.typ` |
| `fonts/` | the vendored faces, and `fonts/licenses/` with each one's licence text |
| `tools/` | what every runner calls, just among them: `new.sh`, `build.sh`, `all.sh`, `watch.sh`, `clean.sh`; beneath them `stamp.sh`, `check.sh`, `report.sh`, and the audit's two Python passes, `ink-margin.py` and `line-overlap.py`, with `drawn.py`, which both read what a page draws with, and `inputs.sh`, which `build.sh`, `all.sh` and `watch.sh` read their `--input` options with; `settings.sh`, which `stamp.sh`, `check.sh` and `watch.sh` read a repository's `.press.toml` with, its zone and its folder of fonts; and `install-typst.sh`, which a repository's CI installs typst with, downloading through `fetch.sh`, which press's CI downloads its tools with too |
| `press.just` | recipes for repositories that use just |
| `README.md`, `FONTS.md`, `PRINTERS.md`, `LICENSE` | the consumer guide, the font account, how a printer is recorded for press, the AGPL |
| `printers.csv` | the printers press's calibration is measured on, a row for each printing of the calibration sheet, which `lib/tokens.typ` reads |
| `.gitignore` | ships in the kit, so a repository that commits press's folder ignores the build record in it |
| `.gitattributes` | ships in the kit, so a repository that commits press's folder checks it out with LF, which `sh` needs, and its fonts as binary |
| `install.sh`, `install.ps1` | the installers each release attaches beside the kit, not inside it |
| `.github/`, `CLAUDE.md`, `CHANGELOG.md`, `cog.toml`, `justfile`, `.markdownlint-cli2.jsonc` | press's own machinery |

**The release bundle is an allowlist** in `.github/bundle.sh`: the kit rows above, nothing of
the machinery. A file the kit needs is added there on purpose; anything else stays out.

**The installers in the tree are templates.** `bundle.sh` writes `press.toml`'s
version and the SHA-256 of the archive each one fetches over their `@VERSION@` and `@SHA256@`,
so a release's installer installs that release and refuses any other bytes. Unstamped, they
refuse to run.

**`press.toml` is the one place each version is written.** `lib/tokens.typ` reads it —
`press-version` prints `version`, and an assert refuses a typst older than `typst` — and
`tools/stamp.sh` reads `typst` before the flags an older typst would stop on. It is not a
`typst.toml`: press is not a Typst package, and the audit treats a directory holding a `typst.toml`
as a package's.

---

## Changing press

**Every change is a pull request.** `main` takes no direct pushes, and a pull request merges
only once its checks ran against the current main. Pull requests squash-merge with the title
as the commit, so the title must be a conventional commit; the type decides the next version.
`sh .github/setup.sh` sets a clone up: git runs `.github/hooks`, whose `commit-msg` checks each
message as the title check does, with the cocogitto `setup-cog.sh` pins, which setup installs in
the clone's git directory.

**CI** runs each assertion as a job of its own, named for what it asserts, and
`.github/rulesets/main.json` requires each by that name; `.github/contexts.sh` fails when the
two disagree, or a name passes 100 characters, where GitHub cuts it. It builds and audits the
calibration sheet and the audit's known cases in `.github/audit-cases/` (a `pass-*` document is
a false finding fixed once, a `fail-*` one a fault a pass must catch), compiles each template in
place and as `new.sh` scaffolds it, rebuilds to prove an unchanged page keeps its stamp, checks
`all` and the version, and runs each layout check, a `.github/<name>.sh` and the `.typ` it
measures; does all of that again at the oldest typst and just press accepts; builds the release
bundle and installs it in a scratch repository to scaffold, build and audit there with no just,
checks every typst digest the kit pins, and runs both installers against the bundle served
locally (install, update, refusals, and install.ps1's TLS setting); and runs shellcheck,
over `press.just`'s recipes, every composite action's `run:` steps and the hooks too, markdownlint
(lines ≤ 100), actionlint, `gh actions-lock --verify`, a JSON parse, an
invisible-character scan and CodeQL. A false finding fixed gets a `pass-*` case. A layout fix
gets a `.github/<name>.sh` and its `.typ`, run by a job on press's typst and one on the oldest,
each a context in `main.json`, which is applied with `gh api` once the change is merged, and each
with `timeout-minutes: *timeout`, which `timeouts.sh` requires of every job.
The tools CI installs are pinned by hand, with digests; the weekly Pins workflow opens an issue
for each release a pin is behind (`sh .github/pins.sh` shows the same comparison). markdownlint-cli2
is the one installed from a lockfile, `.github/markdownlint/`'s, which holds every package it uses
by its integrity, and Dependabot proposes its bumps. A new version is taken once it is a week
old: Dependabot's `cooldown` holds each update that long, and an npm major two; the `.npmrc` beside
the lockfile holds an install that resolves versions there, and the Pins workflow reports a
release only then. A security update is not held. typst's pin is
the kit's own, `tools/install-typst.sh`, which the toolchain action runs and every repository's CI
runs too, so a bump reaches them all with the next release; it carries a digest for each
architecture it installs, and `.github/typst-digests.sh` checks every one against typst's release.
A workflow names each action by its release tag, and `.github/workflows/actions.lock` records the
commit it runs at: a change that adds or edits a workflow, or a `uses:`, runs `gh actions-lock`
in the same change, and never edits the lockfile by hand. Only a workflow the lockfile records
starts, by the `workflow-lockfile` Actions policy, which `.github/rulesets/README.md` describes.

**The floors** are `press.toml`'s `typst` and `press.just`'s `set minimum-version`. CI's
jobs on the oldest toolchain install exactly those, from the toolchain action's `OLDEST_` pins,
and one fails if they disagree. Raising a floor is a deliberate edit in both places.

**Versions are tags.** Nothing in the tree is named for a version, so a change is made where
the file is, with nothing to copy or rename. Only the Release workflow writes `press.toml`'s
version: `.github/version-check.sh`, in CI and before a release decides, refuses any other.

**Releasing is one run of the Release workflow, dry run first.** It derives the version from
the commits and gates on CI. A job holding no credential writes the version into `press.toml`
and `CHANGELOG.md`, builds the bundle from that tree, and reports each file's digest; a job of
its own, which runs nothing of the tree's, signs the build's provenance over those digests.
The forge then constructs the `release:` commit, by the `vigario-press-release` App, on the
commit the run built, without moving main. The run checks each file against the provenance,
publishes the GitHub release on that commit with `press.tar.gz`, `press.zip`, `install.sh`,
`install.ps1`, `SHA256SUMS` and `provenance.sigstore.json` attached, which creates the tag,
and only then moves main to it by fast-forward. Never tag by hand. Its `bump` input is
`auto`, the commits' own step, or `patch`, `minor` or `major` to override the step; with
nothing that bumps since the last tag there is no release either way. If main moves during the
run, it stops with nothing published.
If it fails after publishing, CI's version check fails on every pull request until a new run
with `auto` finishes it: that run moves main to the tag only once it has checked the tag names
the release's own commit. `CHANGELOG.md` is generated except for its
hand-written first release, "Initial release.", which `.github/write-changelog.sh` keeps (until
cocogitto/cocogitto#580 is fixed).

**When behaviour changes, change README.md with it.** It is the only guide a consuming
repository has.

---

## Traps

- **Every template's import line is an interface.** `new.sh` rewrites exactly
  `#import "../lib.typ": *` into the copy's root-relative path, and refuses if the line is not
  there. Keep the line as it is in each starter, or change them and `new.sh` together. A new
  template is a file in `lib/`, imported by `lib.typ`, and a starter in `template/` of the same
  name that applies it, which `new.sh`, `templates.sh` and the bundle pick up; add both to the
  files `bundle-check.sh` requires. `templates.sh` fails on a template with no starter of its name.
- **Every build is audited through `check.sh`, from `stamp.sh`.** `stamp.sh` hands over the
  files its compile read and what typst printed (`PRESS_BUILT_DEPS`, `PRESS_BUILT_LOG`), with
  `PRESS_AUDIT=optional`, so a missing tool skips the audit with one line instead of failing,
  after press's marks and the footnotes, which need only typst, are read and reported: open items
  and estimates are still counted, and the measuring grid, a line of code that wraps and a footnote
  on another page than its number still fail;
  `check.sh`'s own compile sets `PRESS_IN_CHECK`, so it is not audited twice. A build's stdout
  is its one status line, which `build.sh` hands to `report.sh`; findings go to stderr.
- **Every pass reports through `found <pass>`** in `check.sh`, so a document's
  `// press: accept <pass> — <why>` can apply to it. A new pass gets a name in `$passes` and
  in README's list, or a document can never accept it. Only the document's own file accepts.
  The measuring grid, `form(probe:)`, is not a pass: no document may accept it, so it fails
  through `rc` and never through `found`.
  The Python passes exit 3 for a finding (`FINDING`) and 2 when they cannot run (`die()`), and
  check takes only 3 as a finding: Python exits 1 of its own accord, for a script it cannot
  parse or an error nothing caught. Keep a finding's status apart from 0, 1 and 2, or a broken
  tool reads as a finding a document has accepted.
- **A part prints again through `_again`.** An open item counts each time it prints, so a part
  that prints a second time what a document gave it once, as `continued()` prints a letter's date
  and `footer()` its title, prints it through `_again`, and the audit leaves that print out. What
  typst prints again, a contents list's entries, a table's head or a page's own header, the audit
  tells for itself, in `$marks_query`. Where it cannot tell, it counts each print, never fewer than
  there are: `item-count.sh` holds a case for each, and a new way to print again goes into it.
- **`unsourced()` never reads where it lands.** It records where its page's header and footer are,
  and the audit reads the item's place. A part that measures an item, as `continued()` measures a
  letter's date, would measure one whose place is still moving, and typst gives up without
  settling it, with a warning, which fails the audit.
- **A part names a side for the line, `start` or `end`.** `left` and `right` are the paper's, for a
  margin, a calibration's edge or a place on a form, and in a part they set a page read right to
  left the wrong way about. A stroke or an inset a part takes goes through `_sided`, which gives
  typst the sides it knows (typst/typst#2997), and a sheet's strokes through `_ruled`, since
  typst's table, as nothing else of typst's does, draws a stroke's left at the right in a table read
  right to left, and a black rule of its own on each side a stroke leaves out, which
  `sheet-sides.sh` fails on. What a part sets between things in a row, a dot or an arrow, goes through
  `_between`, or typst orders the row by its letters, and an arrow can point back; a row with only a
  space between, a value and its word, takes `_hold` there. `direction.sh`
  draws every part and template both ways and fails on one that is not the other's mirror, or that
  `direction.typ` does not set: a new part goes into it.
- **The build record is one file, `.build-record`, in press's folder**, kept out of git by the
  kit's `.gitignore`; nothing goes beside a document or its PDF. It is a cache, which an update
  replaces with the folder. A document's stamp is a record, not a cache: it is kept in
  `.press-stamps` at the repository's root, which the repository commits, and never in press's
  folder, or an update would stamp every page anew.
- **A part draws a fill or a stroke in press's colours through `_cal` or `_stroke`,** in context, or
  a calibration never reaches it: `_cal` gives one of press's inks or tints as the document's
  calibration sets it, and `_stroke` a line at least as wide as its floor. A stroke a part takes as
  an argument goes through `_stroked`, which draws any stroke typst takes as `_stroke` draws
  press's, and a rule across the part through `_rule`, since typst's `line()` stops the build on the
  `none` a document may give. Each value a part draws with is an argument, named as
  `lib/parts.typ`'s head says; a new one goes into `part-values.typ`, or into
  `part-values-alone.typ` for a part that cannot be drawn twice in one document, a template's head
  or a list of sources, and `part-values.sh` fails on one that changes nothing the part draws. Text
  needs neither: `_calibrate`, which every template applies through `_house`, sets each of press's
  inks the calibration darkens, wherever the text is, and an equation with it, but not a smart quote
  on white: a rule that sets one costs it the kerning beside it (typst/typst#5353), so it keeps
  press's own ink there, and takes the darkened one only in a part on a tint, where its text must
  hold 4.5:1. It holds code typst highlights, in typst's colours and not press's, to the
  calibration's ink through `_floored`. `floors.sh` sets every part in every template and fails on a
  colour or a line the floors should have changed; a new part goes into `floors.typ`. A part that
  fills with one of press's tints sets what it holds through `_on-tint(…, tint, …)`, its inks and
  its highlighted code alike, and a shape on it through `_shaped(pairs:)`, or a calibration whose
  fill darkens the tint leaves its text under 4.5:1 there: `tint-text.sh` and `highlight.sh` fail on
  that, and a new such part goes into `tint-text.typ` and `highlight.typ`.
- **A part set at the body's size takes `1em`, never `sz.body`,** or it keeps press's 11pt in a
  document set at a size of its own, and a face it names keeps press's there too. What is smaller
  than the body, a label or a table, is a step of `sz`, so a small body never makes it smaller.
  `document-face.sh` sets every template and each part set at the body's size in another face and
  size; a new such part goes into `document-face.typ`.
- **press's own calibration is computed twice,** each from `printers.csv`, the median of each
  printer's latest printing at normal quality, or press's numbers before it had a sheet where it
  records none: `calibration` in `lib/tokens.typ`, which every template takes by default, and
  `floor=` in `tools/check.sh`, the audit's floor at each edge for a document that declares none.
  A template records the bands it was given as a `press-edges` mark, which check reads only where
  the document's own sources mention `calibration`; `printers.sh` fails when the two disagree.
  Change both together. The band every preset clears is `_band`, 0.48in, and not press's own: a
  template widens a margin by as much as its calibration's band exceeds it, press's own among them.
- **A page with bleed is measured from its cut, by what it draws and not by its pixels.** A
  calibration's `bleed` is the page's own, which `_page` sets, and a preset's own wins over it;
  its `edges` are then how far inside the cut the audit keeps all that does not bleed.
  `ink-margin.py` reads each thing on such a page from `drawn.py`, pdftocairo's SVG as shapes,
  images and glyphs, and passes a shape or an image that reaches the sheet's own edge. pdftocairo
  shrinks a page to a whole number of points unless it is told `-noshrink -nocenter`, and then
  drops what is off the first page's sheet, so pages are read in runs of one size. A new kind of
  SVG element or a new typst's way of drawing one goes into `drawn.py`, and `bleed.sh` holds a
  case for each kind there is.
- **A part that lays itself out by the room its page has left asks `_is-held` first,** as `units()`
  and `sheet(across:)` do, and a part that keeps itself whole holds its content through `_held`, as
  every one that goes through `_fit` does. In a block kept whole, typst can give the block's height
  for the page's, and a sheet in columns ran on out of its unit and off the page. However such a
  part is laid out, it starts on the same page, or typst goes from one layout to the other and gives
  up without settling it. `units-settle.sh` fails on both, and a new such part goes into
  `units-settle.typ`.
- **A part takes no place on typst's first pass for a real one.** Nothing has a place then, and
  `here().position()` gives the paper's top corner. A part that believed it found more room than a
  page has, or took a link for one in the header, and was laid out another way on the next pass,
  and typst gives up after five. So a part asks `_left` for the room its page has left and
  `_in-furniture` whether it is in a header. typst knows a part from one pass to the next by the
  line that made it, so a group that runs past its page is drawn by one line, whatever its columns
  start with, or all it holds has no place again for a pass. `units-settle.sh` counts the passes
  and fails on more: a new such part goes into it too.
- **In a block with padding, a page is less by what is above the part and what is below it,** and
  typst gives only the two together. A part's place on its page is already below what is above it,
  so one that took its place off that height took the padding above off twice, and left room for a
  unit or a row at the foot of a page. A part gives `_left` what is `_above` it, which it reads from
  where its columns start on a page after its first, so each column marks its top. `padded-room.sh`
  holds a part in a padded block to where it stands on a page as much shorter: a new such part goes
  into it.
- **The height typst gives a part is not the room its page has for it.** It leaves out the notes of
  the words above the part, and in a table's cell, a head or a foot repeated on each page. A sheet
  in columns, or a group, that took it for the page reckoned the pages before its last as full ones,
  and shared out as the last page's what was not: one footnote in the words above left a page all
  but empty. So one that ran on takes the room from typst's last pass, through `_rooms`. What is
  placed at the `bottom` beside the part, `<press-sheet-foot>` or `<press-units-foot>`, says where
  its page ends, as `_page-end` reads it, but not in a list or a panel. There, where typst goes from
  one column to the next of its own accord, what the first holds fits and what starts the next does
  not. A column break of press's own shows neither, so the part records each, `<press-sheet-breaks>`
  and `<press-units-breaks>`, and a sheet has none before its last page: with one there, what a page
  holds showed on one pass and not on the next, and typst gave up. It has one only where a row can
  split, which would otherwise start on the page before. `padded-room.sh` sets both under a note and
  in such cells, and holds the last page's columns to be level: a new place or a new part that
  shares out its pages goes into it.
- **A part kept whole is let break by where typst drew it, not only by the height typst gives it.**
  In a table's cell that height takes in a head or a foot repeated on each page, so a part that fit
  it, and not what is between them, stayed whole: its table left a page empty, and on the next the
  part ran over the foot or off the page, with all after it in a pile below. typst makes nothing
  taller than its page, so a mark after such a part, or one placed at its `bottom`, is still at the
  page's end. `_fit` marks both ends of a part, and `_cut` reads them; `units()` and `sheet()` find
  by `_too-tall` the least height that fits none of their pages. Where typst drew a thing is read
  with how tall it was on that pass, never with how tall it is now: typst's first pass has nothing
  in a contents list and sets every footnote's number one digit wide, so a unit can be lines taller
  on the next, and by that height one that fit its page had run past its end, and was broken for
  good. Each says so again on every pass, or the part would be whole again on the next. A part reads
  its own marks and no other part's, or a long document takes many times the memory, and knows them
  by its place, `me`, which typst has from its first pass, never by a counter, which it has a pass
  later. A group tells a unit it lets break by `_let-break`, a style, since a state too would say so
  a pass late. Notes make a page's height less too, and one that broke for that alone would have to
  be whole again: with a note of another part on its page, a part goes by what the table leaves of a
  page, `_own-page`, and with one of its own it waits for `_whole-on`. Taking any note there for the
  reason left a tall part whole and the note of the part after it a page early, over no number. A
  page's own next column is another page to a part, and `_beside` tells whether two places are in
  one. `table-room.sh` holds each part to its room at every length, with a footnote and with none,
  and a new one press keeps whole goes into it.
- **A part reads its page's size from `_page-size`, never from `page`.** typst gives a page turned
  with `flipped: true` the width and height it had before it was turned. A part that took them so
  stopped a banner short of the paper's edge, and sent a sheet's footnotes to another page than
  their rows. A margin comes from `_margin`, a bleed from `_bleed` and the height of a page's text
  from `_text-height`, which all read it there. `turned-page.sh` fails on a file in `lib/` that
  reads the size itself, and on a part drawn otherwise on a turned page: a new part that reckons by
  its page's size goes into it.
- **A part that holds footnotes and is kept whole stands in a block of its own in the page.** typst
  sets the notes of all that fits a page first, and lays the page out again in the room they leave,
  and only a block kept whole, in no `layout()`, grid or other block, takes its notes with it to the
  next page (typst/typst#5314). So a part goes through `_fit`, which sets it in such a block, and
  counts its notes in its height; and `units()` breaks the columns of a group that has notes itself,
  a page at a time, by the room they take. Which notes a part holds, typst knows only from its last
  pass, so a part finds them between two marks. A mark holds nothing that changes, and a
  `layout()`'s function uses nothing that does, or typst takes it for another, which has no place
  yet. typst looks only at the part's first note, and in a part that breaks at none, so one whose
  notes do not all fit is pushed: `_pushed` sets a block before it too tall for the page, which
  takes the part along, and a space that takes the block's height back. It is pushed until it leaves
  its notes behind, and then never again: a part that asked each pass anew went from one page to the
  other. Where no page has room for that block and the notes at once, the column is broken before
  the part instead, if `_breaks` says so. A break leaves behind what is right above the part, where
  typst takes it along with a block, so there is none under a heading, or under a part that leads
  what follows it, as `entry()` does, which marks its foot with `<press-leads>`: a new such part
  does too. Nor is there one where the part moved and the mark before it went along: nothing is
  above it in what holds it, and a panel would be left empty. The page a part is sent on to can be
  given less its notes, so the mark that says it was sent keeps the height it was sent by.
  `part-notes.sh` fails on a note on another page: a new part that is kept whole goes into it, one
  that nearly fills a page into `part-notes-tall.typ`. typst moves such a block alone, and would
  leave a heading right before it at the foot of the page, so it takes `_led`, and `_led-end` comes
  after it, but never where it is taller than its page: at the end of a list, typst cannot tag it,
  and stops the build (typst/typst#8915). `part-heading.sh` fails on a heading left behind, and on
  that, and a new such part goes into it too.
- **In a table's cell a part kept whole moves with its notes only by a push, or breaks.** typst
  takes its block on to the table's next page and leaves the notes, as it does a `layout()`. The
  push there has to fit that page, less what the table repeats on it, with the part's notes. typst
  leaves both out of the height it gives, and a push that failed for want of that room took passes
  that a part in another has not got. So `_cell-ends` measures the head and the foot from the rows
  of the table round the part, which typst gives. Where no page holds the part and its notes between
  them, `_pushed` says at once to let the part break, and the part tells its `layout()` by
  `_let-break`, for good; where what is above the part leaves no room for the notes of both, the
  part has a page of its own. The height typst gives a cell's last page is only what is in it, so no
  part breaks by that, nor a sheet a row. A part drawn whole can be taller than it was drawn, where
  that is all of its page. A sheet's row does the same by `split`, in its `<press-sheet-cut>` mark,
  and a group by `tell`: in its first unit, or between its units where all of it would fit but for
  its notes. A group knows where its cell ends by a mark at its foot, and what is above it can have
  left its own notes behind and be about to move, so under such a one it waits a pass before it
  breaks. `table-room.sh` sets each part with a note, and fails on one on another page than its
  number, and on a part moved on and broken there all the same.
- **A row of a grid that breaks tells each of its units to break where it starts.** On its own a
  unit of the row went on to the next page, away from those beside it, and took passes to find its
  own notes a page. typst can draw a note twice, once over no number, and still give it once, on the
  right page, to all that asks: only the PDF's tags refuse it. So a check of notes writes the PDF.
- **A part that can break takes its notes along through `_with-notes`, or `_whole-on`.** Where all
  of a `callout()` went on to the next page, typst left its notes on the page before, over no
  number; and where a page had room for one but not for its note, typst left it there and set the
  note alone on the next. So such a part goes through `_runs-on`, which sets what `_with-notes`
  gives to come before it and on its block, and sets its body through `_body`, whose first words
  say which page it starts on. For the first, `_whole-on`: where the mark before the part stayed on
  the page before and a note did too, the column is broken before the part, for as long as that
  page has no more room. It waits a pass where a part press keeps whole comes first in it, which
  finds room for its own notes. For the second the part is pushed, as `_pushed` pushes one kept
  whole, for as long as the page it left has no room for it: words above it that typst first set
  taller would else leave a page short. A part `_fit` lets break, as a tall `unit()`, asks
  `_whole-on` alone. A note is parted where its own number is on another page, or in another of the
  page's own columns, and not where the body is: one in a title stays with the title. Asked of
  every part, the queries of `_whole-on` made a document of 240 notes take up to 80% longer to
  build, and twice the memory, so a part kept whole asks nothing. `_with-notes` asks first for the
  part's own parted notes, and the rest only where it has one: typst keeps a note's entry beside
  its number in the document's order, so one query from the part's start to its end finds them.
  Asked by each part of all the document's notes, the same question made one with 100 panels take
  four times the memory. `part-notes-held.typ` sets each such part, and `part-notes-foot.typ` sets
  those that go through `_with-notes` at a page's foot; a new one goes into both.
- **A part that always breaks, as a `callout()` or one given `breakable: true` does, goes through
  `_runs-on`.** It has to say how tall it is, as `_fit`'s parts do: it said nothing once, so
  neither it nor a part round it knew what opened its body, and its label was left on a page alone
  over a `unit()` that fit a page but not under it. Its marks stand in its own block, which is as
  it would be without them. In a `layout()`, as `_fit` sets a part, or in one block more, typst
  kept all it holds again each time it laid out the page, and a document of parts with many notes
  took up to half as much memory again. So it is measured, in the mark before it, only where a part
  round it asks, by `_titles`: measured always, callouts that hold sheets took half as much memory
  again, and nearly half as long again to build. One asked about is measured on every pass, since
  typst can draw it shorter than it is in a table's cell, where what it holds runs past the end.
  Its label always goes along: `_with-notes` keeps its notes. `table-room.sh` sets such parts round
  one that opens them, and `nested-memory.sh` a group four deep in them: a new one goes into both.
  `sheet-work.sh` fails where a callout is measured and no part asks.
- **What a part tells what it holds is a style, never a state.** typst knows a state a pass late. A
  part finds on its second pass that it has no room for its notes and breaks, but by a state the
  sheet in it was drawn whole once more, with nothing of its rows for the next pass to go by: that
  pass found none and stopped the build, or typst gave up. So `_held` says so by a font feature no
  font has, and `_is-held` reads it. What stood in a part kept whole was where that part stood, so
  on the pass after, a group is laid out in one piece as before, and a part takes no height from
  it. In a list typst leaves behind the notes of a part it moves, so one there is pushed on its
  second pass and does not wait to learn how it can go on; and where the push left the notes, the
  column is broken before the part if it can be, and the part breaks only if not. typst gives a
  page in a list less by the notes on it, and a last page as only what is on it, so `full` in
  `_fit` adds them back, but in a table's cell only as `_cell-ends` says. A part whose notes are
  found in a document that has others settles otherwise, so `part-notes-alone.typ` sets each such
  part in a document of its own, with a case for each of these: a new part that holds others, or a
  new way to push or break one, goes into it.
- **What pushes a part on holds an empty line as far down as the part's first, `_level`.** typst
  sets a list item's number level with the first line in the item. A push comes before the part and
  has none of its own, so the number stood at the item's top, 5 to 18pt above the part's words.
  typst says nowhere how far down that line is, so `_level` measures it, beside a box as tall as the
  part, and only for a part that is pushed. One that starts with a grid, as a `decision()` does, has
  no such line, and its number stands at its top on every page. `list-number.sh` sets the parts
  press pushes first in an item: a new one goes into it.
- **A rule that draws a heading prints what `_heading` gives it, set through `_hanging`.** typst
  hands such a rule the whole heading, and one that prints only its `body` drops the number a
  document gives it, while the contents and references still print it, and the audit passes that.
  The number keeps its case, and the lines after the first start under the words, as typst's own do,
  which typst does for a paragraph alone: padding would take the rule and the inset a document sets
  on a heading's block. `heading-number.sh` sets each template's headings with a number: a new rule
  goes into its `own`.
- **A part's title over its body stands in a block given `_over-body`,** as `item()`'s does, or a
  page can end on the title alone where the part is taller than a page. Its `_fit` is `titled:
  true`, and gives `goes`, whether typst is to take the title along, as `_opens` finds. The block is
  `width: 100%`: typst makes one with no width as wide as its longest line, and justified text stops
  short of the edge. The title in it ends in `#parbreak()`, or it is no paragraph, for a tagged PDF
  or a rule of the document's own; and a title that `_left-out` says is not there takes no block.
  `label-break.sh` holds each such part to all of it, and a new one goes into it.
- **A part that opens another's body breaks where no page has room for it and the title over it.**
  typst takes a title along to the next page, with what it heads, and at the top of that page leaves
  it there alone; in a table's cell with more pages to come, the two go on from page to page and
  leave each empty. By the height typst gives it, such a part fits. So the one that is let break,
  whose body it opens, finds that out by `_opens`, for each part that opens the next in turn, and
  tells them all by `_let-break`, by their heights, at once: each finding it a pass after the one
  round it, three deep, took passes typst has not got. What follows the part can stay behind, and is
  not counted. `_opens` reads the marks up to its own part's end alone: those of the parts after it
  still change, and typst takes that for not settled. A group in columns is told so of its first
  unit, and breaks that one alone: what it is told is no page's height. Taken for one, it was lost
  as soon as `_rooms` read the page's own from where the group ran on, the unit was whole again, and
  each title over it took a page to itself. `table-room.sh` sets parts in others, two and three
  deep, in a table, a list and the page, and fails on a title alone, and on a part broken that fits:
  a new part with a title goes into it, and a new way to lay out what opens a body.
- **On typst's first pass a part tells what it holds how much its title takes, by `_under-titles`.**
  No part has a mark then, and `_opens` knows of no title, so what fit the page, but not under the
  titles over it, was kept whole. typst left each title a page of its own, and set all that was
  under it again for each, with every question those parts ask kept again each time: a unit in three
  decisions took 2.5 GB, and three units in three did not build in 14. So on that pass alone a part
  that breaks measures itself with nothing in it, `made(…, body: [])`, and a part or a group's first
  unit that is `_tight` under that breaks, as `_opens` has it do from then on. And a block that
  holds a part and can break has `width: 100%`, or typst sets it a second time where its pages come
  out of two widths, as where the first is empty, and each part round it doubles that.
  `nested-memory.sh` builds parts three and four deep in a gigabyte: a new part with a title goes
  into it.
- **A title goes along over a part with notes only where a page has room for it, the part and the
  notes.** A note on another page than its number fails the audit, and a title alone does not, so
  where the two cannot both be right the title stays, by `goes` in `_opens`: where it holds a note,
  which typst would leave behind, where no page has room for them all, and in a grid's cell over a
  group whose first unit holds one, where typst moves the row and press can push only what is in it.
  There it `stays` for good, or it would go back and forth. `part-notes-alone.typ` holds a case for
  each, and a new one goes into it.
- **A group under a title is pushed before typst sets it back.** Title and group go on together,
  each note with its number. Once the group is drawn as one with notes, typst sets the title and the
  first unit back on the page they left, where they fit with the first note; the others do not fit,
  so all goes on again and leaves those that did. That shows a pass later, under a title one too
  many. So `set-back` in `_stacks` pushes the group at once, by what that page has left, which
  `room-under` reckons: from the mark before the outermost part, which stays there, or, in a list, a
  table's cell or under a heading that starts the page, where it goes along, from the last thing on
  that page typst can find. Only where no note is parted yet: one that left a note behind may belong
  there. Where that page has room for the unit and all its notes, the group goes back there and is
  not pushed: in a list typst lays the item out again in what the notes leave, and a push as tall as
  the unit and its notes would need their room twice. What goes back with it is all from the page's
  top, and a heading takes space there that it left behind, as `heading-band` does its `v(2pt)`. A
  push is no taller than that page would have to hold, and has to fit its own page above all the
  notes there, which `fill` counts, or a unit beside the first goes a page further. A block of a
  height of its own shows nothing of itself, so right under one a group can still be pushed on that
  fits. `part-notes-alone.typ` holds a case for each, and an array in a case is how many rows are on
  each page, for what shows only in where the group stands.
- **In a table's cell a title goes along over a group by what the table leaves of a page.** typst
  takes all of the row on and leaves the notes, so a push is no use, and the title once stayed over
  any group with a note. By `_table-ends` the group breaks from the start as it would on the next
  page, and `_opens` lets the title go where the two and the first unit's notes fit there. It stays
  over a part with a note of its own, but where the part round it breaks anyway and a page has room
  for both; under two titles, where the first unit's note does not fit, which typst has no pass left
  to find out; and over a first unit that holds a sheet with a note, which would go back and forth.
  On typst's first pass, or the one after a part first breaks, a row with no room goes from page to
  page and lands on the cell's last, which is only as tall as what is in it: all of it is drawn
  there in a pile, its end above its start. For the pass after that the title stays, and the next
  has places to go by. A part that turns from whole to breaking is new to typst, and so is a group
  in it, which knows of no note for a pass: under three titles and a repeated head that is one pass
  too many, in a narrow band where all of it fits a page but for that head. A first unit that is no
  part of press's, as words are not, has no mark of its own, so `_opens` reads the group's. Notes at
  the start of each unit hid two of these faults, so a check of a group tries them at its end too.
- **What reckons a page of its own counts the titles that go along to it.** A sheet, a group and a
  part that is pushed each work out what the next page holds, and the titles over them take their
  room there, one for each part whose body they open. `_titles` gives those, without the padding
  above them, which is counted with the rest: a title counted with its own, or not at all, left a
  note on the page before. What padding is above a part and what below comes from `_padded-by`,
  which takes what press's parts say of their own, and halves only what it cannot tell: an `item()`
  has all of its below. A change to any of it is tried on a letter page too, with units nearly as
  tall as the page, and in a table, a list and a grid: each has shown what the small pages of the
  checks did not.
- **An expression of `lib/`'s own `#let` ends with its line.** At the top of a file, `.any(…)` on
  the line after a closing bracket is text, and the function returned the array before it. typst
  holds an error back while it lays a document out, so the part that called it was gone for a pass,
  and typst gave up without naming it. Such a function has braces round its body.
- **A part in columns starts by where the one before it is to end, `<press-run>`.** The last page of
  each is split level by where typst's last pass put the part, so it ended right a pass after it
  started right, and a few in a row took more passes than typst has. So `units()` and
  `sheet(across:)` leave a mark at their start and their end, and `_room-now` goes from one part to
  the next on one pass: the start's says where the part ends by the room it has, and
  `_pieces-between` what is between two, which `_start-under` sets again. What typst shows nothing
  of is only inferred: a page break, from what went to the next page though there was room for it,
  and a block of the document's own, from where the next thing stands. It goes no further than a
  footnote, whose room only typst knows, so groups with notes still wait for each other. A mark that
  changes, by a last digit even, costs a pass, so what one holds is rounded, and a part in a table's
  cell that has yet to run past a page leaves out its page's size, which typst gives it wrong, and
  takes that of another there. And a group is split where it starts with too little room for all of
  it, and stays split, so it is never to be taken to start where typst would not set it: one that
  fits a page needs room for the first unit of each of its columns, or two units side by side came
  out on two pages. `runs-passes.typ` sets a dozen parts in a row, and `units-settle.sh` counts the
  passes: a new part that runs on in columns leaves the marks, and goes into it.
- **A group of units with notes takes its page's height from the last pass, not from the
  `layout()` it is drawn in.** typst lays a page out again as it finds its notes, and gives what is
  in a list or a grid less height each time. It knows a note by where its unit stands, so a group
  split another way each time left the notes of each on the page, over no number, and typst wrote no
  PDF. The height it keeps is the largest typst has given it, with the page's notes added back:
  never one typst has not given, which set typst adding pages until it ran out of memory. The notes
  are added back only where they make up exactly the page's text, or in a part with padding, that
  text less the padding above the group twice, as a part's is the same above and below.
  `units-notes.sh` fails on a note printed twice, a group that does not settle, and a page left
  part empty.
- **A group with notes in a cell takes where its page ends from a mark at the cell's foot.** typst
  leaves a head or a foot it repeats on each page, and a cell's padding, out of the height
  `layout()` gives, so a group filled each page by room it did not have, and a unit went on without
  its note. What is placed at the `bottom` of a cell that runs on to another page stands where typst
  ends the cell there, above all of those and the notes. So `_stacks` places `<press-units-foot>`
  beside the group's block, never in it, where it would only stand under what the group holds, and
  keeps what it said on an earlier pass. It says nothing where it is no lower than the last unit on
  its page, nor where a note of that page went on to a later one, since typst kept that note's room.
  Asking it reads the page of every note in the document, so only a group with a unit on a later
  page does; typst lists the notes of a group's columns one column after another, not page by page,
  so a page's own cannot be found by halving. Before it says anything, the group takes its page from
  `_table-ends`, as a sheet does, or it would fill the first by what the head takes too. Where that
  is more than typst gives it, either a block of the document's own pads it, and it keeps to what
  typst gives, or it is on the cell's last page, which says nothing. What a table repeats is
  measured in the table's own text, not in the smaller text of a part in it: the quarter of a point
  between the two passed for padding. `units-notes-alone.typ` holds a case for each, and a new place
  a group can stand goes into it.
- **A page of a group with notes is filled by the notes of all it holds.** Filled a column at a
  time, by the notes so far, the first column took every unit it could, and their notes left none of
  the page to the next. So `fill` in `_stacks` finds the most units that fit a page's columns above
  all of their notes, and splits them level. A page's height comes from what typst gave the group on
  its last pass, `given`, and the notes of that same pass, never from the most it has given and the
  notes of another, which do not add up, and cost the group a pass. `units-notes-alone.typ` holds
  each page's columns to as many units, or one more.
- **In a group with notes, press says where a unit taller than a column starts, and what follows
  it.** typst fills a page before it knows its notes. It set the next unit under such a unit's end,
  where it fits but for its note, then moved it on and left the note; and it started such a unit
  under those before it, had no room for its note there and set that on the next page, though the
  unit then went no further than the next column. So each such unit in `_stacks` marks where it
  ends, the units after each go on from there by `fill`, and the start of one, down to its first
  note's number, by `head`, is filled as one more unit after those before it. Where it ends moves
  with the notes of its page, which `grown` allows for. A unit that fits a page, but not with its
  note, is such a unit too, from the pass that finds the note. Set in another block from then on, it
  has no place for a pass and knows of no note, and by its own measure it would go on to a column it
  takes itself to fit, so its group tells it to break where it starts. The group then can fit its
  first page, which shows nothing of a head repeated on the next, so it keeps what it saw there,
  `top`, or the unit would be whole again. Where only the notes of a page send its last lines on to
  the next, typst, which has yet to find them, sets the next unit on that page and leaves its note
  there: once it has, that unit starts the next column, `spilt`, and stays there, or typst goes from
  one to the other. Where a unit's own last lines took its number to the next column, `head` says
  nothing of it, so `start-of-tall` gives it a column from its top still, but not one that started
  under another unit's end and has its note: that ran on for starting there. Each such unit costs a
  pass of the five typst has, so a group with several can fail to settle. A note further down one is
  typst's to place, as in any part that breaks. A group with no notes is typst's to fill, and press
  only reads where it put the units of the last page. `units-notes-alone.typ` holds a case for each.
- **A group that starts a page asks what the page before had left.** Its first unit can fit there
  but for its notes, and typst then moves it and leaves the notes. A pass spent finding that out is
  one the group may not have, so two marks say it: one before the group, which stays under what is
  on that page, and one `_body` puts before a part's body, since at the top of a body the first goes
  along with the group. A part that sets its body otherwise than through `_body` costs a group in it
  that pass. The first also says how much of the group goes back, once its notes are known. In a
  list's item or a cell that goes on whole, both marks go along, and nothing says what that page had
  left: the first unit goes back alone, and the rest a pass later, which a group in three columns
  may not have. Taking all of a page to be left there instead can put the group back where it was,
  for good. Only a note on a page before the group says that the group moved: one that a unit
  further on left behind does not. A mark set there to look at it changes what typst does: a thing
  placed before a block stays behind where a tag goes along.
- **Each block that only holds a part together is written where it is used,** `block(.._bare, …)`.
  typst knows a block from one pass to the next by the line that made it and by how many that line
  made before it. Made by one function for every part, a block more in one part, as a part takes
  once its note is found, left every part below it with no place for a pass, one of the five typst
  has. `units-settle.sh` counts it.
- **A sheet whose notes typst parted is a table on each page.** typst has no way to keep a table's
  row with its notes, so once its last pass set one on another page than its row, `sheet()` takes
  the rows that fit each page above their notes and draws each page's as a block kept whole. A sheet
  in columns whose rows hold a note does so wherever it runs past its page: press shares out its
  last page, and which rows those are takes the room the notes leave on the rest. What typst did for
  the whole table is then the sheet's to do for each page, and what it adds goes into both: the
  widths of auto columns by typst's own rule, `widths`, lines that name their rows, `lines-of`, and
  the head and foot. It goes on so once it has begun, or it would go back and forth. typst gives a
  sheet a page's height less the notes on it on every page but the first of what holds the sheet, so
  the sheet adds the notes back and keeps the most it has seen: a height that went down again would
  set typst going back and forth. It takes the room of a page to be its own, so where typst shares
  that out, in `columns()` or beside something else with notes, it leaves the sheet to typst,
  marked, for good: drawn a page at a time there it lost rows off the page's foot. `sheet-notes.sh`
  fails on a note on another page than its row, on a row lost or over a note, and on a page left
  while it has room for the next row: a new place a sheet can stand goes into it.
- **A sheet that is to go on to the next page is pushed there, and a break is its last resort.** In
  what typst breaks across pages, a list, a cell or a part, typst sets a page before it finds its
  notes, so a sheet's first rows go on and leave their notes behind, or stay and send them on. A
  column break leaves a list item's number or a heading behind, so what sends the sheet on is a
  block before it, as `_pushed` sends a part, half way between the least that the page it leaves has
  no room for and the most that fits the next above the notes: at either end it failed where press
  measured a point off. It is a break only where something above the sheet stayed, or no block is
  both. The marks before the block and in it say only where they are, since a mark that holds a
  place changes with it and costs typst a pass, and what one pass finds, `sent`, `short`, `tried`
  and `cell`, the size mark tells the next. The block after a push takes no gap above it, or the
  sheet stands lower on its page than typst sets it.
- **In a table's cell a sheet goes by the table, `_table-ends`, and asks for it once.** Its foot can
  stand no lower there than what the sheet had on the page when typst first measured it, and the
  height typst gives the last page is only what is on it. Which tables are before the sheet changes
  with each pass, as the sheets above it settle, and typst does not settle what asks for them.
  Between the cell and the sheet is the padding of each part round it, which a part gives in its
  marks as `pad`, by `_pad`: a new part that holds a body in an inset gives its own. A block of the
  document's own gives nothing, so `_padded` reads its padding from the height typst gives, but only
  where the sheet stands half of that below the cell's top, or a last page would pass for a padded
  one. `sheet-notes-short.typ` sets a sheet of a few rows in each such place down a page, in 24
  documents: in four, they took 7 GB each. A new place goes into it, and what it cannot hold is
  named there, in `left-out`.
- **A footnote prints at the page's text size and width, not at its number's.** A part that measures
  the notes it holds, in text of another size or a narrower column, measures them through
  `_notes-printed`, which reads the size from where typst's last pass set them: a group that
  measured them as its own text left pages all but empty in a `unit()`. Where no page has two notes,
  it reads it from how far one is above its page's foot. Any other notes in the document show the
  size, so a check of it needs a document of its own, as `units-notes-alone.typ` is for each of its
  cases, or one where no page has two, as `sheet-notes.typ`'s part `one` is. Where no note shows it,
  as where the only one is split over two pages, it is the size of the text round the outermost part
  press knows of, `_size-round`, and not that of the part that asks.
- **What a part only measures holds nothing that measures itself.** A sheet in columns measures each
  of its rows, and a unit or a group round it measures the sheet, so a `layout()` in every cell of
  what is measured ran ten times over, and a long list took seconds to build. A sheet's cells mark
  their heights only where they are drawn and a page can end, and a part in a block kept whole is
  not measured again. So whatever measures a part, or a unit, measures it through `_held`: measured
  as it is, a sheet of 48 rows with notes was set about five times more for each part round it, and
  four deep took 2.5 GB to build, not 1. typst keeps each question a part asks of the document, and
  asks it again for whatever holds the part, each time that is laid out. `sheet-work.sh` counts what
  typst lays out and fails on more.
- **`banner()` is as tall wherever it stands.** What it draws above its words is `outset`, drawn
  outside its block: a block whose height depends on the page it lands on moves to another page
  and changes again, and typst gives up without settling it. `banner.sh` fails on any warning.
- **The build record keys on everything typst does not list.** `stamp.sh`'s `key()` holds the
  fonts in each font path, typst's version, press's tools, the flags, a document's inputs among
  them, the zone and typst's environment; typst's `--deps` lists the rest. A new thing a build
  depends on goes into `key()`, or an unchanged record hides its change from every build after.
- **The page passes read a copy with every scan hidden** when the document reads an image file
  (`scan()`, in `lib/parts.typ`, and `--input press-scans=hidden`). `stamp.sh` compiles that
  copy at the document PDF's own stamp (`PRESS_STAMP_AS`), so it lays out exactly as the
  document does; the Python passes take the document's PDF as a name to report findings against.
- **The glyph check reads typst's PDF/A-2b refusals by their words.** `check.sh` compiles a copy
  as PDF/A-2b and takes each `could not be displayed with font` error for a character no face
  draws; any other error sends it to probing the characters typed in the sources. A typst that
  words the refusal otherwise sends every document there, and `fail-glyph-from-data` audits clean:
  add the new words.
- **press knows typst's highlighting by its colours.** `_floored` darkens code typst highlights
  in its own theme by matching each colour that theme sets text in, `_theirs` in `lib/parts.typ`:
  no rule can read a token's colour but one in context, which makes a long listing three times as
  slow. A typst whose theme sets another colour prints it as
  typst gives it, under press's floors; `highlight.sh` fails on that, naming it: add it.
- **The audit's glyph scan leaves out exactly press's `lib.typ` and the files in its `lib/`**,
  found beside `press.toml`, and the files of any Typst package, found beside a `typst.toml`. A
  document kept in press's directory, such as the calibration sheet, is still scanned.
- **Editing `press.just`:**
  - `just` takes the last comment line before a recipe as its description; every recipe
    carries an explicit `[doc("...")]` for that reason. Keep it, and check `just --list`.
  - `source_directory()` is press's own directory (`press_root`); `justfile_directory()` is
    the consuming repository's root (`root`). Swapping them sends output into press's tree.
  - `[working-directory(root)]` on every recipe is required: without it a `mod` consumer
    resolves every path against press's directory.
  - `all` takes its directories as the shell's own arguments: it is `[positional-arguments]`
    and reads `"$@"`. Interpolating `{{ dirs }}` joins every name into one string and splits a
    name with a space in it.
- **The installers' stamp lines are an interface.** `bundle.sh` substitutes them and
  `bundle-check.sh` finds them by their exact text, indentation included (`version='…'` in
  `install.sh`, `$sum = '…'` in `install.ps1`). Change all three together.
- **`install.ps1` is ASCII only.** Windows PowerShell reads a script with no byte order mark in
  the system's code page. It throws instead of exiting: run through `irm | iex` in someone's
  session, `exit` would close it. That session keeps whatever the installer sets in its process,
  too: a process setting it changes, as it adds TLS 1.2 to one that lacks it, it puts back in a
  `finally` and says so, and `install-tls.sh` fails on one left changed.
- **Every release's provenance names `.github/workflows/release.yml` and `main`,** and README's
  *Verify a release* checks a file by both. Renaming either changes that check for every
  release after it, and README must then say which releases take which.
- **The archives are made with the tools `bundle.sh` names, each by its upstream version,**
  GNU tar, gzip and Zip as Ubuntu 26.04 carries them, and it refuses any other. The jobs that
  build the bundle, CI's and the release's, run on `ubuntu-latest`: when GitHub moves the label
  to an image whose versions differ, they fail there until `bundle.sh` names the new ones. A
  release made before keeps the versions its tag's `bundle.sh` names, which a rebuild of it
  needs.
- **The tools run in Git's `sh` on Windows**, from `cmd.exe`, PowerShell and npm alike. Keep
  them POSIX `sh`, and run them on Windows before claiming they work there.

## Do not

- **Do not make press a Typst package again.** A package cannot hand fonts to the compiler or
  carry the tools beside it, and a version in every import only restates what the copy a
  repository holds already says.
- **Do not make a repository need just,** or any one runner. Whatever press does must be
  reachable with plain typst and `sh`.
- **Do not point the guides at `vendor/`.** Other toolchains own it, as the README's *Any
  directory under the project root works* says. The guides use `third_party/press`.
- **Do not add a markdown path.** Markdown-to-PDF was tried and removed. Documents are `.typ`.
- **Do not make a template specific.** A template is press's universal default for a kind of
  document, and stays generic: what one repository alone needs belongs in that repository's
  own copy. Refuse a change that would fit one repository at the others' cost; when enough
  documents need a different default, offer a separate template beside it.
- **Do not build a template on another template.** A template is composed from parts and keeps
  its own lines for all that makes it its kind, so it can be read, or copied, on its own, and is
  free to differ from the others. Its file in `lib/` imports `tokens.typ`, `parts.typ` and
  `composition.typ` and nothing else; `templates.sh` fails on any other import. The rules every
  template applies alike, none a kind's own, are `_house` in `lib/parts.typ`: its title and
  author, the calibration, the shape each state draws, and how it sets code, equations, quotes,
  links and the paragraph before a signature. Each template applies it with one line, so a
  change to them reaches all five; `templates.sh` fails on a template that does not apply it
  once.
- **Do not fix a word a template or part prints.** A part's words are its `words` argument, a
  dictionary with the English written in full as the default and every key checked through
  `_words`, as `enclosures(words: (singular: …, plural: …))` is, so a document that imports press
  can change them without copying. Content the document supplies, `callout(label:)` or
  `panel(label:)`, is not press's words. A template takes the title block, header or footer it
  places, and its pages' numbering, as an argument too: a page rule written after its head starts a
  new page.
- **Do not give a name of typst's another meaning.** `header` and `footer` are a page's head and
  foot in every template, as in typst's `page`, and the title at the top of page one is the title
  block. `header` once named that in two templates and the page's head in a third, so what a
  document learnt of one was wrong in the next. An argument two templates share is one thing in both.
- **Do not tell a repository how to use press's templates.** Imported as they are, copied and
  changed, or not used at all, it is the repository's choice.
- **Do not make anything take effect on import.** A template applies only when a document
  calls it with `#show:`; a part only where it is placed. A styling helper a document opts into
  is fine to offer.
- **Do not treat a suggestion as a decision.** A name, structure or convention you proposed
  and nobody explicitly answered is **not** approved. Ask, or leave it unbuilt.
