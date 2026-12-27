#!/bin/sh
# check.sh — audit a built document for what typst lets through without a word: warnings that
# exit 0, fonts that are not vendored, glyphs that vanish, ink too near the edge, text off the
# paper, text on text, code that wraps, a footnote on another page than its number, a PDF with no
# title.
#
# Run from the consumer root by build.sh --check, which any runner calls, and by stamp.sh after
# every build:
#
#   sh <press_root>/tools/check.sh <doc> <pdf> <press_root> <typst flags...>
#
# Paths are relative to the consumer root, which is why it runs there and takes
# press_root separately — the two are the same directory only when press is being
# used on itself.
#
# Two of these checks exist because there are two ways to lose a glyph, and
# neither warns.
#
#   SUBSTITUTED — the codepoint is missing from every vendored face, so typst
#   draws it from one of its OWN embedded fonts. Measured on press: ⚓ ♻ ⚙ come
#   from DejaVuSansMono, ⎋ from NewCMMath. The page looks almost right and the
#   species is wrong.
#
#   MISSING — no font anywhere has it, so the page prints the head face's mark for
#   a glyph it lacks, an empty box, in its place. Measured: 🔧 🚗 漢. This is the
#   worse half: a substitution ships the wrong glyph, a box ships missing content,
#   and a printed sheet cannot be diffed against anything.
#
# The WARNINGS check reads typst's own output. typst exits 0 on warnings and has no
# deny-warnings flag, so a warning ships unless something reads it — markdown
# `**bold**` silently renders as nothing, an unknown font family falls back. It
# recompiles and fails on any warning, which is the only enforcement available.
#
# The FONT check catches substitution by listing embedded faces that are not
# vendored here. The GLYPH check catches disappearance by compiling the document
# again as PDF/A-2b, which typst refuses for each character no face draws, wherever
# the character came from. Where that compile cannot finish, it renders each
# non-ASCII character from the source in ISOLATION and asks whether it survived.
#
# Neither reads the document's own text layer, because that layer lies. In
# `A 🔧 B 🚗 C` with neither symbol drawable, only the FIRST unmapped character is
# dropped from the extracted text; the rest remain in it and read back as present.
# A whole-document scan therefore reports one missing glyph when there are five.
# typst's PDF/A check names each one, and isolating one candidate per probe makes
# each the first, so both answers are truthful.
#
# The vendored family list is derived by subtracting `typst fonts` without a
# --font-path (typst's own embedded faces) from the same command with one, so
# it stays correct when typst changes what it bundles.
#
# LIMITS, stated because a check trusted past its reach is worse than none:
#   · Where the PDF/A compile cannot finish — a PDF placed without scan() stops it —
#     the glyph check probes only the characters typed in the document's sources. A
#     character from data or an escape is not among them, and `#sym.checkmark` and
#     friends carry no source codepoint, so none of those is checked there; the audit
#     says so, and the font check still catches a substitution.
#   · A probe asks whether a character survives at all — drawn by a vendored face
#     or by one of typst's own embedded faces — not whether THIS document's face
#     draws it, and it never looks at the document's page. So a character in a
#     trailing comment is probed like any other, and reported only if nothing can
#     draw it (full-line `//` comments are skipped). A glyph drawn from an embedded
#     face, or present only in the mono face, is the font check's to report.
#   · Space separators and format characters are not probed at all. Nothing is
#     drawn for them, so "did it survive" has no answer, and pdftotext hands
#     back a plain space for U+00A0 — which read as vanished and failed correct
#     documents. A stray invisible character in source is a real fault; it is
#     just not this pass's to report.
#   · Needs poppler — pdffonts, pdftotext AND pdftoppm, all three — and poppler
#     specifically for the first two: Xpdf and mupdf ship programs of those names
#     that disagree about which glyphs a PDF contains, so check asserts the
#     implementation rather than the name. pdftoppm carries no such assertion:
#     Git for Windows bundles no pdftoppm at all, so on Windows it is an absence
#     problem. Xpdf ships one too, and press has not been run against it.
#     That is also why a build skips a pass whose tools are missing and says so,
#     where check refuses: building must not require any of it.
#     Set PRESS_PDFTOTEXT / PRESS_PDFFONTS to point at them directly where PATH
#     cannot be made to resolve poppler first — on Windows it cannot, because
#     Git's sh prepends its own bin directories at startup and the Xpdf copies
#     bundled there win inside every tool. The assertion still applies to
#     whatever the variables name.
#   · The overlap check sees GLYPHS ONLY. Text printed over a coloured panel, or
#     a rule struck through a line, is invisible to it — those are ink-on-ink,
#     and what would distinguish them is not in the text layer. Nothing cheap
#     covers that case; the printable-area check does not either, because ink in
#     the middle of a page is not its question.
#   · The overlap check reads each glyph's outline as drawn, from poppler's
#     pdftocairo, so text at a slant is measured as it prints. Word boxes stand
#     upright around a slanted word and hold far more than its glyphs: two lines
#     of a stamp at -30° read 2.26pt of text on text through them, touching
#     nothing.
#   · The printable-area check additionally needs a Python and poppler's
#     pdftoppm and pdfinfo, and pdftocairo for a page with bleed; and the
#     line-overlap check a Python and poppler's pdftocairo.
#     check refuses without a working interpreter, as it does without poppler;
#     a build skips the passes it cannot run and says so. PRESS_PYTHON,
#     PRESS_PDFTOPPM, PRESS_PDFINFO and PRESS_PDFTOCAIRO name each directly.
#     The interpreter is found by EXECUTING a candidate, not by resolving a
#     name — Windows ships a zero-byte python3 alias that answers `command -v`
#     and then prints a Store advert, and turning that alias off leaves a
#     working `python` and no `python3`. A name-based guard failed both ways: it ran a stub that
#     could not work, and skipped where a working interpreter was present under
#     the other name.
#
# The PRINTABLE-AREA check verifies that no ink comes nearer a paper edge than
# the printer's band there: 0.48in at every edge, press's own calibration and the
# 0.5in safe area the page presets are built around less a rendering tolerance, or
# the bands a document's calibration declares, edge by edge (lib/tokens.typ). A page
# with bleed is measured from its cut, and a colour or a picture that runs through
# the bleed to the sheet's own edge passes.
#
# The OVERLAP check reports any line of text printed on top of another. It and
# the printable-area check catch LAYOUT faults rather than font ones, and they
# take opposite instruments for a reason worth stating: the printable-area check
# renders the page, because "is there ink near the edge" needs no layering, and
# it must see panels and rules as well as glyphs. The overlap check cannot render,
# because layering is the whole question — two lines drawn on each other and one
# line drawn once are the same pixels. It reads pdftotext's line geometry, where
# that information survives.
set -eu

