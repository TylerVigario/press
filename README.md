# press

A scaffolding kit for Typst documents: page presets, a type and colour system, ready-made
parts, a template, and tools that stamp and audit what you build. It serves anything from a
one-page information sheet to a conversation piece, a manual or a book, and one PDF serves both
the screen and the printer. Anyone can use it, under the AGPL (see [Licence](#licence)).

This README ships in every release, so a copy of press holds the one for its own release. The
one on press's repository page is main's, which can describe what no release holds yet:
[the newest release](https://github.com/TylerVigario/press/releases/latest) links to its tag,
whose README is that release's. Working on press itself? Its repository's
[`CLAUDE.md`](https://github.com/TylerVigario/press/blob/main/CLAUDE.md) covers that.

## Why this exists

**Every document should start from decisions already made well**, so its author spends the
effort on what it says. The page, the type, the colours and the parts a reader learns to
recognise are decided once, not again in every document.

Typst makes a good document easy to write and hard to keep consistent. Left alone, each one
re-decides its page, its type scale and how a warning looks, and the copies of those decisions
drift apart. press holds them in one kit every repository making documents can take, so a new
document starts from a ready-made template and ready-made parts, and a fix made for one
document reaches all of them at the next release. It offers rather than governs: its
templates are a universal default, imported as they are or copied and changed, as a
repository wishes.

It is more than styling. Its stamp marks each document with when its content last changed, so
a printed copy can be checked against the current one, and its audit catches the font and
glyph failures typst lets through without a word. A document is built the same way on every
machine, from fonts that ship with press.

**One output, read anywhere.** A press document is a single PDF that reads on a screen and
prints true, so every part is made for both:

- **Text is real text:** searchable, copyable, and set in vendored fonts, so it renders the
  same on every machine.
- **Links work on both:** they click on screen, and `link-note` footnotes their address for
  paper, or prints it in parentheses after them in a page's header or footer.
- **A document names itself once:** its title is the PDF's metadata, so a viewer shows it,
  and the template prints it in the title block and footer from there.
- **Colour is never the only carrier of meaning,** so a greyscale printer or a colour-blind
  reader loses nothing.
- **Commands are short and unwrapped,** so they copy cleanly from the screen and can be typed
  from paper.
- **Pages keep all ink clear of the printer's band at every edge,** 0.5in unless a calibration
  says otherwise, so printing at actual size never clips; on screen it is simply margin. Set for
  a print shop, a page's colour runs past the cut instead.
- **Self-contained.** If a fact is needed to act, it is in the document. A runbook kept beside
  the machine it describes is read exactly when that machine is down.

**From a sheet to a book.** The same tokens and parts carry a one-page reference card, a
proposal, a manual and a book. Short documents are best served today. press grows from the
documents that use it: a template or part is added when a real document needs it, and from
the next release every document can use it.

## Install

press is a folder of files your repository holds. From the directory it should live in —
`third_party/` at the project root, as this guide assumes — run the installer for your
system. It puts `press/` there, and run again it updates it.

**Linux, macOS:**

```sh
curl -fsSL https://github.com/TylerVigario/press/releases/latest/download/install.sh | sh
```

**Linux without curl:**

```sh
wget -qO- https://github.com/TylerVigario/press/releases/latest/download/install.sh | sh
```

**Windows, from PowerShell or `cmd.exe`:**

```powershell
powershell -NoProfile -c "irm https://github.com/TylerVigario/press/releases/latest/download/install.ps1 | iex"
```

Each release attaches its own installer, which installs that release: `latest/download` is the
newest, and `download/v<version>` in its place fixes one. The installer downloads its
release's archive, refuses it unless its SHA-256 is the one written into the installer, and
swaps the new `press/` in whole, so a file a release removed does not linger. A `press/` that
is not press, or is a git checkout, it leaves alone, and it changes nothing outside `press/`.

**Any directory under the project root works**: typst reads no file outside it, and `new.sh`
writes each import for wherever press sits. Not `vendor/`, which other toolchains own:
`go mod vendor` deletes whatever else is in it, its presence alone breaks `go build` in a Go
module with dependencies it does not vendor, and Composer projects keep it out of git.

**Commit `press/`.** The copy your repository holds is the version it builds with, and
`press/press.toml` says which. Run the installer again to move to the newest release: the diff
shows what changed.

**Without the installer,** the archives unpack with the same tools. Delete `press/` first when
updating, or files a release removed stay behind.

**Linux, macOS:**

```sh
curl -fsSL https://github.com/TylerVigario/press/releases/latest/download/press.tar.gz | tar -xz
```

**Windows, PowerShell 5.1 or 7:**

```powershell
$ProgressPreference='SilentlyContinue'; Invoke-WebRequest https://github.com/TylerVigario/press/releases/latest/download/press.zip -OutFile press.zip; Expand-Archive press.zip -DestinationPath .; Remove-Item press.zip
```

Under the Restricted execution policy, PowerShell 7 cannot load `Expand-Archive`; the
installer does not use it. Each release's `SHA256SUMS` lists both archives and both
installers, and *Verify a release*, below, checks any of them against the release and where
it was built. **Never stream the zip into `tar`.** A zip is read from its end: piped into `tar`,
files are dropped silently and it still exits 0. Pipe the tarball; unpack the zip from a file.

## Use it

A document imports press by its path from the project root:

```typst
#import "/third_party/press/lib.typ": *
```

and builds with plain typst, from whatever runs your builds:

```sh
typst compile --root . --font-path third_party/press/fonts --ignore-system-fonts docs/guide/main.typ print/docs/guide/main.pdf
```

The same three settings can come from the environment instead — `TYPST_ROOT=.`,
`TYPST_FONT_PATHS=third_party/press/fonts`, `TYPST_IGNORE_SYSTEM_FONTS=true` — which also serves
`typst watch` and an editor. press must sit under the project root, since typst reads no file
outside it. **typst does not create the output directory**; press's stamp tool does.

press's tools are plain `sh` scripts, called the same way from any runner:

| tool | does |
|---|---|
| `sh third_party/press/tools/new.sh docs/guide` | scaffolds `docs/guide/main.typ` from `brief`, its import written for where press sits; add `base`, `letter`, `recipe` or `resume` for another template |
| `sh third_party/press/tools/build.sh docs/guide/main.typ` | builds and audits each document named to `print/<same path>.pdf` and says in one line what it made: new, changed, unchanged or cached, pages, words, size and the stamp; given several, ends with the count. `--check` first runs the audit alone, refusing without its tools; `--input key=value` gives the document an input |
| `sh third_party/press/tools/all.sh [dir...]` | builds every document under the directories named (default `docs/`), not the files they are made of and not press's own, then the count; fails if any failed. `--check` audits them instead, and `--input` is given to each |
| `sh third_party/press/tools/watch.sh docs/guide/main.typ` | recompiles on every save to `print/<same path>.watch.pdf`, a preview beside the stamped PDF; takes `--input` too |
| `sh third_party/press/tools/clean.sh` | deletes `print/`; `.press-stamps` stays, so an unchanged page keeps its stamp |
| `sh third_party/press/tools/stamp.sh <doc> <pdf> <flags>` | builds, stamping the PDF with when its content last changed and keeping the old time when nothing on the page changed; makes the output directory; then audits it, where the audit's tools are installed |
| `sh third_party/press/tools/check.sh <doc> <pdf> third_party/press <flags>` | the audit alone, which refuses to run without its tools: typst warnings, fonts neither press nor the repository holds, characters no face draws, ink too near the edge, text off the paper, text printed on text, code that wraps, a footnote on another page than its number, a PDF with no title |
| `sh third_party/press/tools/install-typst.sh <dir>` | installs the typst press is built and audited with into `<dir>`, pinned by version and digest, on Linux x86_64 or aarch64: for a repository's CI (see In CI below) |
| `sh third_party/press/tools/fetch.sh <url> <file>` | downloads a file, trying again where the server or the network failed, though not on a missing file, and says on stderr how each try went: the host that answered each hop, its status and the IDs it gave the request, and how long the last try took. `install-typst.sh` downloads typst with it |

`<flags>` are the three above: `--root . --font-path third_party/press/fonts --ignore-system-fonts`.

**Every build is audited.** A finding prints, and the build exits 1 with the PDF still written,
so a runner, CI and `all` see it and the page can still be looked at. Where the audit's tools
are missing, the build says the audit was skipped and why, and succeeds: building never
depends on them. `check.sh` is the same audit for when it must run, as in CI: without its tools
it refuses. The audit also says how many open items a document still carries for its owner
to supply, and how many estimates it prints, each marked with `unsourced()`, and fails for
neither: a draft carries them. A form page with its measuring grid on, `form(probe:)`, does
fail it: the grid is for measuring. So does a line of a code block too long for it, which wraps:
a command copies with a break in it, and on paper reads as two. So does a footnote that starts on
another page than its number, before it or after, and a number whose note is nowhere, as one in a
page's header is: on paper neither page says where the other half is. A character no face draws fails
it wherever it came from, typed, escaped or read from a data file: the audit compiles the
document again as PDF/A-2b, which typst refuses for such a character. A document that places a
PDF without `scan()` cannot be compiled that way, and only the characters typed in its own files
are checked; the audit says so. A PDF with no title fails it too: the title, a template's `title`
or `set document(title:)`, is what a screen reader names the document by, and WCAG and PDF/UA
each require one.

**An unchanged document is not built again.** One file in press's folder, `.build-record`,
records what each document's last build read — every file typst lists, the fonts, typst's
version, press's tools, the flags and the zone — each with a checksum, and what its audit said.
When all of it still matches, the build says cached at once, without compiling or auditing,
and repeats what the audit said. Unchanged is a different answer: the document was built again
and came out the same bytes, or other bytes whose every page draws the same pixels, and it keeps
its time. A press update that builds a part another way, a different typst, or a font file
rewritten without a glyph changing, changes the bytes and not the page; telling the two apart
takes poppler's `pdftoppm`, and without it other bytes count as changed. Only a build whose
audit ran in full and passed is recorded, so a failing document, or one built without the
audit's tools, is built and audited every time. The kit's own `.gitignore` keeps the record out
of git, an update replaces it with press's folder, and deleting it costs one full build per
document, never a wrong answer.

**A page the document did not set** — a scanned form it fills in, an embedded PDF page — is
marked with `scan(...)`. The audit then reads a copy with every scan hidden, so the scan's own
fonts, text layer and edge-to-edge ink are not findings, and what the document sets over it is
audited as usual. The copy costs a second compile, only for a document that reads an image.
A form filled in is a `form()` page for each page of it, its answers placed with typst's own
`place(dx:, dy:)` from the page's top-left corner and its boxes marked with `tick()`; its blank
is a scan already. The point is an answer's own top-left, where its capitals begin, or its
top-right in a language read right to left, still measured from the page's left. So an answer
meant to stand on a blank's line goes above the line by its capitals' height, about seven
tenths of its text size.

**A page with bleed**, which a print shop cuts from a larger sheet, is measured from its cut. A
colour or a picture that runs through the bleed, to the sheet's own edge, passes. Anything else is
a finding where it is nearer the cut than the calibration's `edges`: text, on that colour or off
it, a rule, and a colour that stops at the cut or short of the bleed, since a cut that wanders
takes the one off or shows the paper beside the other.

**A finding a document keeps on purpose** — a sent record that will not be restyled — is
accepted in the document's own file, naming the pass and why; a file it imports or includes
cannot accept for it, since a finding a shared file causes is that file's to fix:

```typst
// press: accept ink-margin — sent 2026-03-02, kept as sent
```

Its findings still print, then a line saying they are accepted and why, and they do not fail
the build. The passes are `warnings`, `fonts`, `glyphs`, `ink-margin`, `off-page`,
`text-on-text`, `code-wrap`, `footnotes` and `untitled`. An acceptance with no reason fails, and so
does one its pass finds nothing for: left standing, it would hide that pass's next real finding. A
pass that cannot run, for a missing or broken tool, fails the audit whatever the document accepts.

**A document's stamp is kept in `.press-stamps`**, at the repository's root beside `.press.toml`,
which the repository commits with its documents. Each build writes its document's line, the
document, its PDF, the stamp and the PDF's checksum, and drops the line of a document no longer
there. A build compiles the document at its line's stamp and keeps the stamp where the PDF has
that checksum, as typst makes the same bytes from the same inputs on any machine, so an unchanged
page keeps its time after `clean.sh`, in a fresh clone and on another machine, with no PDF there
to compare with. Where the bytes differ and the PDF is there, its pages decide, as above; where it
is gone, the page is stamped anew. A document that sets its own date, `set document(date:)`,
keeps press's stamp too once it has a line; the build that first writes one, finding the
document's date in the PDF, stamps the page anew. A line the build cannot read, as a merge can
leave, or a PDF listed twice, stops the build: keep one line for each PDF, or delete a line, and
its next build writes it again.

The stamp prints to the second, `updated 2026-11-08 01:50:23 UTC`, so two editions built in the
same minute print different times. It prints in the zone the repository names once, in
**`.press.toml`** at its root, where the tools run:

```toml
timezone = "America/Los_Angeles"
```

An IANA zone name, or `UTC` for documents read across zones, so every machine prints the same
time and an unchanged page stays unchanged wherever, and by whatever, it is built. With none named
the stamp prints in UTC, never the building machine's own zone. `PRESS_TZ` names another zone for
a build, over the file, and a tool's `--tz` for a run, over both: `build.sh --tz UTC`. The file
takes `name = "value"` lines and `#` comments, and a build fails on a line it cannot read or a
name it does not know, rather than leaving a setting unread. Its one other setting is `fonts`,
below.

A build with **`SOURCE_DATE_EPOCH`** set, as a reproducible build sets it, takes it for the
current time, as [its specification](https://reproducible-builds.org/specs/source-date-epoch/)
says: a page new or changed is stamped with it, and one unchanged keeps its stamp, or comes back
to it where the stamp is later. A value that is not a whole number of seconds stops the build.

**A build gives a document its inputs** with typst's own `--input key=value`, once for each, which
`build.sh`, `all.sh` and `watch.sh` take before the documents. A document that holds
`#sys.inputs.at("version", default: "draft")` prints the release it is built for so:

```sh
sh third_party/press/tools/build.sh --input version=1.4.0 docs/guide/main.typ
```

The audit compiles the document with the same inputs. Another value is another build, never a
`cached` one, and the page is stamped anew only where it prints differently, as a page that prints
its version does at each release. A key that starts with `press-` is press's own, and is refused.

**A repository brings its own fonts**, a house face, a display face for its titles or a script
press's faces do not carry, in a folder it keeps them in and names in `.press.toml`:

```toml
fonts = "fonts"
```

Every build then gives typst that folder beside press's fonts, and the audit takes each face in it
as vendored and still fails any other. A document names the face it is set in once, as its
template's `face`, with one of press's stacks after it for the characters it lacks:

```typst
#show: brief.with(title: [Guide], author: "Sam Example", face: ("Libre Franklin", ..face-text))
```

Its title, its headings, its parts and each page's head and foot are set in it with the body, and
its code and equations in press's own. `size: 10pt` beside it sets the body and the parts set at the
body's size. A set rule after the template, `#set text(font: ...)`, reaches what follows it, and not
the title or a page's head and foot. A display face goes where it is to be used:

```typst
#show: brief.with(
  title: [Guide],
  author: "Sam Example",
  title-block: title-block.with(face: ("Libre Franklin", ..face-text)),
)
#show heading: set text(font: ("Libre Franklin", ..face-text))
```

The folder's path is from the repository's root, and a build fails on one that is not there or is
outside the repository, whose fonts would make a page differ from one machine to the next. Keep it
out of press's folder, which an update replaces, and commit each font's licence with it. typst reads
`.ttf`, `.otf`, `.ttc` and `.otc` files, and no web font: a file for each weight, or a variable
font, whose one file draws them all. Where a face there goes by the name of one of press's, press's
is drawn. Plain typst takes the folder as a second `--font-path fonts`, or in the environment as
`TYPST_FONT_PATHS=third_party/press/fonts:fonts`, with a `;` between the two on Windows.

### From your runner

**npm** — on Windows npm runs scripts with `cmd.exe`, where `mkdir -p` makes a folder named
`-p`; press's tools make the output directory themselves:

```json
"scripts": {
  "press": "sh third_party/press/tools/all.sh",
  "press:build": "sh third_party/press/tools/build.sh",
  "press:check": "sh third_party/press/tools/all.sh --check",
  "press:watch": "sh third_party/press/tools/watch.sh"
}
```

`npm run press` builds every document under `docs/`, and `npm run press -- recipes` those under
another directory; `npm run press:build -- docs/guide/main.typ` builds one,
and `npm run press:watch -- docs/guide/main.typ` previews it.

**make:**

```make
.PHONY: all FORCE
all:
	sh third_party/press/tools/all.sh
print/%.pdf: %.typ FORCE
	sh third_party/press/tools/build.sh $<
FORCE:
```

A document reads more than its own file, its data and its chapters, and `build.sh` knows them
all: `FORCE` has make ask it every time, and an unchanged document comes back `cached`.

**just** — `press.just` is ready-made recipes for a repository that already uses just. One
line in its justfile: `import 'third_party/press/press.just'`, or `mod press
'third_party/press/press.just'` where it has recipes of its own (`import` refuses a recipe name it
already has). Then:

```sh
just build docs/guide/main.typ   # -> print/docs/guide/main.pdf, audited, and a line saying what it made
just watch docs/guide/main.typ   # a preview on every save -> print/docs/guide/main.watch.pdf
just check docs/guide/main.typ   # the audit, refusing without its tools
just all                         # every document under docs/, or under the directories named
just new docs/next-doc           # scaffold; just new docs/to-x letter for a letter
just clean                       # delete print/
```

Under `mod` it is `just press build …`, and `just press` lists the recipes; under `import`,
`just --list` does. Each recipe is one call to a tool in `tools/`, which any runner can call:
`build` is `build.sh`, `check` is `build.sh --check`, `all` is `all.sh`, `watch` is `watch.sh`,
`new` is `new.sh` and `clean` is `clean.sh`. `all` builds documents, not their parts: a file
named `_*.typ` is a part, and so is everything beside a `main.typ`, at any depth; press's own
folder is skipped, so `just all .` builds the repository's documents and not press's files. It
builds every one, then fails if any failed its audit. `all` hands `all.sh` its options,
`just all --input version=1.4.0 docs`; `build`, `check` and `watch` take a document alone, so one
that needs an option is built by calling the tool.

### Requirements

- **typst 0.15 or newer.** An older one is refused with a message naming both versions.
- **`sh`** for the tools. On Windows it comes with Git for Windows.
- **The audit** needs poppler (`pdffonts`, `pdftotext`, `pdftoppm`, `pdftocairo`, `pdfinfo`), a
  Python, and a grep with PCRE (GNU grep; on macOS, `brew install grep`); a build without them is
  not audited, though it still counts the open items and estimates, and fails while a form's
  measuring grid is on, a line of a code block wraps or a footnote is on another page than its
  number, which need only typst.
  Where `PATH` finds the wrong one, name it: `PRESS_PDFTOTEXT`, `PRESS_PDFFONTS`,
  `PRESS_PDFTOPPM`, `PRESS_PDFTOCAIRO`, `PRESS_PDFINFO`, `PRESS_PYTHON`, `PRESS_GREP` (`ggrep`
  on macOS). The audit refuses a `pdftotext` that is not poppler's, and finds `pdftocairo` and
  `pdfinfo` beside the one `PRESS_PDFTOTEXT` names.
- **just 1.55 or newer**, only to use `press.just`.

### On Windows

- `winget install Typst.Typst Git.Git oschwartz10612.Poppler` (and `Casey.Just` for
  `press.just`), and a Python 3 on `PATH` as `python` or `python3`.
- The tools run in Git's `sh`, in `C:\Program Files\Git\bin`. Git's default PATH choice adds
  only `Git\cmd`, which has no `sh`: add the `bin` directory to your user `PATH`.
- **Set `PRESS_PDFTOTEXT`, even though PowerShell finds poppler.** winget puts poppler's
  `Library/bin` on your user `PATH`, and `where pdftotext` in PowerShell finds poppler's. The
  tools run in Git's `sh`, though, which puts Git's own `/ucrt64/bin`, or `/mingw64/bin` before
  Git 2.56, ahead of everything on `PATH`, and Git bundles Xpdf's `pdftotext`. Inside `sh` that
  one wins, and the audit refuses it: builds say "not audited: pdftotext is not poppler's". No
  `PATH` order fixes this. Set `PRESS_PDFTOTEXT` in your user environment, with forward slashes,
  to `pdftotext.exe` in poppler's `Library/bin` (under
  `%LOCALAPPDATA%/Microsoft/WinGet/Packages/`). The audit finds `pdftocairo` and
  `pdfinfo` beside it. Git bundles no `pdffonts` or `pdftoppm`; `PRESS_PDFFONTS` and
  `PRESS_PDFTOPPM` pin those the same way if you want all three fixed.
- **Set them again after `winget upgrade` updates poppler.** The folder they name carries
  poppler's version, `poppler-25.07.0`, and winget keeps no link to poppler that survives an
  upgrade, so an upgrade leaves them naming a folder that is gone. Builds still succeed, now
  saying each document "is not audited: poppler's … pdftotext.exe is not found", and `check`
  refuses. Point the variables at the new version's `Library/bin`.

### In CI

A repository's CI installs typst with press's own tool, which holds press's pin of it: the
version press is built and audited with, checked against its digest. The pin is in press's
folder, so the repository keeps no copy to fall behind; moving to a press release moves its typst
with it. poppler comes from the runner's packages; GitHub's Ubuntu runners already have Python 3
and GNU grep. The audit runs as `check` there, which refuses without its tools rather than
skipping it. On GitHub Actions, for a repository that builds with npm:

```yaml
- run: sh third_party/press/tools/install-typst.sh "$RUNNER_TEMP/bin"
- run: echo "$RUNNER_TEMP/bin" >> "$GITHUB_PATH"
- run: sudo apt-get update && sudo apt-get install -y poppler-utils
- run: npm run press:check
```

`install-typst.sh` runs on Linux, x86_64 or aarch64, and refuses anywhere else; a workstation
installs typst from its own packages. Its download is said in the log, in lines that begin
`fetch:`, so a failed one shows which hop failed and the IDs GitHub gave it.

## Writing a document

**press sets nothing until something asks.** Importing it changes no page. **Its templates are
functions a document applies**: `#show: brief.with(title: [...], author: "...")` sets the page,
the type, the show rules and the title block from press's general-purpose default, and `letter` does
the same for a letter. A document uses one as it is. Or a repository keeps a template of its
own that applies press's with what all its documents share, `docs/_template.typ`:

```typst
#import "/third_party/press/lib.typ": *
#let house(title: none, body) = {
  show: brief.with(title: title, author: "Valley Clinic")
  set par(leading: 0.58em)
  body
}
```

and each document applies that, `#import "_template.typ": *` and
`#show: house.with(title: [Intake])`, so a fix to press's template still reaches every document;
`all` takes `_template.typ` for a part and does not build it. Or a repository copies press's
template and changes its copy. press prefers none of them. `new.sh` starts a document that applies
one, with placeholder text to replace. **The words a part prints are its `words`**, a dictionary
whose English defaults the part's signature shows in full:
`enclosures(..items, words: (singular: [Anexo], plural: [Anexos]))`. A document passes every key
the part prints, and a missing one is a compile error that names it. A template takes the title
block, header or footer it places, `brief.with(footer: footer(edition: none))`, and its pages'
numbering, `brief.with(numbering: "i")`, because a page rule written after its head would start a
new page.

**A document that lays out its own page** applies `base`: `new.sh docs/poster base` starts one.
`#show: base.with(title: [...], author: "...", preset: reading)` sets the page, names the document
once, sets the body type, and installs the show rules for code and links, from press's
defaults, and draws nothing. A set rule written after the show rule changes any of these for
that document — `#set par(leading: 0.58em)` wins over `base`'s own — so a repository with
spacing of its own writes only the lines that differ. `footer` is a page's footer,
`#set page(footer: footer(status: [draft]))`: the title and status, then the stamp and page,
so a page parted from the rest still says what it is and which edition.

**A page's number is set by its `numbering`**, typst's own, which `footer` and a letter's
`continued` print and which `brief` and `recipe` set to `"1 / 1"`, the page of the total.
`"1 of 1"` prints 5 of 82, and a pattern of one number prints it alone: `"i"` prints ii, and `"1"`
prints 5 with no total. A page with no numbering prints as `"1 / 1"` does. A total counts the pages
up to where the numbering starts again, so a manual's contents and its chapters each have their own:

```typ
#show: brief.with(title: [Operator manual], author: "Your Name", numbering: "i")
#outline()
#set page(numbering: "1 of 1")
#counter(page).update(1)
= Setting up
```

A function puts words around the number, before it or after. It is given the number and then the
total, and a contents list or a page reference, which print a page's number alone, give it the
number only. `letter`'s own is one, so its second page is headed Page 2 and a reference to it
prints 2: `(n, ..total) => if total.pos() == () [#n] else [Page #n]`. A letter in Hungarian takes
`numbering: (n, ..total) => if total.pos() == () [#n] else [#n. oldal]`, and
`(n, ..total) => [Page #numbering("1 of 1", n, ..total)]` prints Page 2 of 3.

**A page says which section it is in** with `running-head`, for a document long enough to be
opened anywhere. It prints the section's name at the top of the page, what it is given as `meta`
beside it, and a rule beneath:

```typ
#show: brief.with(title: [Operator manual], author: "Your Name",
  header: running-head(meta: [v1.4.0]))
```

A section is a level-1 heading, `= Safety`. A page is named for the section that starts at its top,
or else for the last to start before it, so a page one section ends on and another starts on is
named for the first. A heading counts as starting at the top within about a line of it: where a
rule of the document's own sets space above a heading, the page is named for the section before.
The page `brief` prints its title on has no running head, and `brief` widens `card`'s top margin to
hold one, which leaves about one line fewer on a page. A document that lays out its own page places
it as its header, on a page with room for it: `#set page(..reading, header: running-head())`.

Without `base`, a document sets these itself: its body font, `#set text(font: face-text, ...)`
(without it the body renders in typst's own Libertinus Serif, without a word); its name, with
`#set document(title: [...], author: "...")`, which a PDF viewer shows and a page prints from
`document.title`; and the show rules it needs, `raw` and `code` for commands, `link-note` for
links, and `#show math.equation: set text(font: face-math)` for equations.

**A longer document** is a directory: `new.sh` makes `docs/handbook/main.typ`, and chapters go
beside it, `#include`d from it. Give it the reading page, `brief.with(preset: reading)`, use typst's
headings and `#outline()`, number them with `#set heading(numbering: "1.1")` if its sections are
referred to, and import press in every chapter that uses its parts — `#include` does not carry
`main.typ`'s imports. **A4** is a preset with its paper changed, `(..card, paper: "a4")`, given to
`brief` as its `preset` or spread into `#set page(...)`: the preset margins are absolute, and the
audit measures them on any page size. **Landscape** is `(..card, flipped: true)`.

**A document built from data reads the data itself.** `json()`, `csv()`, `yaml()`, `toml()` and
`xml()` read a file, by a path from the document or from the root, into typst values, and a string
shown as a value, `#r.note` or a cell of a `sheet`, is set as text and never read as markup. So
nothing in the data needs escaping: `//`, a hyphen before a digit, a line that starts with `=` or
`-`, and every character typst's markup uses print as written. Quotes and apostrophes are the one
exception: every template curls them as markup's are, so the data and the prose beside it print
one form of each.

```typst
#import "/third_party/press/lib.typ": *
#show: brief.with(title: [Stock], author: "Sam Example")

#let items = json("stock.json")
#sheet((auto, auto, 1fr), ([Item], [Count], [Note]),
  ..items.map(r => (r.item, num(r.count), r.note)).flatten())

In all, #num(items.map(r => r.count).sum(default: 0)) items.
```

Counts, sums, filters, sorting and dates are typst's own: an array's `sum`, `filter` and
`sorted`, `calc` and `datetime`. A sum takes a default, `sum(default: 0)`, since data can have no
rows, a month with no entries, and `sum()` of none stops the build; `num()` groups a count by
thousands. Logic that typst does not suit stays in a script, which writes
what it works out as data, a JSON file the document reads, and never as markup: a script that
writes `.typ` must escape every value it writes, and an escape that misses one case prints that
value wrong, or drops the rest of its line. The build follows the data. typst lists every file a
document reads, so a changed data file builds the document again and moves its stamp, with no
script to run first, and an unchanged one leaves it cached.

**A letter** applies `letter`: `new.sh docs/to-landlord letter` starts one.
`#show: letter.with(title:, author:, contact:, date:)` **names the writer and the date once**, sets
the reading page and the letterhead, and heads page two onward with the writer, the date and the
page; the letter carries no build stamp, since its reader is outside. The body is the letter from
the recipient on, ending with `signature`, which keeps the closing, and the paragraph before it, on
the same page as lines for an ink signature and a date, or a typed sign-off with `signed: false`.
`re` keeps reference numbers together and `enclosures` lists what goes with the letter. To match a
résumé set in a `face` of its own, pass the letter the same one, and centre the letterhead under a
centred head (`centred: true`). A letter that composes its own page uses the same parts:
`letterhead`, `dateline` and `continued()`.

**A recipe** applies `recipe`: `new.sh recipes/black-beans recipe` starts a card.
`#show: recipe.with(title:, yield:, method:, time:, intro:)` sets the card page and a title block that
says what the cook is in for, `serves 8 · stovetop · about 40 min`, with a line under it saying
what the dish is. Page one is the whole cook: the ingredients in a `sheet`, the method in
`steps`, a costly step in `warn`. Whatever the card labels `<depth>` starts the
reference on a page of its own, under a line saying page one is the whole job, and a step points
there with typst's page reference, as in a brief. `writein()` leaves lines for what the cook
changed.

**A résumé** applies `resume`: `new.sh docs/resume resume` starts one.
`#show: resume.with(title:, author:, headline:, contact:)` sets one column to a page, `plain`, with
no footer, under a head of the writer's name, the headline and the contact line. A section is a
heading, `= Experience`, and a role is `entry(role, org, dates)`: one paragraph, the dates after
the organisation, so a parser reads the role, the organisation and the dates in that order however
it reads the page, and dates that do not fit on the line go whole to the next; `flush: true` sets
them at the right instead. `size:` sets the body, `sz.body` by default, and the headline and the
contact line follow it. `heading-size:` sets the headings, 1.1 times `size` where it is auto, in
`heading-weight:`, 700, with `heading-tracking:`, 0.5pt, between their letters; `name-size:` and
`name-weight:` set the name, `sz.title` and 700: `#show: resume.with(..., heading-size: 14pt)`.
`face:` and `centred:` match a letter's. A heading's gaps are set rules after the show rule:
`#show heading: set block(above: 8pt)`.

### brief's conventions

`brief` and its starter, `template/brief.typ`, are written to six conventions for a document
someone acts on. They are brief's, not press's: the letter, recipe and résumé starters state
their own, and a document of any other kind composes its pages as suits it.

1. **Meat first.** Whatever the reader must act on goes at the top.
2. **One idea per unit, opened by a bold lead.** The lead is the highlight, pre-made.
3. **Units are self-contained.** Sections get read out of order and returned to weeks later.
4. **A heading says what its section is for** — act on this, how it works, reference — so
   skipping is deliberate.
5. **Colour is state, never decoration, and it gets a legend.**
6. **No length cap.** If a unit needs depth, give it depth or push it to a second layer — never
   delete it to fit a layout. If it does not fit, *the layout* changes.

From 1 and 6: **the act layer comes first, the depth layer after it.** The document labels
whatever opens the depth layer `<depth>`, typst's own label, and brief starts it on a page of its
own under an italic line saying nothing past it is needed to act. A pointer into it is typst's
own page reference, `#ref(<label>, form: "page")`, which prints "page 2" and links there. The
split is by role, not page number.

### Vocabulary

Tone is a string: `"note"` (slate) · `"ok"` (green) · `"warn"` (amber) · `"bad"` (red).
`tones` maps each to its colour and tint, for a part a document draws itself: `tones.at("ok")`
is `(ok, ok-tint)`. With press's own calibration each colour is at least 4.5:1 on its tint, so a
label set in it on the tint reads, as a chip's and a callout's do.

`shapes` maps each to the shape a part draws before a state, so the state reads without its
colour: `(note: none, ok: "square", warn: "triangle", bad: "octagon")`. Each means to a reader of
safety signs what its state means. The EU's signs at work, Directive 92/58/EEC, give the green sign
for "No danger" a square, a warning a triangle, and red "Stop, shutdown"; on a US road the octagon
is STOP and nothing else, in the MUTCD's 11th edition, Section 2A.05. There a circle is a
prohibition or an order, and a diamond a hazardous chemical's pictogram, so no state draws either
unless a document gives it, and note, no state at all, draws none. Every template takes `shapes`:
`#show: brief.with(shapes: (ok: "circle"))` draws a circle for ok wherever the document shows it,
its chips, units, callouts and sections' headings, and every other state keeps press's. A part's
own `shape` changes its own alone.

A hazard's level is not a state, so it has a part of its own. `safety-message("warning")[Unplug the
saw before you change its blade.]` sets the message under its signal word, in the panel ANSI
Z535.4-2011 gives the word, so a reader who knows it from a label on a machine reads the same thing
here:

| signal | what it means | its panel |
|---|---|---|
| `"danger"` | a hazard that will kill or seriously injure if it is not avoided | white on red, after the safety alert symbol |
| `"warning"` | one that could kill or seriously injure | black on orange, after the symbol |
| `"caution"` | one that could injure less than seriously | black on yellow, after the symbol |
| `"notice"` | what matters and is no hazard to a person, damage to a thing among it | white italic on blue, with no symbol |

Printed in grey, the word and the symbol carry the level. The part sets the panel as the standard
does; which word a hazard takes, and what its message says, are the document's to get right. The
same words in another language are its `words`, every one given: `safety-message.with(words:
(danger: [Gefahr], warning: [Warnung], caution: [Vorsicht], notice: [Hinweis]))`.

The parts that take any number of items, `letterhead`, `re`, `enclosures`, `units`, `sheet`,
`steps`, `flow`, `banner`, `src` and `sources`, take them by position. An argument given by name
that a part does not take stops the build, naming it, as typst stops for any function:
`letterhead(contact: […])` is refused, where `letterhead([…])` prints the contact line.

A part takes each value it draws with as an argument, press's own its default, so a document draws
one otherwise without copying it: `callout.with(stroke: (start: 2pt))`, or `colophon.with(style:
"normal")`. Each is named for the typst parameter it sets, `fill`, `stroke`, `inset`, `radius`,
`size`, `weight`, `tracking` or `style`, and `color` for the part's accent. `gap` is the space
between its pieces, `part-gap`, which typst sets as a paragraph's spacing or a block's, and
`gutter` the space between its two sides, `sides-gap`, as a sheet's `gutter` is between its
columns. Where a part draws several pieces, the piece's name goes first, `label-size` or
`meta-fill`, as typst's own `body-indent` does. In a part drawn as a box, `fill` is the box's,
and its text's colour is a piece's, `body-fill`; in a part that is only text, `colophon`, `src`,
`footer`, `link-note` or `heading-label`, `fill` is the text's, as in `text(fill:)`. `auto`
follows the part's tone or its `color`: a callout's `fill: auto` is its tone's tint. A stroke takes
any form typst takes, a dictionary of sides among them, `(start: 2pt + red)`, which draws none on a
side it leaves out, and one given a width alone is drawn in the colour the part draws that line in.
Given `none`, as in `title-block.with(rule-stroke: none)`, a part draws no line.
One of press's colours given is drawn as the calibration sets it, and a line no thinner than its
floor; a colour of the document's own is drawn as given. On a fill of the document's own, a part
sets press's inks and highlighted code at 4.5:1 or more on it, as on press's tints; on a fill so
dark that black reads under 4.5:1 on it, navy among them, the colour of the text on it is the
document's.

A part and a template follow the direction the document's language is read in, or the one
`#set text(dir: rtl)` gives. In Hebrew, `lang: "he"`, a document's title stands at the right margin
and its `meta` at the left, a callout's edge is on the right and `flow()`'s arrows point left. A
stroke or an inset a part takes by its sides names two of them for the line: `start` is where the
language starts its lines, and `end` where it ends them, so `callout.with(stroke: (start: 2pt))`
draws its edge on the left in English and on the right in Hebrew. `left` and `right` are the
paper's in either, and typst's other names, `x`, `y`, `top`, `bottom` and `rest`, are taken as
well. `start` and `end` are for press's parts: typst's own `block` and `box` do not take them.

| Call | For |
|---|---|
| `base(title:, author:, face: face-text, size: sz.body, preset: card, calibration: calibration, shapes: shapes, lang: auto)` | Template: the page, the document's name, the type and the show rules, with nothing drawn, for a document that lays out its own page. `#show: base.with(...)`. Every template takes `face`, which sets all the document prints but its code and equations, and `size`, its body's and that of each part set at the body's size, `callout` among them: a label, a table, a unit and a page's head and foot keep sizes of their own. Every template takes `calibration`, a printer's numbers, which set its margins, inks, tints and rules: *Printing* says how. Every template takes `shapes`, the shape each state draws, as *Vocabulary* gives them: `shapes: (ok: "circle")` changes ok's for the whole document, every other state keeping press's. Every template takes `lang` too, the document's language, `lang: "es"` for Spanish, which sets its words and its PDF's language alike, the language screen readers and translation software go by. Left out, the language is the document's own, English unless it sets another at its start, `#set text(lang: …)` before the show rule, as typst's accessibility guide gives it; set under the show rule, it reaches the words but not always the PDF's language, which typst takes from the first content it meets. |
| `brief(title:, author:, meta:, legend: none, title-block: title-block, header: none, footer: footer(), numbering: "1 / 1", face: face-text, size: sz.body, preset: card, calibration: calibration, shapes: shapes, lang: auto, caps: true, depth: [...], gap: part-gap, gutter: sides-gap)` | Template: the general-purpose document's page, type, show rules, title block and footer. `title-block` is the title block, which brief calls with `meta`: `title-block: title-block.with(color: steel)` draws it with any of `title-block`'s arguments, and `none` leaves it out. `numbering` is its pages', which `footer` prints. `header` is the head of its pages, typst's own: `running-head(…)` prints on each its title is not on. A section is a heading: `=` draws a band, `heading-band`, and `==` a labelled hairline, `heading-label`, slate unless `section(color:)` says otherwise; a rule of the document's own draws either otherwise, `#show heading.where(level: 1): heading-band.with(fill: navy)`, and under `caps: false` passes `caps: false` too. Whatever the document labels `<depth>` starts its depth layer on a page of its own under `depth`, a line saying nothing past it is needed; none prints no line. `legend`, the note and then the chips for the states its pages carry, prints under the title block and says what its colours mean, its note kept apart from its chips by `gutter` however long: `legend: ([Colour is state.], chip([DONE], "ok"))`. `gap` is the gap between the title block and the legend. `#show: brief.with(...)`. |
| `letter(title:, author:, contact:, date:, face: face-text, centred: false, size: sz.body, letterhead: letterhead, header: continued(), footer: none, numbering: (n, ..total) => if total.pos() == () [#n] else [Page #n], preset: reading, calibration: calibration, shapes: shapes, lang: auto)` | Template: a letter's page, letterhead and date, and the page-two header, which prints each page's number as `numbering` sets it. `letterhead: letterhead.with(rule-stroke: 2pt)` draws the letterhead otherwise, and none leaves it out, for paper that has one printed. `preset` is the page: `preset: (..reading, paper: "a4")` sets it on A4. It has room for a header of one line, 0.5in or more from the paper's edge: `card`'s top margin, 0.55in, is 0.8in in a letter that has one. A header of the document's own with more lines needs a larger top margin. Code is set as brief sets it, in press's mono face. `#show: letter.with(...)`. |
| `resume(title:, author:, headline:, contact:, face: face-text, centred: false, size: sz.body, accent: slate, caps: true, heading-size: auto, heading-weight: 700, heading-tracking: 0.5pt, rule-stroke: 0.5pt, name-size: sz.title, name-weight: 700, headline-size: auto, contact-size: auto, contact-fill: ink-soft, dot-fill: ink-faint, preset: plain, calibration: calibration, shapes: shapes, lang: auto)` | Template: a résumé's page, type and head, and its headings as ruled sections. Code is set as brief sets it, in press's mono face. `#show: resume.with(...)`. |
| `recipe(title:, author:, yield:, method:, time:, intro:, title-block: title-block, footer: footer(), numbering: "1 / 1", face: face-text, size: sz.body, preset: card, calibration: calibration, shapes: shapes, lang: auto, caps: true, depth: [...], gap: part-gap)` | Template: a recipe card's page and title block, its yield, method and time beside the dish, and its headings as brief draws them, with `heading-band` and `heading-label`. `title-block` is the title block, which recipe calls with the yield, method and time as its `meta`: `title-block.with(…)` draws it otherwise, and `none` leaves it out. `numbering` is its pages', which `footer` prints. Whatever the card labels `<depth>` starts its reference on a page of its own under `depth`. `gap` is the gap between the title block and `intro`. Code is set as brief sets it, in press's mono face. `#show: recipe.with(...)`. |
| `unit(label, tone, lead, body, caps:, breakable: auto, shape: auto, fill: paper-tint, stroke: (start: 2.5pt), inset: (x: 8pt, y: 6.5pt), size: sz.fine, label-weight: 700, label-tracking: 1.2pt, color: auto, lead-weight: 700, gap: part-gap)` | The workhorse. One idea: label, bold lead, body. Its tone's shape goes before its label, as a chip's does, so its state reads on a grey printout; `shape` takes another, or none. Kept whole or broken as `code`'s block is, and where it breaks, its label and lead stay on the page with the first lines of its body. |
| `units(..items, pack: "stacks", across: 2, gutter: 9pt, spacing: 6pt)` | A group of units, in `across` columns: more on a wide page, `across: 3` for a wall sheet on A3 landscape, and `across: 1` for one the page's width. `"stacks"`: the units in the order given, down each column and then the next, split where the tallest column's measured height is the shortest it can be and the columns come out most nearly level, an earlier one the longer where two splits are as level; a group that runs past its page fills each page's columns in turn, as `sheet(across:)` does, its last page split as a group that fits is, and keeps each unit whole where it fits in a column, but for the first where a title right above the group, a `unit`'s or an `item`'s, leaves it no room on any page. A unit's footnotes go on its own page: a page of a group with footnotes takes the most units that fit its columns above all of theirs, and is split as the last one is. `"grid"`: rows of that many, aligned, when the pairing means something, each kept whole where it fits on a page; in one that is taller, every unit breaks from where the row starts. |
| `title-block(meta: none, color: slate, face: auto, size: sz.title, weight: 700, fill: ink, meta-size: sz.fine, meta-fill: ink-soft, rule-stroke: 2pt, gap: part-gap, gutter: sides-gap)` | A document's title block: its title, the one the document names itself with, where the line starts, `meta` where it ends, and a rule beneath, clear of the title's descenders. The title is in the face of the text around it, or in `face`. A title that fits on one line keeps it, and `meta` wraps beside it. Beside a title too long for one line, `meta` keeps its one line where it fits in half the line, and else the two share the line in halves. |
| `running-head(meta: none, color: slate, size: sz.fine, weight: 700, fill: ink-soft, meta-size: sz.fine, meta-fill: ink-soft, rule-stroke: 0.5pt, gap: 2pt, gutter: sides-gap)` | A page's head: the name of the section the page opens in, a level-1 heading, where the line starts, `meta` where it ends, and a rule beneath. `brief.with(header: running-head(…))`, or `#set page(header: running-head(…))` on a page with room for it. It is left out of a page `title-block` prints on; before the first section it prints `meta` alone, or nothing. |
| `eyebrow(body, color:, caps:, size: sz.fine, weight: 700, tracking: 1.2pt)` | Small tracked-out uppercase label. |
| `section(body, color: slate)` | A section whose headings show its state: inside it, `heading-band` and `heading-label`, a template's `=` band and `==` label, take `color`, any colour, where their `fill` is auto, and every other heading stays slate, and where it is ok, warn or bad they draw that state's shape too. Wrap one heading, `#section(color: bad)[= Red-flag signs]`, or the whole section; a label on the heading stays, `<depth>` among them. `#show: section.with(color: steel)` colours a whole document's. |
| `heading-band(it, fill: auto, body-fill: white, inset: (x: 8pt, y: 4.5pt), radius: 1pt, size: sz.fine, weight: 700, tracking: 1.2pt, caps: true)` | Show rule for a heading, drawn as a band: its text on `fill`, `section(color:)`'s colour where it is auto and slate outside one, in `body-fill`, with the section's shape where its colour is a state's and its number where the document numbers its headings. brief and recipe draw `=` with it; a rule of the document's own draws it otherwise: `#show heading.where(level: 1): heading-band.with(fill: navy)`. `body-fill`, white, is not one of press's inks, which a part sets at 4.5:1 or more on a fill of the document's own, so a pale `fill` takes a dark `body-fill`: `heading-band.with(fill: slate-tint, body-fill: ink)`. |
| `heading-label(it, fill: auto, size: sz.fine, weight: 700, tracking: 1.2pt, rule-stroke: 0.7pt + rule-hair, caps: true)` | Show rule for a heading, drawn as a label over a hairline: its text as `eyebrow` sets it, in `fill`, `section(color:)`'s colour where it is auto and slate outside one, with the section's shape where that colour is a state's and its number where the document numbers its headings, over `rule-stroke`. brief and recipe draw `==` with it; a rule of the document's own draws it otherwise: `#show heading.where(level: 2): heading-label.with(fill: ink)`. The label is kept with its hairline across a page break. |
| `chip(label, tone, boxed: true, shape: auto, fill: auto, stroke: auto, inset: (x: 4pt, y: 2pt), radius: 1pt, size: auto, weight: 700, color: auto)` | A state, shown by its tone's colour and a shape drawn before its label, so it reads on a grey printout too: the template's `shapes`, press's a square for ok, a triangle for warn, an octagon for bad and none for note. Boxed, a pill for a legend; `boxed: false`, the shape and the label alone, bold in the tone's colour at the text's own size, for a value in a table whose every cell has a state: `chip([4], "ok", boxed: false)`. `shape` takes `"circle"`, `"triangle"`, `"square"`, `"diamond"` or `"octagon"`, or none. |
| `callout(body, tone: "note", label: none, size: 1em, shape: auto, caps: true, fill: auto, stroke: (start: 3pt), inset: (x: 10pt, y: 8pt), label-size: sz.fine, label-weight: 700, label-tracking: 1.2pt, color: auto, gap: part-gap)` | Aside that must not be missed. Its tone's shape goes before its label, or before its body where it has none; `shape` takes another, or none. |
| `safety-message(signal, body, symbol: auto, caps: true, size: 1em, color: auto, fill: white, stroke: 1pt, inset: (x: 8pt, y: 7pt), label-fill: auto, label-size: 1.5em, label-weight: 700, label-style: auto, label-tracking: 0.6pt, label-inset: (x: 8pt, y: 5pt), breakable: auto, words: (danger: [Danger], warning: [Warning], caution: [Caution], notice: [Notice]))` | What a hazard can do and how to avoid it, under its signal word: `signal` is `"danger"`, `"warning"`, `"caution"` or `"notice"`, as *Vocabulary* gives them. `color` is the word's panel and the border; the word is `label-size`, 1.5 times the message's. `symbol` is the safety alert symbol before every word but notice's, `none`, or content of the document's own. Kept whole or broken as `code`'s block is, its word never parted from its message. |
| `panel(body, label: none, color: slate, caps: true, fill: none, stroke: 0.6pt + rule-mid, inset: 10pt, radius: 1pt, label-size: sz.fine, label-weight: 700, label-tracking: 1.2pt, gap: part-gap)` | Boxed block, no tone semantics. |
| `banner(..body, height: auto, fill: slate, body-fill: white, inset: 14pt, align: horizon, below: 1.5em)` | A band of colour that opens a page, a cover's or a chapter's: `banner(height: 2.5in)[#text(size: sz.hero, weight: 700)[Operator manual]]`. Its colour runs to the paper's edge as the printer allows: through the bleed on a page that has one, and to the band the printer cannot print, the calibration's `edges`, on a page that has none. Its words stand in the text column, in the same place either way. `height` is the band's, from the paper's edge, taller where its words need it; `inset` the space between the words and the band's foot, and `align` where they stand in it. With no words it is a strip of colour, which `#place(top, banner(height: 0.3in))` draws in the top margin and moves nothing. Lower on a page it is a band from side to side. It is drawn over the page's header, so a page it opens is given none, `header: none`, nor a title block above it, `title-block: none`; over two columns, `#place(top, scope: "parent", float: true, banner(…))`. |
| `code(body, breakable: auto, fill: paper-tint, stroke: 0.6pt + rule-mid, inset: (x: 7pt, y: 6pt), radius: 1.5pt)` | Code-block treatment; the document installs it as a show rule, and under a template, which installs it, a rule of the document's own draws it otherwise: `#show raw.where(block: true): code.with(fill: none)`. A line too long for its block wraps, and the audit fails on it. A block is kept whole where it fits on a page with its footnotes, and one that does not fit starts the next; a block taller than a page with them, or than what a table round it leaves of one between the header and the footer it repeats, breaks across pages. So does one that comes first under the title of an `item`, a `unit` or another such part, where no page has room for it and the title. `breakable: true` lets it break at any page turn, and `false` keeps it whole, so that one taller than a page runs off its foot. |
| `link-note(it, fill: slate, stroke: 0.5pt, offset: 1.6pt, note: true)` | Show rule for links: coloured and underlined, address footnoted for paper; in a page's header or footer, which typst sets no footnote from, the address in parentheses after the text. `stroke` is the underline, in the link's colour unless it names its own, and `none` draws none; `offset` is its distance below the text; `note: false` prints the link alone. Under a template, which installs it, a rule of the document's own draws links otherwise: `#show link: link-note.with(note: false)`. |
| `item(n, title, body, color: slate, size: 1em, breakable: auto, weight: 700, body-indent: 5pt, below: 6pt, gap: part-gap)` | One numbered entry: its number, its title and its body. Kept whole or broken as `code`'s block is, and where it breaks, its title stays on the page with the first lines of its body. For a run of steps, `steps`. |
| `steps(..steps, color: slate, size: 1em, start: 1, breakable: auto, weight: 700, body-indent: 5pt + 0.25em, spacing: 0.8em + 6pt, gap: part-gap)` | Numbered steps, as one list: each `(title, body)`, or `(title, body, color)` for a step in a colour of its own, `warn` for the step a mistake ruins. Each step's number is beside its title and its body under the title. They are typst's numbered list, so a tagged PDF marks them as one and a screen reader moves from step to step. Each is kept whole or broken as `item`'s is. |
| `sheet(cols, head, ..rows, size:, blank: 0, across: 1, gutter: 9pt, breakable: auto, stroke: none, blank-stroke: 0.4pt + rule-hair, inset: (x: 5pt, y: 4pt), head-fill: slate-tint, stripe-fill: paper-tint, head-weight: 700, blank-height: 8mm, gap: part-gap)` | A table of any number of columns: zebra rows, and a header that repeats across pages. Its cells are set at `size`, code included. The head is set in `head-weight` on `head-fill`, and every other row after it on `stripe-fill`, `none` for no stripes. A table that is read draws no rule round its cells, since its head's fill and its stripes mark its rows, and a blank row draws one round each, a guide for the pen: `stroke` rules the cells given and `blank-stroke` the blank ones, each on the sides it names, `none` for no rules, and a width alone draws in `rule-hair`: `stroke: (bottom: 0.4pt)` is a hairline under each row. A sheet filled in by hand in the cells it is given rules them too: `#sheet(..., stroke: 0.4pt)`. `inset` is a cell's padding, a length or a dictionary of sides, a side it leaves out keeping press's. A row is kept whole where it fits on a page, and one that does not fit starts the next; a row taller than a page splits, or than what a table round the sheet leaves of one between the header and the footer it repeats. `breakable: true` lets every row split, and `false` keeps every one whole. A row's footnotes stay on its page, where the page's notes are the sheet's own to place: not in `columns()`, beside something else with notes, in a unit that breaks in a group of `units`, in a sheet aligned to a page's middle or foot, in a table's cell inside a block of your own padded unevenly above and below, in one with a row that splits, or under `breakable: true`. `blank` adds empty rows, each `blank-height` tall, room to write in. `across: 2` sets a long, narrow sheet in two columns, `gutter` apart, read down each column and then the next, with the header atop every column; where it ends, its last rows are shared between the columns by height, so the columns end level. A cell given as typst's `table.cell` keeps its span and its other fields, and a `table.hline`, `table.vline` or `table.footer` is drawn as in typst's `table`: a totals row is a footer. The sheet places its cells in the order given, so a cell takes no `x` or `y`, and rows a span ties together are kept together, as one row is. Under `across`, the footer closes the last column, and a line takes no `y`. |
| `writein(n, label: none, pitch: 8mm, label-size: sz.micro, label-fill: ink-soft, stroke: 0.5pt + ink)` | Lines to write on by hand, each after its label: `writein(3, label: [date])`. Print only; typst writes no PDF form fields. |
| `checkbox(checked: false, size: 4mm, stroke: 0.6pt + ink, radius: 1pt)` | A box to tick by hand, 4mm square in any text it sits in, the box the Australian Bureau of Statistics' forms standard gives a closed question: a smaller box is hard to tick, and people write in a larger one. It goes inline, in a `sheet()` cell, or as a list's marker, `#set list(marker: checkbox(), body-indent: 0.6em)`, for a checklist. It is centred on the lowercase beside it, and on the text of a sheet's next cell too: a box taller than its line rises past the line's top, as far as the descenders of the line above, and the line grows by the rest. `checked: true` marks it with an X. The audit does not count an empty box. |
| `signature(name: auto, closing: none, signed: true, dated: true, width: 2.6in, height: 0.55in, stroke: 0.5pt + ink, caption-gap: 5pt, date-width: 1.4in, date-height: 8mm, gutter: 0.4in, gap: part-gap, words: (date: [Date]))` | Where a document is signed: the closing, kept on its page with the paragraph before it, whole, under each of press's templates, then lines for an ink signature over the signer's name and a hand-written date, or with `signed: false` a typed sign-off. `name` is the document's author unless given; a document several people sign calls it once for each. `width` is the ink line, and a relative width is of the room it has: `width: 100%` fills a grid's cell. `dated: "below"` puts the date line under the name instead of beside it, so two signers fit side by side: a two-column grid of `signature(width: 100%, dated: "below")`. |
| `flow(..steps, stroke: 0.6pt + rule-mid, inset: (x: 9pt, y: 6pt), radius: 1pt, size: 1em, arrow-fill: ink-faint)` | A sequence of stages, an arrow from each on to the next, in the direction the language is read. |
| `decision(n, q, note, color: bad, breakable: auto, size: sz.fine, weight: 700, number-fill: white, badge-inset: (x: 4.5pt, y: 3pt), badge-radius: 50%, note-fill: ink-soft, below: 5.5pt, gutter: 6pt, gap: part-gap)` | Open question needing an answer, under its number in a filled badge. A badge given a light `color` takes a dark `number-fill`. Kept whole or broken as `item`'s is, its question staying with its note. |
| `colophon(body, size: sz.micro, fill: ink-faint, style: "italic", rule-stroke: 0.5pt + rule-hair, gap: part-gap)` | The note at a document's end about the document itself: where its facts came from and when they were read, what it was made from, how it is kept. Its hairline stays with its words across a page break. |
| `addendum(date, body, label: [Later], color: ink-faint, caps: true, stroke: (start: 0.6pt), inset: (start: 0.8em), label-weight: 700, label-tracking: 1.2pt, body-fill: ink-soft, gap: part-gap)` | A note set under an entry later, beside what it amends rather than over it: a revisit, a retelling, a correction. `color` draws its edge and label. Its label and date stay with its body across a page break, and its label is no larger than the text around it, as in a sheet's cell. |
| `src(..keys, size: sz.micro, fill: ink-faint)` | Sources cited by number, in the text: `src("wells", "survey")` prints `[1, 3]`, small and faint, the numbers `sources()` gives those keys. A key no `sources()` gives stops the build. |
| `sources(..entries, label: none, color: slate, caps: true, label-size: sz.fine, label-weight: 700, label-tracking: 1.2pt, gap: part-gap, size: sz.micro, across: 2, gutter: 10pt)` | The numbered list of the sources a document cites, where they close it: each `(key, title, address)` is numbered in the order given and printed on a line, its address as `link-note` prints one, without `https://` or a trailing slash, and its link whole. A second list's numbers go on from the first's, so a marker's number is the one its source prints with. An address of `none` prints the title alone, and a key given twice, in one list or in two, stops the build. `label` heads the list, `label: [Sources]`, set as a panel's label is, `gap` above the list, and stays on the page with the list's first line; `caps: false` keeps its case. |
| `unsourced(body, kind: "open", color: auto, weight: auto, style: auto, words: (estimate: [estimate]))` | A value the document prints without having read it from a source, marked by its kind. `"open"`: what only the owner can supply, left to fill in, in red and bold; the audit says how many remain. `"missing"`: what no one will supply, `#unsourced(kind: "missing")[not recorded]`, in faint italic where a blank would read as none; the audit does not count it. `"estimate"`: a figure printed but guessed, `#unsourced(kind: "estimate")[\$18.00]`, followed by the word estimate, in amber and bold; the audit says how many. The audit fails for none of them, and counts an item once, however many times it prints: in a contents list, in a table's head on each of its pages, or in every page's header. An item printed in two places in the text counts twice, as two items in the same words do. `color`, `weight` and `style` change the kind's look; `#let est = unsourced.with(kind: "estimate")` names a kind used often. A template's `author` takes a name so marked, `author: unsourced[Your name]`: the PDF's author is its words, and it is counted once, however many places print it. |
| `num(n, words: (thousands: [,], decimal: [.]))` | A number with its whole part grouped by thousands, from four digits, so a count or an amount read from data is not misread at a glance: `num(3465)` prints 3,465, and `num(decimal("1234567.50"))` 1,234,567.50. Its decimals are the digits typst prints and its sign is typst's minus, left to right in every language. It takes an int, a float or a decimal, so a figure read as text is converted first, `num(int(row.cows))`. A sum of money is a decimal, `num(decimal(row.amount))`: typst prints a float in its shortest form, so 12480.50 read as a float prints 12,480.5, and a sum of floats can print 0.30000000000000004. In TOML or JSON, where a number with cents is a float, write the sum as a string. A figure is kept whole, so a line never breaks inside it. Both marks are its words: `words: (thousands: [.], decimal: [,])` prints 1.234.567,50, and `#let num = num.with(words: (thousands: [.], decimal: [,]))`, after the import, sets them for every figure after it. One mark for both stops the build, as 1.234.567.50 can be read as another number. `(thousands: [#sym.space.thin], decimal: [.])` groups with a thin space, as NIST SP 811 groups digits. |
| `updated(words: (updated: [updated], unstamped: [...]))` | When the content last changed, as the stamp records it, written left to right in every language. For the footer. |
| `footer(status: none, edition: updated(), size: sz.micro, fill: ink-faint, gutter: sides-gap)` | A page's footer: the title and status where the line starts, `updated()` and the page's number where it ends, kept apart from them however long the title. The number is set as the page's `numbering` sets it, `"1 / 1"` for the page of the total, and the total is of the pages up to where the numbering starts again. `#set page(footer: footer())`, or a template's `footer: footer(status: [draft])`. A title marked with `unsourced()` is counted once, though every page prints it, and a template counts it where nothing prints it, as a letter's; a head of the document's own that prints the title does it with typst's `title()`, so it is counted there. A status marked with `unsourced()` is counted once too. |
| `press-version` | The version of press a document was built with. Never typed by hand. |
| `scan(body)` | Marks content the document did not set, a scanned or embedded page, for the audit to leave out; what is set over it is still audited. |
| `form(blank, probe: none, body)` | One page of a flat PDF form, filled in: the page is the blank's own, its size and edge to edge, with none of the document's header, footer, background or foreground, and the blank a `scan()` under the answers. `#form(image("application.pdf", page: 2))[...]`; the document makes the image, so the path is its own. `probe: 18pt` draws a measuring grid over the page, a line every 18pt, every fourth one heavier, and where two heavy lines cross, that point's x and y in points, for reading where each blank is; the audit fails while it is on. |
| `tick(x, y, weight: 700)` | A box marked with an X, centred on the point given. |
| `letterhead(..contact, face: auto, size: sz.head, weight: 700, fill: ink, contact-size: sz.small, contact-fill: ink-soft, dot-fill: ink-faint, rule-stroke: 0.75pt, gap: 7pt, below: 22pt)` | A letter's head: the writer (the document's author), a contact line, a rule, in the face of the text around it where `face` is `auto`. A link that shows its own address needs no footnote. |
| `dateline(date)` | A letter's date, written once where it prints; `continued` reads it, each page taking the last one printed on it or before it, so a document of several letters dates each page by its own. |
| `re(..refs, label-weight: 700, separator: [; ], above: 1.2em, below: 1.2em, words: (re: [Re:]))` | A letter's subject line; each reference stays whole and copyable, `separator` between two. |
| `enclosures(..items, label-weight: 700, inset: (start: 1.2em, top: 2pt), above: 2em, words: (singular: [Enclosure], plural: [Enclosures]))` | What goes with a letter, one item to a line. |
| `continued(size: sz.fine, fill: ink-soft, gutter: sides-gap)` | A header for page two onward of a letter: writer, date, page, each kept apart from the next however long the writer's name. The date is at the centre, or beside the page where the name is too long to share the line with it there. `set page(..reading, header: continued())`; `card`'s top margin has no room for it, which `letter` makes. In a document of several letters, each letter's first page, the one its `letterhead` is on, is left to it, and its pages are numbered from there, to the page before the next. The number is set as the page's `numbering` sets it, `"1 / 1"` where it has none. A page given a numbering takes `footer: none` with it, or a footer of its own, as typst prints the number at its foot otherwise. |
| `entry(role, org, dates, stacked: false, flush: false, weight: 700, dates-fill: ink-soft, above: 1em, gap: part-gap)` | A résumé's role: role, organisation and dates in one paragraph and in that order on the line, the dates after the organisation and kept whole, so a parser reads them in order however it reads a page; `stacked` puts the organisation and its dates on a line of their own. `flush: true` sets the dates at the end of the line instead, which a parser that groups a page's text by where it stands reads after every role. It stays with what follows, so no page ends on a role. |

**Tokens.** Colours `ink`, `ink-soft`, `ink-faint`, `rule-hair`, `rule-mid`, `paper-tint`, `slate`,
`slate-tint`, `steel`, `ok`/`warn`/`bad` each with a `-tint`, and a safety message's `safety-red`,
`safety-orange`, `safety-yellow` and `safety-blue`, ANSI Z535.1's as near as a screen shows them.
Faces `face-text` (Noto Sans), `face-mono` (Noto Sans Mono) and `face-math` (Noto Sans Math) — use
these, never the names of press's fonts as strings; a face the repository brings goes by its
family's name. Sizes `sz.micro` 8.6 · `fine` 9.4 · `small` 10.2 · `body` 11 · `lead` 12.5 · `head`
14.5 · `title` 21 · `hero` 28. Gaps `part-gap`, 0.55em, between a part's pieces, and `sides-gap`,
9pt, between the two sides of a title block, a page's head or foot, or a legend: a document's own
part sets its pieces apart as press's do, with `set par(spacing: part-gap)`. Page presets `card`, as
many lines as a page with a footer holds, `reading`, wide margins for a document read at length, and
`plain`, a page with no header and no footer, its text half an inch from the paper's head and foot
(`brief.with(preset: plain, footer: none)`), each with a line of about 88 characters at `sz.body`,
spread with `#set page(..card)`, and `calibration`, the printer's numbers they are set for, which
every template takes by default; `print-shop`, a shop's, whose pages bleed; `printer()` gives each
printer press records, and `calibrated(calibration)` hands back every preset set for a printer's
own. When the vocabulary does not fit, build it in the document.

### Traps

- **Fonts fail in three ways, and only one warns.** A missing *family* warns and still ships,
  and the audit fails it; a missing *glyph* is drawn from typst's own fonts silently, or printed
  as an empty box, and only the audit catches it; a missing *weight or style* substitutes the
  nearest face press has silently, and nothing catches it: italic code prints upright, since
  Noto Sans Mono has no italic.
  **Read [`FONTS.md`](FONTS.md) before using any symbol, weight or style.**
- **Some symbols are in no vendored face.** Noto's faces draw `✓ ✗ ▸ ⚠ ☐ ⛔ 📋` and many more,
  but `⚓ ♻ ⚙` render from typst's DejaVuSansMono and `⎋` from its NewCMMath, and **a character
  no face draws, such as `🔧` or `漢`, prints as an empty box**. Build a probe and audit it. A face
  that draws one can go in the repository's own fonts.
- **`unit`, `callout`, `panel`, `safety-message`, `addendum`, `eyebrow`, and brief's, recipe's and
  résumé's headings uppercase their labels.** "pH" becomes "PH", "µS" becomes "ΜS" (a capital Mu). Pass
  `caps: false` to the part, or to the template for its headings, whenever case means something. A
  heading's number keeps its case, `1.a`, as the contents and a reference print it.
- **A link in a heading is footnoted twice once there is an outline.** The contents repeat the
  heading and its footnote. Keep links out of headings.
- **A footnote can print on another page than its number.** typst sets a page's notes before it
  knows what still fits above them. So at a page's foot a paragraph, a list, a row of typst's own
  `table`, or words further down a `callout`, a `panel` or a `unit` taller than its page can start
  the next page and leave its note behind, or stay and send its note on. An edit anywhere above can
  bring it about, and the audit fails on it: start what holds the number on the next page, with a
  `pagebreak()` before it, or move it to where its note fits below it. The parts press keeps whole
  keep all of their notes with them, and a heading right before them, each of `steps` and a group of
  `units` too, alone, inside a part that breaks, or in a cell under a header or over a footer that
  its `grid` or `table` repeats on each page. Over such a footer, one can break at the foot of a
  page though the next has room for it. A group can still leave a note behind in a later row of a
  table, under a header that holds a footnote itself, or in a block given a height taller than its
  page. A `callout`, a `panel` and an `addendum` that a page holds with their notes keep them as
  well: where their own page, or column, has no room for both, they start the next, and a heading
  right before them goes along. Right under a heading, or first in a list's item, any of these parts
  can still leave notes on another page where a page would not hold it with its notes twice, and a
  `callout`, a `panel` or an `addendum` in a table's cell can too; and any can where a page has no
  room for it, its notes and the labels above it. Where one goes on to the next page, a block the
  document sets `sticky` itself right above it can stay behind. A `sheet`'s rows keep theirs, in a
  part that breaks too, but for the few places its row above names, and a heading right before a
  sheet with a long footnote can stay behind. A `figure` that holds a note keeps it, and can leave a
  heading right before it at the foot of the page before.
- **A title can end a page where a footnote comes with it.** The title of a `unit`, an `item`, a
  `decision` or one of `steps` taller than a page stays with the first lines under it, except where
  the title holds a footnote itself. Where a group of `units` or a part press keeps whole comes
  right under it and holds one, the title can stay behind if no page has room for them all, or if
  its part is in another. In a table's or a grid's cell it can over a `sheet` too. Over a group of
  `units` in a table's cell it does so only where no page has room for the title, the group's first
  unit and that unit's footnotes, or where that unit holds a `sheet` with one, and in a grid's
  wherever that unit holds one. The audit does not see it: put a `pagebreak()` before the part, or
  before the table.
- **Many sheets, or parts kept whole, in a row can fail to settle.** Where each one's footnotes move
  the next, typst, which lays a document out five times at most, can stop before the last is right,
  and says "did not converge", which the audit fails on. So can a group of `units` that holds
  footnotes and several units taller than a column, or one near the foot of a page, since where each
  ends moves those after it, and one under three titles in a table's cell, under a header the table
  repeats. A `pagebreak()` before one of them starts it afresh. Several groups of `units` in a row
  that each run past their page can fail so too, where they hold footnotes or a unit taller than a
  page: put a `pagebreak()` before every second one. So can several in the rows of a table, where
  typst takes no page break: set them outside it. A group in three columns or more, in a list or a
  cell of a table, can fail so where one of its units fits a page but not with its footnote: set it
  in two.
- **A table that crosses a page loses its header unless it uses `table.header`.** `sheet`
  does; a hand-rolled `table()` does not.
- **Markdown habits break typst:** `**bold**` warns and vanishes (use one `*`), `+ thing` at a
  line start becomes a list, `/ thing` is a compile error. Reword rather than escape.
- **Only code, math and an address keep a straight quote.** typst curls a quote typed in
  markup, and every template curls one in a string the same way, so a title given as one, data
  and prose print one form. An escaped `\'` curls too. A quote that must print straight, in a
  command or a value to copy, goes in raw text, `` `grep 'x'` ``, or under
  `set smartquote(enabled: false)`.
- **An apostrophe after a digit prints as a prime.** typst reads a quote after a digit as a foot
  or an inch mark, so `2026's` prints 2026′s, in markup or from data, as `12"` prints 12″. Type
  the apostrophe itself, `2026’s`, or reword.
- **A `#let` in markup ends at its line break.** With `#let rows = log.filter(f)` and
  `.sorted(key: k)` on the next line, `rows` holds only the first line, unsorted, and
  `.sorted(key: k)` prints on the page as text. In a file of helpers nothing prints, and the value
  is simply wrong. Wrap the expression in parentheses, `#let rows = (log.filter(f) ...)`, or write
  it in a code block, `#{ ... }`, where a chain carries on across lines.
- **`rev()` after `sorted(key:)` also reverses entries that share a key.** typst's sort keeps
  entries with equal keys in their order, and `rev()` turns those round with the rest, so a log
  sorted newest first lists each day's entries in the reverse of the order they were written, and
  `sorted(by: (a, b) => a > b)` does the same. Reverse it first, then sort, then reverse it again:
  `log.rev().sorted(key: r => r.date).rev()`.
- **A minus sign is not a hyphen.** typst prints U+2212, the typographic minus, for a hyphen
  typed before a digit (`ls -1`, `-12.34567`) and for a negative number it shows, in content or
  through `str()`. No keyboard has it, so a coordinate, a command or a code copied from the PDF
  will not paste into a map or a shell. Raw text and a string shown as is (`#"-1"`) keep the
  hyphen. For a number, `str(n).replace("\u{2212}", "-")` keeps `str()`'s format, where `repr()`
  writes `-2.0` for −2 and `-1e-7` for −0.0000001.

## Printing

Print at **100% — "Actual size"**, never "Fit to page". The presets are exactly US Letter and
keep all ink at least 0.5in from every edge, clear of a band of 0.48in at each edge that a
printer cannot print, and further where a calibration's band is wider; a document that overrides
the margin or places content absolutely can break that, and the audit measures it.

**A printer's own calibration.** The presets are set for press's own calibration, `calibration`
in `tokens.typ`: the median, number by number, of the printers press records in
[`printers.csv`](printers.csv) at normal quality, each by its latest printing. While it records
none, it is what press used before it had a sheet, so a page prints as it always has. A printer is
set by its own numbers, the calibration sheet's readings, given to a template as its
`calibration`; a number left out takes press's:

| key | the reading | what it sets |
|---|---|---|
| `edges: (top:, bottom:, left:, right:)` | 2 and 3: the band it cannot print at each edge, the larger of front and back | each margin, widened by as much as the band exceeds 0.48in, so the page's ink, its header and footer included, clears it; and the audit's floor at that edge |
| `bleed:` | none, as a printer that prints on the paper itself has none: 0pt | the page's bleed, how far past the cut a print shop prints it; *A sheet a print shop cuts*, below |
| `ink:` | 4: the lightest grey that reads, as its contrast, `6` for 6:1 | each of press's inks lighter than it, and each colour typst highlights code in, darkened to it, its hue kept; with no printer recorded, press's is warn's, 5.30:1 |
| `fill:` | 5: the palest grey that prints an even fill | each of press's tints and safety colours paler than it, darkened to it; with no printer recorded, press's is paper-tint's, 1.07:1 |
| `rule: (rule-hair:, rule-mid:, slate:, ink:)` | 6: the thinnest rule that prints unbroken in each colour | each line a part draws, at least as wide as the floor of the darkest of those colours no darker than its own; with no printer recorded, press's are the thinnest it draws, 0.4pt in rule-hair and 0.5pt in the others |

```typ
#show: brief.with(title: [Rack power], author: "Your name",
  calibration: (edges: (top: 4mm, bottom: 17mm, left: 6.5mm, right: 6.5mm), ink: 6))
```

A band no wider than 0.48in leaves the margins as they are, one narrower than press's lets the
audit pass ink nearer that edge, and an ink or a fill below press's lightest, or a rule thinner
than its thinnest, leaves press's colours and lines as it draws them. press's functions take
every preset from the calibration their template was given, and text the template sets in one of
press's inks takes the darkened ink, a document's own `text(fill: ink-faint)` among it. Text a
part sets on one of press's tints, in a chip, a callout, a unit, a code block or a sheet's head
and stripes, a document's own in it included, is darkened further where it would read under
4.5:1 on the tint as the calibration sets it, its hue kept, so a fill that darkens the tint keeps
it readable there; the same ink on white keeps the calibration's. Code typst highlights is held
to the same floors, though its colours are typst's and not press's: each is darkened from
typst's, its hue kept, to the calibration's ink, and on a tint to 4.5:1 on it, where it would
read lighter. Code given a theme of the document's own, `raw(theme:)`, keeps its colours. For what
a document draws itself, `calibrated(calibration)` hands back the presets set for a calibration,
by name: `#let c = calibrated(calibration)`, then `rect(fill: c.paper-tint)`,
`line(stroke: c.rule.rule-hair + rule-hair)` or `#set page(..c.card)`.

**A printer press records.** Each printer in `printers.csv` is a calibration by its make and
model, so a repository that prints on one needs no sheet of its own. `printer("Make Model")` is
its latest printing at normal quality, and `printer("Make Model", mode: "economy")` its latest in
economy mode; `printer()` is press's own calibration, and `printer(mode: "economy")` the median
of the printers press records in economy mode. A printer or a mode it does not record stops the
build, saying what it records.

```typ
#show: brief.with(title: [Rack power], author: "Your name",
  calibration: printer("Make Model", mode: "economy"))
```

A number changes over a printer's as over any calibration, `(..printer("Make Model"), ink: 6)`;
a band or a rule given in a dictionary of its own takes press's for the others, so one that keeps
the printer's is written into its: `let p = printer("Make Model")`, then
`(..p, edges: p.edges + (bottom: 17mm))`.

A repository whose documents print on one printer writes its numbers once, in a file of its own
that its documents, or its shared template, import after press, named `_*.typ` so `all` takes it
for a part and does not build it:

```typ
#import "/docs/_printer.typ": calibration   // which holds: #let calibration = (ink: 6)
#show: brief.with(title: [Rack power], author: "Your name", calibration: calibration)
```

Every template takes a calibration, `base` among them, the template for a document that lays out
its own page. A page rule that spreads a preset itself, `#set page(..calibrated(calibration).card)`,
is widened for the bands, but the audit holds it to press's own; a document that lays out its own
page for a printer of its own takes `base`, which records them.

**A sheet a print shop cuts.** Colour that runs to the paper's edge is printed past it, on a larger
sheet, and the sheet is cut down through it. A document sent to a shop is set for one as for any
printer: `print-shop` is a calibration whose `bleed` is 0.125in and whose `edges` keep all that
does not bleed 0.25in inside the cut, the widest distance found among shops that ask for that
bleed. The PDF's sheet is then the paper and its bleed, and its TrimBox is the cut, which the shop's
software reads. A shop that asks for another bleed is `(..print-shop, bleed: 3mm)`, and one that
asks for more room inside the cut is given its own `edges`.

`banner()` runs its colour through that bleed, and on an office printer stops it at the printer's
band, so one source makes both copies, and one with colour to the edge of a screen, which has no
band to clear:

```typ
#let copy = sys.inputs.at("printer", default: "office")
#let printers = (
  office: calibration,
  shop: print-shop,
  screen: (edges: (top: 0pt, bottom: 0pt, left: 0pt, right: 0pt)),
)
#show: brief.with(title: [Operator manual], author: "Your name", title-block: none,
  calibration: printers.at(copy))
#banner(height: 2.5in)[#text(size: sz.hero, weight: 700)[Operator manual]]
```

`build.sh --input printer=shop` builds the shop's copy. Colour a document draws to the edge itself
runs past the cut by `page.bleed`, read in context, and stops at the band where that is 0pt. A
preset given a `bleed` of its own keeps it, as a book bound at one edge wants:
`preset: (..card, bleed: (inside: 0pt, rest: 0.125in))`.

`calibration.typ` measures a printer by numbers, each of its scales numbered by its value: the
band it cannot print at each edge of each side of a sheet, whether it prints at actual size, and
the lightest ink, the palest fill, the thinnest rule and the darkest solid it holds. Build it like
any document, for the paper you actually use:

```sh
sh third_party/press/tools/build.sh third_party/press/calibration.typ                    # US Letter
sh third_party/press/tools/build.sh --input paper=a4 third_party/press/calibration.typ   # A4
```

`paper` takes any paper typst names, `us-legal` or `a3`, that is at least 263 mm tall, as the
sheet's 15 cm ruler needs; shorter paper, `a5` or `jis-b5`, stops the build. Print it on your
printer at Actual size, duplexed on the long edge, once at normal quality and once in economy mode,
and write the numbers on its first page, which says what each one sets. Its edge gauges print into
the edges on purpose, so it accepts the audit's ink-margin finding.

Each printer the sheet is printed on for press is recorded in [`printers.csv`](printers.csv), by
make and model, with what it read, and [`PRINTERS.md`](PRINTERS.md) says how one is recorded.

## Versioning

The copy of press a repository holds is the version it builds with. Move only to a release,
never to a commit on `main` between releases. 0.1.0 was the Typst package `@vts/press:0.1.0`,
used from a git submodule at `vendor/press`. A repository moving past it removes the
submodule (`git rm vendor/press`), runs the installer in `third_party/`, and changes each
import to `/third_party/press/lib.typ`, and any other `vendor/press` path, such as a
justfile's `import`, all in one commit.

## Verify a release

Two attestations vouch for each file a release carries, and the
[GitHub CLI](https://cli.github.com/), `gh`, checks both. Run a check where the file is, naming
its release, such as `v0.11.0`: either installer, either archive and `SHA256SUMS` are each
checked the same way. A check against GitHub needs `gh` signed in (`gh auth login`); the check
with no network, at the end, needs neither.

**That the file is the one the release published.** GitHub attests each release as it is
published, binding its tag to its commit and each file to its digest, and the release can
change neither after.

```sh
gh release verify-asset v<version> press.tar.gz --repo TylerVigario/press
```

A pass prints:

```text
Calculated digest for press.tar.gz: sha256:<the file's digest>
Resolved tag v<version> to sha1:<the commit the tag names>
Loaded attestation from GitHub API

✓ Verification succeeded! press.tar.gz is present in release v<version>
```

`gh release verify v<version> --repo TylerVigario/press` checks the release whole, and lists
each file's digest.

**That press's Release workflow built it, run from `main`.** The workflow signs the build's
provenance for each file it publishes. GitHub keeps a copy, and the release attaches it as
`provenance.sigstore.json`.

```sh
gh attestation verify press.tar.gz --repo TylerVigario/press \
  --signer-workflow TylerVigario/press/.github/workflows/release.yml \
  --source-ref refs/heads/main
```

In a terminal, a pass ends:

```text
✓ Verification succeeded!

The following 1 attestation matched the policy criteria

- Attestation #1
  - Build repo:..... TylerVigario/press
  - Build workflow:. .github/workflows/release.yml@refs/heads/main
  - Signer repo:.... TylerVigario/press
  - Signer workflow: .github/workflows/release.yml@refs/heads/main
```

Out of a terminal it prints nothing when it passes: its exit status is the answer, 0 for a
pass, and 1, with the reason, for anything else.

The provenance names the commit the workflow ran on, which is the parent of the commit the tag
names. The release builds its files before GitHub records the release's own commit, which adds
only the version and the changelog; the release's attestation, above, binds the tag to that
commit. Releases up to 0.10.0 carry no provenance, and the release's attestation alone checks
them.

**With no network,** check against the attached `provenance.sigstore.json` and a trusted root
fetched beforehand:

```sh
gh attestation trusted-root > trusted_root.jsonl     # once, while online
gh attestation verify press.tar.gz --bundle provenance.sigstore.json \
  --custom-trusted-root trusted_root.jsonl --repo TylerVigario/press \
  --signer-workflow TylerVigario/press/.github/workflows/release.yml \
  --source-ref refs/heads/main
```

## Licence

Copyright © 2026 Tyler Vigario. **AGPL-3.0-or-later** — see [`LICENSE`](LICENSE). What you
typeset with it is yours: a compiled PDF carries no licence from the kit.

The faces under `fonts/` are Noto, under the SIL Open Font License 1.1 (OFL-1.1), with each
project's licence text in `fonts/licenses/`. See [`FONTS.md`](FONTS.md).
