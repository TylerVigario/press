#!/bin/sh
# item-count.sh — the audit counts an open item once, however many times it prints, and never
# leaves one out.
#
#   sh .github/item-count.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler.
# .github/item-count.typ holds a document for each case below, which prints an item again in a
# contents list, in a table's repeated head or foot, in every page's header or footer, or in a
# part of press that prints a title, a section, a writer or a date again. Each must build with no
# warning, on as many pages as the case says, so its items do print again, and the build must
# count its open items and its estimates as the case says: that many, or with a +, no fewer,
# where typst does not say which prints of a head are the same one's.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "item-count: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# count <case> <pages> <open items> <estimates>
count() {
    # With no poppler named, the build counts what its document marks and skips the page passes.
    PRESS_PDFTOTEXT=/nonexistent/pdftotext sh tools/stamp.sh .github/item-count.typ \
        "$tmp/$1.pdf" --root . --font-path fonts --ignore-system-fonts --input case="$1" \
        > "$tmp/out" 2>&1 || { cat "$tmp/out" >&2; fail "$1 does not build"; }
    ! grep -q '^warning' "$tmp/out" || { cat "$tmp/out" >&2; fail "$1 builds with a warning"; }
    pages=$(pdfinfo "$tmp/$1.pdf" | sed -n 's/^Pages: *//p')
    [ "$pages" -eq "$2" ] || fail "$1 has $pages pages, not $2"
    open=$(sed -n 's/^press: .* has \([0-9]*\) open items* for .*/\1/p' "$tmp/out")
    est=$(sed -n 's/^press: .* prints \([0-9]*\) estimates*, .*/\1/p' "$tmp/out")
    open=${open:-0} est=${est:-0}
    case $3 in
        *+) [ "$open" -ge "${3%+}" ] || fail "$1: $open open items are counted, and it has ${3%+}" ;;
        *) [ "$open" -eq "$3" ] || fail "$1: $open open items are counted, and it has $3" ;;
    esac
    [ "$est" -eq "$4" ] || fail "$1: $est estimates are counted, and it has $4"
    echo "item-count: $1, on $pages pages: $open open items, $est estimates"
}

count lists 1 3 1
count sheet 3 5 1
count pages 5 2 1
count columns 4 3 0
count table 3 3 0
count once 3 4 0
count filled 3 2 0
count page 3 3 1
count title-block 5 3 0
count forms 2 1 0
count footer 3 4 0
count section 3 4 0
count letter 5 2 0
count writer 2 1 0
count same 1 2 2
count heads 7 3+ 0
count lower 4 3+ 0
count heading 6 1+ 0