src=$1
pdf=$2
press_root=$3
shift 3
# What remains in "$@" is the typst flags, passed through to stamp.sh rather than
# rebuilt here, so the audit compiles exactly as the build does. The folder of the repository's
# own fonts, which stamp.sh adds to them, is added here too, for the audit's own calls of typst.
# shellcheck source=tools/settings.sh
. "$press_root/tools/settings.sh"
own_fonts "$@" || exit 1
eval "set -- \"\$@\" $own_flags"

# Run by stamp.sh, every build is audited too (PRESS_AUDIT=optional). There the PDF was just
# written, and stamp.sh hands over the files its compile read and what typst printed
# (PRESS_BUILT_DEPS, PRESS_BUILT_LOG), so nothing compiles twice. A tool the audit lacks is
# then one line saying the audit was skipped and why, not a failure: building never depends
# on these tools, and check itself still refuses without them. press's marks, which need only
# typst, are read and reported before the tools are asked for, so a build without them still
# counts the open items, and still fails while the measuring grid is on, a line of code wraps or a
# footnote is not on its number's page: skip ends with the status so far.
optional=
[ "${PRESS_AUDIT:-}" != optional ] || optional=1
skip() {
    echo "press: $pdf is not audited: $1; run check for the details" >&2
    exit "$rc"
}

# The vendored families, from the font files' names; fonts/ also holds their licences. The
# repository's own faces are vendored too, and read further down, where the fonts are checked.
allow=$(for f in "$press_root"/fonts/*.[ot]tf; do basename "$f"; done \
          | sed 's/-[A-Za-z]*\.[to]tf$//;s/\.[to]tf$//' | sort -u | paste -sd'|' -)
rc=0
# One temporary directory for every pass, made before any of them and removed however the
# run ends. An interrupt exits, and the EXIT trap removes it: a trap on INT that only removed
# it would let the script carry on without it, into a "does not compile" or a false MISSING.
tmp=$(mktemp -d "${TMPDIR:-/tmp}/press.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
# Recompile FIRST, and keep the compiler's own status.
#
# Every check below reads $pdf, so the recompile has to happen before any of them or
# they audit whatever build last left there. Ordering it after the printable-area
# check meant that one alone judged a different artifact than the font checks: a
# source edited to paint ink 0.05in from the edge was reported clean, because the
# margins were measured on the previous build and the fresh PDF was written after.
# That is the check whose whole justification is that the fault is invisible until
# it is on paper.
#
# And the status must come from typst, not from the grep reading its output. Piping
# into grep hands $? to grep, so a source that did not compile at all left the old
# PDF in place, produced error: lines that no warning: filter matched, and every
# pass then passed the stale artifact — the build failing while the audit said clean.
#
# Through stamp.sh, as the build does: a bare typst compile here would overwrite the
# stamped PDF with an unstamped one, and every check would wipe the edition off the page.
# It also writes the files the compile read, for the glyph check at the end.
#
# After a build (PRESS_BUILT_DEPS), the build just did this, and its record is used.
if [ -n "${PRESS_BUILT_DEPS:-}" ]; then
    cp "$PRESS_BUILT_DEPS" "$tmp/deps"
    out=$(cat "$PRESS_BUILT_LOG")
else
    out=$(PRESS_IN_CHECK=1 sh "$press_root/tools/stamp.sh" "$src" "$pdf" "$@" --deps "$tmp/deps" --deps-format zero 2>&1) || {
        echo "press: $src does not compile —" >&2
        printf '%s\n' "$out" | sed 's/^/  /' >&2
        exit 1
    }
fi
# The document's own sources, which the glyph check probes and which may accept findings:
# every .typ the document is made of, not only $src, since text in a file it #includes or
# #imports is on the page too. typst lists what the compile read. Two kinds of file are left
# out, since their characters are their own business, not the page's:
#
#   · press's own: the lib.typ beside press.toml, which press reads on every import, and the
#     files in the lib/ beside it — and only those, so a document kept in press's directory,
#     such as its calibration sheet, is still scanned;
#   · a Typst package's files: a package lists its typst.toml with them, so anything under
#     a directory holding one is the package's.
#
# Files read as data (yaml, csv, ...) are not scanned.
#
# The paths are typst's own, separators turned to /. On Linux they are relative to the
# root. typst on Windows writes a package's files relative with mixed separators, and the
# document's own as \\?\C:\... verbatim paths, which reach grep as //?/C:/... and Git's sh
# reads as they are. A package's files and its typst.toml come in the same form, so the
# prefix that drops them lines up. Nothing compares a path with the root or the cwd.
tr '\000\\' '\n/' < "$tmp/deps" | awk '
    { f[++n] = $0 }
    /\/typst\.toml$/ { p = $0; sub(/typst\.toml$/, "", p); pkg[p] = 1 }
    /(^|\/)press\.toml$/ { p = $0; sub(/press\.toml$/, "", p); press[p] = 1 }
    END {
        for (i = 1; i <= n; i++) {
            if (f[i] !~ /\.typ$/) continue
            skip = 0
            for (p in press) if (f[i] == p "lib.typ" || index(f[i], p "lib/") == 1) skip = 1
            for (p in pkg) if (index(f[i], p) == 1) skip = 1
            if (!skip) print f[i]
        }
    }' > "$tmp/sources"
# At least $src itself; an empty list would skip the check and report the document clean.
test -s "$tmp/sources" || { echo "press: typst listed no sources for $src" >&2; exit 1; }

# ACCEPTED FINDINGS. A document may accept a finding it keeps on purpose, a sent record that
# will not be restyled, with a line in its own source naming the pass and why:
#
#   // press: accept ink-margin — sent 2026-03-02, kept as sent
#
# That pass's findings still print, then a line saying they were accepted and why, and they do
# not fail. A reason is required, and the pass must be one of $passes. An acceptance its pass
# finds nothing for fails: left standing, it would hide that pass's next real finding.
#
# Only the document's own file accepts. An acceptance in a file it imports or includes, a
# shared template, would speak for every document that uses the file; a finding that file
# causes is the file's to fix, so such a line is refused.
passes="warnings fonts glyphs ink-margin off-page text-on-text code-wrap footnotes untitled"
accepted=
hit=
skipped=
: > "$tmp/reasons"
accept_re='^[[:space:]]*//[[:space:]]*press:[[:space:]]*accept([[:space:]]|$)'
grep -E "$accept_re" "$src" > "$tmp/accepts" || true
while IFS= read -r f; do
    if grep -qE "$accept_re" "$f" && ! cmp -s "$f" "$src"; then
        echo "press: $f accepts a finding, but only the document's own file may ($src):" >&2
        echo "       a finding a shared file causes is that file's to fix" >&2
        rc=1
    fi
done < "$tmp/sources"
while IFS= read -r line; do
    rest=$(printf '%s\n' "$line" | sed -E 's#^[[:space:]]*//[[:space:]]*press:[[:space:]]*accept[[:space:]]*##')
    name=$(printf '%s\n' "$rest" | awk '{ print $1 }' | sed 's/:$//')
    reason=$(printf '%s\n' "$rest" | sed -E 's/^[^[:space:]]*[[:space:]]*//; s/^(—|-|:)[[:space:]]*//')
    case " $passes " in
        *" $name "*) ;;
        *) echo "press: $src accepts \"$name\", which is not a pass; the passes are: $passes" >&2
           rc=1; continue ;;
    esac
    if [ -z "$reason" ]; then
        echo "press: $src accepts $name with no reason; say why: // press: accept $name — <why>" >&2
        rc=1; continue
    fi
    accepted="$accepted $name"
    printf '%s\t%s\n' "$name" "$reason" >> "$tmp/reasons"
done < "$tmp/accepts"
# found <pass>: the pass found something; it fails the audit unless the document accepts it.
found() {
    hit="$hit $1"
    case " $accepted " in *" $1 "*) ;; *) rc=1 ;; esac
}

# PRESS'S MARKS. press leaves marks for the audit: unsourced(), a value the document prints
# without having read it from a source, marked with its kind; form(probe:), the measuring grid;
# code(), a line of a code block too long for it; and a template, the calibration it was given,
# the printer's band at each edge. typst lists them, and the footnotes with them, and only where a
# source of the document's own names one, as unsourced, probe: or calibration, holds a code block,
# or can hold a footnote, so no other document is compiled again: typst eval, which takes no
# --deps, as a build passes, so the query runs without it. Any mention of unsourced asks, a
# shorthand's `unsourced.with(...)` among them, and a fence or any mention of raw, so a block made
# through `raw.with(...)` or a name given to raw is read as one written `raw(...)` is. A link asks
# as a footnote does, since a template sets its address in one, and so do a bibliography, whose
# style can cite in notes, text read through eval, and a package, whose files are not read here. A
# query too many costs a compile, and one too few would leave a document's open items uncounted, or
# pass a line of code that wraps or a footnote away from its number.
#
# Open items and estimates are counted, not failed: a draft carries them, and the count is what
# keeps one from going out unnoticed. A missing value is not counted: nothing is left to do.
#
# An item is counted once, however many times it prints. Of the marks typst lists, $marks_query
# leaves out those in a contents list's entries, and those in what a part of press prints again,
# <press-again>; and it counts once an item in a table's head or foot, which prints on each of the
# table's pages, and one in the page's own header or footer, which prints on every page. A sheet()
# marks each print of its head and its foot: in columns a head prints several times a page, and a
# sheet whose rows hold notes is a table on each page, which prints both itself. Of typst's own
# tables, one with a single head above all its rows prints it on each page it has, and one with a
# head lower down, or with several, may not, so an item in those counts each time it prints: a
# count too high is looked into, and one too low leaves an item to go out. An item in a page's
# header is the same as one with the same words in another page's, and the most there are on one
# page is how many there are. An item that prints only again, in a writer's name whose mark press
# cannot reach, counts once.
#
# The measuring grid fails the audit while it is on: it is for reading where a form's blanks are,
# and a page that still carries it is not finished.
marks_query='{
  let page-of(m) = m.location().page()
  let in-furniture(m) = {
    let (y, furniture) = (m.location().position().y, m.value.furniture)
    furniture != none and (y < furniture.header or y > furniture.footer)
  }
  let count(kind) = {
    let of-kind(items) = query(items).filter(m => m.value.kind == kind)
    let item = selector(<press-item>)
    let items = of-kind(item)
    if items.len() == 0 { return 0 }
    let reprinted = of-kind(item.within(selector.or(outline.entry, <press-again>)))
    let tally = (:)
    for (step, items) in ((1, items), (-1, reprinted)) {
      for m in items {
        let on = if in-furniture(m) { str(page-of(m)) } else { "text" }
        let counts = tally.at(m.value.words, default: (text: 0))
        counts.insert(on, counts.at(on, default: 0) + step)
        tally.insert(m.value.words, counts)
      }
    }
    let n = 0
    for (text, ..pages) in tally.values() {
      n += calc.max(1, text + calc.max(0, ..pages.values()))
    }
    let sheets = ()
    for t in query(table) {
      let rows = t.children.filter(c => c.func() not in (table.hline, table.vline))
      for c in rows.filter(c => c.func() in (table.header, table.footer)) {
        let held = repr(c).matches(repr(metadata("press-" + kind))).len()
        if held == 0 { continue }
        let own = query(item.within(t.location()))
        if in-furniture(own.first()) { continue }
        let sheet = repr(c).match(regex("press-sheet-(head|foot) [0-9]+"))
        let prints = if sheet != none {
          if sheet.text in sheets { continue }
          sheets.push(sheet.text)
          query(metadata.where(value: sheet.text)).len()
        } else if c.fields().at("repeat", default: true) and (c.func() == table.footer
            or (c == rows.first() and rows.filter(r => r.func() == table.header).len() == 1)) {
          own.filter(m => not in-furniture(m)).map(page-of).dedup().len()
        } else { 1 }
        n -= held * (prints - 1)
      }
    }
    n
  }
  let entries = query(footnote.entry)
  let astray = query(footnote).filter(f => type(f.body) != label).map(f => {
    let at = f.location()
    let pages = entries.filter(e => e.note.location() == at).map(page-of)
    if page-of(f) in pages { return none }
    let number = numbering(f.numbering, ..counter(footnote).at(at))
    if type(number) != str { number = str(counter(footnote).at(at).last()) }
    ("press-note", str(page-of(f)), str(pages.at(0, default: 0)), number).join(" ")
  }).filter(n => n != none)
  let marks = query(metadata).map(m => m.value).filter(v => type(v) == str)
  marks.filter(v => v == "press-probe" or v.starts-with(regex("press-(code-wrap|edges) ")))
  astray
  ("press-open " + str(count("open")), "press-estimate " + str(count("estimate")))
}'
press_marks() {
    n=$#
    i=0
    while [ "$i" -lt "$n" ]; do
        a=$1; shift; i=$((i + 1))
        case $a in
            --deps | --deps-format) shift; i=$((i + 1)); continue ;;
            --deps=* | --deps-format=*) continue ;;
        esac
        set -- "$@" "$a"
    done
    typst eval "$marks_query" --in "$src" "$@" 2>/dev/null
}
want=$(while IFS= read -r f; do
    if grep -q 'unsourced' "$f"; then echo unsourced; fi
    if grep -q 'probe:' "$f"; then echo probe; fi
    if grep -q 'calibration' "$f"; then echo calibration; fi
    if grep -qE '```|(^|[^[:alnum:]_-])raw([^[:alnum:]_-]|$)' "$f"; then echo code; fi
    if grep -qE 'footnote|link|://|bibliography|eval|@[[:alnum:]_-]+/' "$f"; then echo notes; fi
done < "$tmp/sources")
wraps=
astray=
# The floor at each edge, top, bottom, left and right: press's own calibration, or the widest band
# at each edge among those a document's templates were given. press's own is lib/tokens.typ's: at
# each edge, the median band of the latest normal printing of each printer printers.csv records,
# the middle two's mean where there is no one middle, or 0.48in where it records none. A printer
# is every field before a row's last thirteen, its quotes left out, so a make and model quoted
# with a comma in it is one; tokens.typ refuses a row that is not as PRINTERS.md says.
floor=$(awk -F, '
    NR == 1 { next }
    {
        n = NF - 13
        p = $1
        for (i = 2; i <= n; i++) p = p "," $i
        gsub(/"/, "", p)
        for (i = n + 1; i <= NF; i++) gsub(/"/, "", $i)
        if ($(n + 1) != "normal") next
        if (!(p in when)) printers[++count] = p
        else if ($(n + 2) < when[p]) next
        when[p] = $(n + 2)
        for (e = 1; e <= 4; e++) band[p, e] = $(n + 3 + e)
    }
    END {
        if (count == 0) { print 0.48; exit }
        for (e = 1; e <= 4; e++) {
            for (i = 1; i <= count; i++) v[i] = band[printers[i], e] + 0
            for (i = 2; i <= count; i++)
                for (j = i; j > 1 && v[j - 1] > v[j]; j--) { t = v[j]; v[j] = v[j - 1]; v[j - 1] = t }
            m = count % 2 ? v[(count + 1) / 2] : (v[count / 2] + v[count / 2 + 1]) / 2
            printf "%s%.4f", (e > 1 ? "," : ""), m / 25.4
        }
        print ""
    }' "$press_root/printers.csv")
if [ -n "$want" ]; then
    if marks=$(press_marks "$@"); then
        wraps=$(printf '%s\n' "$marks" | grep -o '"press-code-wrap [^"]*"' \
            | sed 's/^"press-code-wrap //; s/"$//' || true)
        astray=$(printf '%s\n' "$marks" | grep -o '"press-note [^"]*"' \
            | sed 's/^"press-note //; s/"$//' || true)
        declared=$(printf '%s\n' "$marks" | grep -o '"press-edges [^"]*"' \
            | sed 's/^"press-edges //; s/"$//' || true)
        if [ -n "$declared" ]; then
            floor=$(printf '%s\n' "$declared" | awk '
                { for (i = 1; i <= 4; i++) if (NR == 1 || $i > m[i]) m[i] = $i }
                END { printf "%s,%s,%s,%s", m[1], m[2], m[3], m[4] }')
        fi
        n=$(printf '%s\n' "$marks" | grep -o '"press-open [0-9]*"' | tr -dc '0-9')
        case $n in
            0) ;;
            1) echo "press: $pdf has 1 open item for its owner to supply" >&2 ;;
            *) echo "press: $pdf has $n open items for its owner to supply" >&2 ;;
        esac
        n=$(printf '%s\n' "$marks" | grep -o '"press-estimate [0-9]*"' | tr -dc '0-9')
        case $n in
            0) ;;
            1) echo "press: $pdf prints 1 estimate, a figure guessed, not read from a source" >&2 ;;
            *) echo "press: $pdf prints $n estimates, figures guessed, not read from a source" >&2 ;;
        esac
        if printf '%s\n' "$marks" | grep -qF '"press-probe"'; then
            echo "press: $pdf has the measuring grid on; take form()'s probe: off once its blanks are measured" >&2
            rc=1
        fi
    else
        case $want in
            *unsourced*) echo "press: could not count the open items and estimates in $pdf" >&2 ;;
        esac
        case $want in
            *probe*) echo "press: could not tell whether $pdf has the measuring grid on" >&2; rc=1 ;;
        esac
        case $want in
            *code*) echo "press: could not tell whether a line of code wraps in $pdf" >&2; rc=1 ;;
        esac
        case $want in
            *calibration*) echo "press: could not read the calibration of $pdf" >&2; rc=1 ;;
        esac
        case $want in
            *notes*) echo "press: could not tell whether $pdf has its footnotes on their numbers' pages" >&2
                     rc=1 ;;
        esac
    fi
fi

# CODE THAT WRAPS. A line of a code block too long for it wraps without a word from typst: it
# copies with a break in it, and on paper it reads as two lines. The PDF cannot tell a wrapped
# line from two, so code() measures each line against its block and marks the ones that wrap,
# with the page the block starts on and how the line starts, and this reads the marks. It needs
# only typst, so it is reported here, before the audit's tools are asked for: a build without
# them still fails a line that wraps, as it fails the measuring grid.
if [ -n "$wraps" ]; then
    printf '%s\n' "$wraps" | while IFS=' ' read -r p start; do
        echo "press: $pdf: a line of the code block on page $p is too long for it and wraps: $start" >&2
    done
    echo "       it copies with a break in it; shorten it, or split it where its language allows" >&2
    found code-wrap
fi

# FOOTNOTES. typst sets the notes of all that fits a page first, and lays the page out again in the
# room they leave, so what no longer fits above them can start the next page and leave its notes
# behind (typst/typst#5314); and a note that does not fit itself goes to the next page alone. It
# says nothing of either, and on paper neither page says where the other half is. $marks_query
# compares the page each number is on with the page its note starts on, so a long note that runs on
# to the next page is on its number's; a second number for one note is not asked, since the note
# is the first one's. typst sets no note from a page's header, footer, background or foreground,
# and prints the number all the same: page 0 is a note that is nowhere. This needs only typst too.
if [ -n "$astray" ]; then
    printf '%s\n' "$astray" | while IFS=' ' read -r p on number; do
        case $on in
            0) echo "press: $pdf: footnote $number on page $p has a number and no note: typst sets none" \
                    "from a page's header, footer, background or foreground" >&2 ;;
            *) echo "press: $pdf: footnote $number is on page $on, and its number on page $p" >&2 ;;
        esac
    done
    if printf '%s\n' "$astray" | grep -qv '^[0-9]* 0 '; then
        echo "       start what holds the number on the next page, with a pagebreak() before it, or move" \
            "it to where its note fits below it" >&2
    fi
    found footnotes
fi

# The glyph check needs a grep that speaks PCRE, honours the (*UTF) verb, and knows
# \p{...} properties. Assert it here rather than relying on the pipeline to complain:
# $? in `a | b | sort` belongs to sort, so a grep that rejects any of the three leaves
# the character list empty and the check skips itself while check goes on to report
# the document clean. Probing once, up front, is the difference between an unmet
# dependency and a check that quietly does nothing.
#
# GNU grep has all three; macOS's BSD grep has no -P at all. PRESS_GREP names another,
# as PRESS_PDFTOTEXT names a pdftotext: on macOS, `brew install grep` and PRESS_GREP=ggrep.
#
# The probe is the construct itself, not a proxy for it: a literal U+00A0 must match
# the same class the extraction filters on. Without (*UTF) that is two bytes and the
# anchored single-character class cannot match; without properties grep errors outright.
# One assertion, and it fails for either missing piece.
GREP=${PRESS_GREP:-grep}
printf '\302\240\n' | "$GREP" -qP '(*UTF)^[\p{Z}\p{Cf}]$' 2>/dev/null \
    || { [ -z "$optional" ] || skip "$GREP has no PCRE with (*UTF) and \\p{...}"
         echo "press: check needs a grep whose PCRE supports the (*UTF) verb and \\p{...} properties;" >&2
         echo "       $GREP does not. GNU grep does: on macOS, brew install grep and set PRESS_GREP=ggrep." >&2
         exit 1; }
# Poppler specifically, not merely a program answering to that name.
#
# pdftotext and pdffonts are also shipped by Xpdf and mupdf, and they do not agree.
# Measured over one document: Xpdf's default output encoding is Latin-1, which loses
# every non-ASCII character — so every glyph looks missing, and the glyph check
# accuses a correct document sixteen times over. mupdf's copy reports a different
# set again. The extractor is not an implementation detail here; it is the
# instrument the verdict is read off, and three instruments give three verdicts
# on identical input.
#
# This matters most where it is least visible: Git for Windows bundles Xpdf's
# pdftotext in ucrt64/bin, and mingw64/bin before Git 2.56, and Git Bash puts that
# ahead of a system poppler, so a Windows contributor and CI silently run different
# checks on the same commit.
#
# -v is the discriminator. Poppler prints "The Poppler Developers"; Xpdf prints
# "[www.xpdfreader.com]". Both are checked because a PATH can resolve them to
# different projects.
#
# PRESS_PDFTOTEXT and PRESS_PDFFONTS exist because on Windows PATH is not the
# user's to order. Git for Windows' sh prepends its own /ucrt64/bin, /mingw64/bin before
# Git 2.56, and /usr/bin at startup, so the Xpdf pdftotext it bundles wins inside every
# tool, no matter what PowerShell or a .bashrc resolves: winget puts poppler's Library/bin
# on the user PATH, and outside sh, where Git's bin directories are not on PATH at all,
# poppler's is the one found. A
# Windows contributor has no reachable lever. Naming the executable directly is that
# lever, and it is press-scoped: nothing else on the machine reads these names, so unlike
# renaming the bundled binary it shifts no other tool's dependency. (Measured on Git
# 2.55, which bundles no pdffonts or pdftoppm, and on 2.56, whose one pdf tool is Xpdf's
# pdftotext 4.06.)
#
# The assertion is unchanged either way. Being pointable does not mean being
# trusted; whatever it is aimed at still has to say poppler.
PDFTOTEXT=${PRESS_PDFTOTEXT:-pdftotext}
PDFFONTS=${PRESS_PDFFONTS:-pdffonts}
# pdftocairo draws what is on a page for the two Python passes, and pdfinfo gives a page's sheet and
# its cut to the printable-area one. Each comes with poppler, beside its pdftotext, so where
# PRESS_PDFTOTEXT names a path they are found there, and on Windows a pdftotext named is all it
# takes; PRESS_PDFTOCAIRO and PRESS_PDFINFO name each directly. Git bundles neither to find instead.
beside() {  # beside <tool>: its name, or its path where pdftotext has one
    case $PDFTOTEXT in
        */*) base=$(basename "$PDFTOTEXT")
             case $base in pdftotext*) suffix=${base#pdftotext} ;; *) suffix= ;; esac
             printf '%s\n' "$(dirname "$PDFTOTEXT")/$1$suffix" ;;
        *) printf '%s\n' "$1" ;;
    esac
}
PDFTOCAIRO=${PRESS_PDFTOCAIRO:-$(beside pdftocairo)}
PDFINFO=${PRESS_PDFINFO:-$(beside pdfinfo)}
for spec in "PRESS_PDFTOTEXT $PDFTOTEXT" "PRESS_PDFFONTS $PDFFONTS"; do
    var=${spec%% *}; tool=${spec#* }
    command -v "$tool" >/dev/null 2>&1 \
        || { [ -z "$optional" ] || skip "poppler's $tool is not found"
             echo "press: check needs poppler; $tool not found" >&2
             echo "       set $var to poppler's binary if it is not on PATH" >&2
             exit 1; }
    "$tool" -v 2>&1 | grep -qi poppler \
        || { [ -z "$optional" ] || skip "$tool is not poppler's"
             echo "press: $tool is not poppler's —" >&2
             "$tool" -v 2>&1 | head -1 | sed 's/^/  /' >&2
             echo "       extractors disagree about which glyphs a PDF contains, so the" >&2
             echo "       glyph check is only meaningful against poppler." >&2
             echo "       Put it first on PATH, or set $var to it directly. On Windows, Git's sh puts" >&2
             echo "       its own /ucrt64/bin, or /mingw64/bin before Git 2.56, with Xpdf's pdftotext," >&2
             echo "       ahead of PATH: set $var there." >&2
             exit 1; }
done

# The UNTITLED check: a PDF that names itself nowhere. typst writes the document's title, set
# document(title:) or a template's `title`, into the PDF's metadata, and a document given none
# builds without a word, though WCAG and PDF/UA each require a title a machine can read: it is
# what a screen reader names the document by. pdftotext reads it as the title of the HTML page
# it writes. A title of nothing but spaces is none.
if "$PDFTOTEXT" -htmlmeta -l 1 "$pdf" "$tmp/meta.html" 2>/dev/null; then
    named=$(tr '\n' ' ' < "$tmp/meta.html" | sed -n 's#.*<title>\(.*\)</title>.*#\1#p' | tr -d ' \t')
    if [ -z "$named" ]; then
        echo "press: $pdf has no title, for a screen reader or a search to name it by" >&2
        echo "       name it once: the template's title: [...], or set document(title: [...])" >&2
        found untitled
    fi
else
    echo "press: the untitled check could not run: $PDFTOTEXT could not read $pdf" >&2
    rc=1
    skipped="$skipped untitled"
fi
# SCANS (scan(), in lib/parts.typ). A document that reads an image file may have marked some of it
# as a scan, content it did not set. The passes that read the page — fonts, ink near the edge, text
# on text — then read a copy compiled with every scan hidden, its space kept and its stamp the
# same, so the page lays out exactly as the document's does, without the scans. A document that
# reads no image is read as it is, with no second compile.
page=$pdf
if tr '\000' '\n' < "$tmp/deps" | grep -qiE '\.(pdf|png|jpe?g|gif|svg|webp)$'; then
    if PRESS_IN_CHECK=1 PRESS_STAMP_AS="$pdf" sh "$press_root/tools/stamp.sh" "$src" "$tmp/scans-hidden.pdf" \
            "$@" --input press-scans=hidden 2>/dev/null; then
        page=$tmp/scans-hidden.pdf
    fi
fi
# The OFF-PAGE check: text placed past the paper's edge. place() puts content wherever it is told,
# and content wholly off the paper prints on no page and leaves no ink near an edge for the
# printable-area check to measure, so a fact the document gives is lost without a word. Its text
# is still in the PDF, outside the page: pdftotext reads each page twice, once within the paper
# and once through a crop far wider than it on every side, and a word only the wide read finds is
# off the paper. The crop reaches past the left and top edges only from a negative origin, and
# only in pdftotext's plain output: -bbox ignores it. Text only: a shape or an image wholly off
# the paper is not found.
#
# poppler cuts slanted text into pieces of words, and cuts it differently as the area it reads
# changes: a note at 30° reads "Bi st" within the paper and "B is t" through the wide crop. The
# same text, so the same characters: the words the paper read has and the wide one lacks are
# pooled by character, and a word only the wide read finds is off the paper only where that pool
# cannot spell it. Text off the paper adds characters the paper read has nowhere.
if "$PDFTOTEXT" "$page" "$tmp/paper.txt" 2>/dev/null \
        && "$PDFTOTEXT" -x -100000 -y -100000 -W 200000 -H 200000 "$page" "$tmp/wide.txt" 2>/dev/null; then
    # One line for each page with text off it: the page's number, a tab, and its first words.
    awk -v RS='\f' '
        FILENAME == ARGV[1] {
            n = split($0, w, /[ \t\n]+/)
            for (i = 1; i <= n; i++)
                if (w[i] != "") { have[FNR, w[i]]++; on[FNR, ++ons[FNR]] = w[i] }
            next
        }
        {
            n = split($0, w, /[ \t\n]+/); m = 0
            for (i = 1; i <= n; i++) {
                if (w[i] == "") continue
                if (have[FNR, w[i]] > 0) { have[FNR, w[i]]--; continue }
                left[++m] = w[i]
            }
            split("", pool)
            for (i = 1; i <= ons[FNR]; i++) {
                x = on[FNR, i]
                if (have[FNR, x] > 0) {
                    have[FNR, x]--
                    for (k = 1; k <= length(x); k++) pool[substr(x, k, 1)]++
                }
            }
            c = 0; s = ""
            for (i = 1; i <= m; i++) {
                x = left[i]; spelt = 1
                split("", need)
                for (k = 1; k <= length(x); k++) need[substr(x, k, 1)]++
                for (ch in need) if (pool[ch] < need[ch]) spelt = 0
                if (spelt) { for (ch in need) pool[ch] -= need[ch]; continue }
                if (++c <= 12) s = s (c > 1 ? " " : "") x
            }
            if (c > 12) s = s " …"
            if (c) print FNR "\t" s
        }' "$tmp/paper.txt" "$tmp/wide.txt" > "$tmp/off"
    if [ -s "$tmp/off" ]; then
        while IFS='	' read -r p words; do
            echo "press: $pdf page $p has text off the paper, which prints on no page: $words" >&2
        done < "$tmp/off"
        echo "       it is in the PDF but on no printed sheet; place it on the page" >&2
        found off-page
    fi
else
    echo "press: the off-page check could not run: $PDFTOTEXT could not read $pdf" >&2
    rc=1
    skipped="$skipped off-page"
fi
# The PRINTABLE-AREA check. A document can overflow the unprintable band
# silently: typst has no concept of it, so the failure appears on paper and
# nowhere else. A build skips it where no interpreter is present, because font
# checking is worth having on its own and building must stay usable on a box
# that has poppler but no python at all. check refuses there, below.
#
# `command -v python3` was the guard and it FAILED BOTH WAYS on Windows.
#
#   Present but not real: the stock Windows App Execution Alias puts a zero-byte
#   python3 on PATH that prints "Python was not found" and exits 49. command -v
#   said yes, the printable-area check ran, and check exited 1 having printed
#   nothing but a Microsoft Store advert.
#
#   Real but not named python3: disabling that alias — which uv's own setup
#   recommends — leaves a working `python` and no `python3` at all, so the check
#   silently skipped forever. Measured on a host where it hid a genuine 0.32in
#   clipping fault in a document whose entire purpose was to be printed.
#
# So probe by EXECUTING a candidate rather than by resolving its name, and accept
# `python`, which is what a Windows install is actually called. An interpreter
# that cannot run `pass` is not an interpreter, whatever PATH says about it.
# PRESS_PYTHON is tested SEPARATELY and quoted, never as a word in the candidate
# list. Unquoted it word-splits, and the likeliest Windows value is exactly the
# case that breaks: C:\Program Files\Python312\python.exe becomes "C:\Program" and
# "Files\Python312\python.exe", neither of which runs.
#
# An override that is set but cannot run says so rather than falling through in
# silence -- that is a typo the operator wants to hear about -- but it still falls
# back, because python3 or python on PATH runs the passes as well, and in a build
# a bad override should not take out the font checks with it.
PY=
if [ -n "${PRESS_PYTHON:-}" ]; then
    if "$PRESS_PYTHON" -c 'pass' >/dev/null 2>&1; then
        PY=$PRESS_PYTHON
    else
        echo "press: PRESS_PYTHON is set but will not run: $PRESS_PYTHON" >&2
        echo "       falling back to python3 / python" >&2
    fi
fi
if [ -z "$PY" ]; then
    for cand in python3 python; do
        if "$cand" -c 'pass' >/dev/null 2>&1; then PY=$cand; break; fi
    done
fi
# check refuses without one, as it refuses without poppler: it would skip the two passes that
# need it and report the document clean, the verdict check is run to be sure of.
if [ -z "$PY" ] && [ -z "$optional" ]; then
    echo "press: check needs a python for the printable-area and line-overlap checks; none runs" >&2
    echo "       set PRESS_PYTHON to one if it is not on PATH as python3 or python" >&2
    exit 1
fi
# did_not_run <check> <status>: a Python pass did not run to its end, which fails the audit
# whatever the document accepts. die() has said why already; any other status is named.
did_not_run() {
    [ "$2" -eq 2 ] || echo "press: $1 could not run: $PY exited $2 before it finished" >&2
    rc=1
}
# Both passes read what a page draws from pdftocairo's SVG, with Python's XML parser: the
# line-overlap check every page's, and the printable-area check that of a page with bleed. A build
# that lacks either skips what needs it and says why, `undrawn`; check runs the passes, and each
# reports that it could not.
undrawn=
if [ -n "$PY" ] && [ -n "$optional" ]; then
    if ! "$PY" -c 'import xml.parsers.expat' >/dev/null 2>&1; then
        undrawn="$PY has no XML parser"
    elif ! command -v "$PDFTOCAIRO" >/dev/null 2>&1; then
        undrawn="no pdftocairo, which comes with poppler"
    fi
fi
# A build without pdftoppm or pdfinfo skips the pass and says so; check reports it as the pass fails.
unread=
if [ -n "$PY" ] && [ -n "$optional" ]; then
    command -v "$PDFINFO" >/dev/null 2>&1 || unread=pdfinfo
    command -v "${PRESS_PDFTOPPM:-pdftoppm}" >/dev/null 2>&1 || unread=pdftoppm
fi
if [ -n "$unread" ]; then
    echo "press: skipping the printable-area check (no $unread, which comes with poppler)" >&2
    skipped="$skipped ink-margin"
elif [ -n "$PY" ]; then
    # 3 is a finding (FINDING in the pass), and 4 a page with bleed it was told it cannot draw;
    # anything else is the pass failing to run, which no acceptance covers. die() exits 2 and says
    # why; any other status is Python's own, a script it could not parse or an error nothing
    # caught, and is named here.
    s=0
    PRESS_PDFTOPPM="${PRESS_PDFTOPPM:-pdftoppm}" PRESS_PDFINFO="$PDFINFO" \
        PRESS_PDFTOCAIRO="$PDFTOCAIRO" PRESS_UNDRAWN="$undrawn" \
        "$PY" "$press_root/tools/ink-margin.py" "$page" "$floor" "$pdf" || s=$?
    case $s in
        0) ;;
        3) found ink-margin ;;
        4) echo "press: skipping the printable-area check, as the page has a bleed ($undrawn)" >&2
           skipped="$skipped ink-margin" ;;
        *) did_not_run "the printable-area check" "$s"; skipped="$skipped ink-margin" ;;
    esac
else
    echo "press: skipping the printable-area check (no working python found)" >&2
    skipped="$skipped ink-margin"
    echo "       set PRESS_PYTHON to one if it is not on PATH as python3 or python" >&2
fi
# The OVERLAP check — text printed on top of text. A document can collide with
# itself, clear every other check, and reach paper: typst emits no warning
# because nothing is wrong, the document is valid and simply renders on top of
# itself. It was found in practice by people looking at rendered pages,
# repeatedly, which is what this removes.
#
# Shares the printable-area check's interpreter and skip behaviour, and the same
# reasoning: a build on a box with poppler and no python still gets the font
# checks, and check refuses there. It does
# NOT share its instrument — see the module docstring for why the raster cannot
# answer this and pdftotext can.
if [ -n "$undrawn" ]; then
    echo "press: skipping the line-overlap check ($undrawn)" >&2
    skipped="$skipped text-on-text"
elif [ -n "$PY" ]; then
    s=0
    PRESS_PDFTOTEXT="$PDFTOTEXT" PRESS_PDFTOCAIRO="$PDFTOCAIRO" \
        "$PY" "$press_root/tools/line-overlap.py" "$page" "$pdf" || s=$?
    case $s in
        0) ;;
        3) found text-on-text ;;
        *) did_not_run "the line-overlap check" "$s"; skipped="$skipped text-on-text" ;;
    esac
else
    echo "press: skipping the line-overlap check (no working python found)" >&2
    skipped="$skipped text-on-text"
fi
# Each warning as typst prints it: its line, then where it is, the source line marked and any
# hint, every line of which begins with a space or a line number, to the blank line after it.
# Its first line alone would say what is wrong and not where, the same line twice for one
# warning at two places.
warns=$(printf '%s\n' "$out" | awk '
    /^warning:/ { on = 1; print; next }
    on && /^([ 0-9]|$)/ { print; next }
    { on = 0 }')
if [ -n "$warns" ] && [ -n "${PRESS_BUILT_DEPS:-}" ]; then
    # The build printed them already, just above.
    echo "press: $src compiles with the warnings above — typst exits 0 on these and there is" >&2
    echo "       no deny-warnings flag, so they ship unless something reads them" >&2
    found warnings
elif [ -n "$warns" ]; then
    echo "press: $src compiles with warnings — typst exits 0 on these and there is no" >&2
    echo "       deny-warnings flag, so they ship unless something reads them:" >&2
    echo "$warns" | sed 's/^/  /' >&2
    found warnings
fi
# A face is vendored when its name, past the subset prefix, is a vendored family alone or
# followed by -: NotoSans-Regular, NotoSansMath-Regular-Identity-H. Without the - a family that
# only begins with a vendored one, like NotoSansDisplay, would pass as NotoSans.
faces_in() { "$PDFFONTS" "$1" | tail -n +3 | awk '{print $1}' | sed 's/^[A-Z]*+//' | sort -u; }
leaks=$(faces_in "$page" | grep -vE "^($allow)(-|\$)" || true)
# A face of the repository's own is known by the name typst gives it in a PDF, which need not be
# its file's: a page is set in every face of the folder's, with no other font in reach, and read
# as the document's is. Each family is asked for in every style, stretch and weight, since typst
# draws the nearest face it has, so each face is drawn by some of them, whatever its family lacks.
# It is asked only where a name is not press's, so a document in press's faces alone pays nothing.
if [ -n "$leaks" ] && [ -n "$own" ]; then
    typst fonts --font-path "$own" --ignore-system-fonts --ignore-embedded-fonts > "$tmp/families"
    cat > "$tmp/faces.typ" <<'EOF'
#set text(fallback: false)
#for family in read("families").split("\n").filter(l => l != "") {
  for style in ("normal", "italic", "oblique") {
    for stretch in (50%, 62.5%, 75%, 87.5%, 100%, 112.5%, 125%, 150%, 200%) {
      for weight in range(100, 901, step: 50) {
        text(font: family, style: style, stretch: stretch, weight: weight)[A]
      }
    }
  }
}
EOF
    if typst compile --root "$tmp" --font-path "$own" --ignore-system-fonts --ignore-embedded-fonts \
            "$tmp/faces.typ" "$tmp/faces.pdf" 2>"$tmp/faces.log"; then
        faces_in "$tmp/faces.pdf" > "$tmp/own-faces"
        leaks=$(printf '%s\n' "$leaks" | grep -vxFf "$tmp/own-faces" || true)
    else
        echo "press: could not read the names of the fonts in $own —" >&2
        sed 's/^/  /' "$tmp/faces.log" >&2
    fi
fi
if [ -n "$leaks" ]; then
    echo "press: $pdf draws from fonts that are NOT vendored here —" >&2
    echo "$leaks" | sort -u | sed 's/^/  /' >&2
    found fonts
fi
# The GLYPH check. A character no face draws, press's or typst's own, is lost from the page, and
# typst says nothing. PDF/A requires every glyph a page shows to be in its font, so compiled as
# PDF/A-2b typst refuses each such character instead, wherever the text came from: the source, an
# escape or a data file. The audit compiles a copy that way, at the PDF's stamp with every scan
# hidden, as for the page passes, and reports each character refused, at the line typst names.
# typst words the refusal "could not be displayed with font"; one worded otherwise reads as the
# compile failing for another reason.
#
# PDF/A has rules of its own: typst cannot embed a PDF in it, so a PDF placed without scan() stops
# the compile. Where it fails for any other reason, the characters it refused are still reported,
# and the characters typed in the document's own sources are probed one by one, below. A character
# from data or an escape is then not checked, and a line says so.
probe=
reported=
if ! a2b=$(PRESS_IN_CHECK=1 PRESS_STAMP_AS="$pdf" sh "$press_root/tools/stamp.sh" "$src" "$tmp/a2b.pdf" \
        "$@" --input press-scans=hidden --pdf-standard a-2b --diagnostic-format short 2>&1); then
    errs=$(printf '%s\n' "$a2b" | grep -E ': error: ' || true)
    refused_re="PDF/A-2b error: the text \`\".*\"\` could not be displayed with font "
    boxes=$(printf '%s\n' "$errs" | grep -E "$refused_re" | sed \
        's/^\(.*\): error: PDF\/A-2b error: the text `"\(.*\)"` could not be displayed with font .*$/\2	\1/' || true)
    other=$(printf '%s\n' "$errs" | grep -vE "$refused_re" || true)
    [ -n "$errs" ] || other=$(printf '%s\n' "${a2b:-it failed without a word}" | head -3)
    if [ -n "$boxes" ]; then
        while IFS='	' read -r ch at; do
            echo "press: $pdf is MISSING a character no face draws: $ch ($at)" >&2
            reported="$reported<$ch>"
        done <<EOF
$boxes
EOF
        found glyphs
    fi
    if [ -n "$other" ]; then
        echo "press: $pdf does not compile as PDF/A-2b, so a character from data or an escape is not" >&2
        echo "       checked for a glyph; those typed in its sources are —" >&2
        printf '%s\n' "$other" | sed 's/^/  /' >&2
        probe=1
    fi
fi
# The probe, where the PDF/A compile could not finish.
#
# (*UTF) forces PCRE to match characters rather than bytes. Without it the class
# is byte-oriented under a non-UTF-8 locale, so every multi-byte character is split
# into its bytes and each byte is probed as though it were a character — none of
# which render, so a clean document reports one false missing glyph per byte.
#
# The verb rather than LC_ALL=C.UTF-8 on purpose: the locale must exist to take
# effect, macOS has no C.UTF-8, and glibc falls back to C *silently* when a locale
# is missing. That reintroduces the bug while the check reports success, which is
# the one failure mode this check exists to prevent. The verb needs nothing from
# the environment; the guard above is what makes its absence loud.
#
# `|| true` stays: grep exits 1 on a document with no non-ASCII characters at all,
# which is a clean result, not an error. Exit 2 is what would matter here, and the
# guard has already ruled out the only way to provoke it.
#
# \p{Z} and \p{Cf} are dropped because only a character that HAS a glyph can be
# missing one. Space separators and format characters are absence by design, and
# pdftotext gives back a plain space for U+00A0, so probing them fails a document
# that is correct. Stray invisible characters in source are a real concern and a
# different one; the check that owns that concern should own it. The characters come from
# the document's own sources, listed above.
#
# Comments never reach the page, so their characters are not probed: a // comment that starts
# a line or follows a space, and a /* */ comment over any number of lines. A // inside a URL
# (https://) follows no space and stays. Text in a raw block that holds " //" loses what
# follows, a rare miss taken over the false findings a comment's characters gave. A string
# the document never places is still read; a document that keeps one accepts glyphs.
uncommented() {
    awk '{
        s = $0; out = ""
        while (length(s) > 0) {
            if (inblock) {
                e = index(s, "*/")
                if (!e) { s = ""; break }
                s = substr(s, e + 2); inblock = 0
                continue
            }
            b = index(s, "/*"); lc = 0
            if (substr(s, 1, 2) == "//") lc = 1
            else if (match(s, /[ \t]\/\//)) lc = RSTART + 1
            if (lc && (!b || lc < b)) { out = out substr(s, 1, lc - 1); break }
            if (b) { out = out substr(s, 1, b - 1); s = substr(s, b + 2); inblock = 1; continue }
            out = out s; s = ""
        }
        print out
    }' "$1"
}
chars=
[ -z "$probe" ] || chars=$(while IFS= read -r f; do uncommented "$f"; done < "$tmp/sources" \
        | "$GREP" -oP '(*UTF)[^\x00-\x7F]' \
        | grep -vP '(*UTF)^[\p{Z}\p{Cf}]$' \
        | sort -u || true)
if [ -n "$chars" ]; then
    fontdir="$press_root/fonts"
    typst fonts --ignore-system-fonts | sort > "$tmp/embedded"
    typst fonts --font-path "$fontdir" ${own:+--font-path "$own"} --ignore-system-fonts | sort > "$tmp/all"
    fams=$(comm -13 "$tmp/embedded" "$tmp/all" | sed 's/.*/"&"/' | paste -sd, -)
    for ch in $chars; do
        case $reported in *"<$ch>"*) continue ;; esac
        printf '#set page(width: 6cm, height: 2cm)\n#set text(font: (%s))\nX%sX\n' "$fams" "$ch" > "$tmp/probe.typ"
        typst compile --root "$tmp" --font-path "$fontdir" ${own:+--font-path "$own"} --ignore-system-fonts \
            "$tmp/probe.typ" "$tmp/probe.pdf" 2>/dev/null || true
        if ! "$PDFTOTEXT" "$tmp/probe.pdf" - 2>/dev/null | grep -qF "$ch"; then
            echo "press: $pdf is MISSING a character present in the source: $ch" >&2
            found glyphs
        fi
    done
fi
# A build's stdout is its one status line, so only check says clean.
for p in $accepted; do
    r=$(awk -F '\t' -v p="$p" '$1 == p { print $2; exit }' "$tmp/reasons")
    case " $hit " in
        *" $p "*) echo "press: $pdf: the $p findings above are accepted — $r" >&2 ;;
        *) case " $skipped " in
               *" $p "*) ;;
               *) echo "press: $src accepts $p, but there is no $p finding; remove the line, or it" >&2
                  echo "       hides the next one" >&2
                  rc=1 ;;
           esac ;;
    esac
done
if [ "$rc" -eq 0 ] && [ -z "$optional" ]; then
    if [ -z "$hit" ]; then echo "press: $pdf clean"; else echo "press: $pdf passes, with its accepted findings"; fi
fi
# For stamp.sh's build record: the audit ran every pass and passed. A build whose audit skipped
# anything is not recorded, so the next build audits again once the tools are there.
if [ "$rc" -eq 0 ] && [ -z "$skipped" ] && [ -n "${PRESS_AUDIT_RAN:-}" ]; then : > "$PRESS_AUDIT_RAN"; fi
exit "$rc"
