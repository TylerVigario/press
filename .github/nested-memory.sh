#!/bin/sh
# nested-memory.sh — parts three and four deep in others build in a gigabyte of memory.
#
#   sh .github/nested-memory.sh
#
# Run by CI on press's typst and on the oldest toolchain. A part that fits a page, but not under the
# titles of those round it, was kept whole on typst's first pass, when press knows of no title yet.
# typst then left each title a page of its own, and set all that was under it over again for each:
# one unit of 640 words in three decisions took 2.5 GB, and three in three did not build in 14.
# It sets a block with no width of its own a second time besides, where its pages come out of two
# widths, and each part round that doubled it. This builds each case of .github/nested-memory.typ
# with a gigabyte to take, where each needs half of that at most, and fails on one that typst stops
# for want of memory, or that it does not settle.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "nested-memory: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

doc=.github/nested-memory.typ
cases=$(typst eval --root . --font-path fonts --ignore-system-fonts --in "$doc" \
    'query(<cases>).first().value.join(" ")' | tr -d '"')
[ -n "$cases" ] || fail "$doc names no case"

rc=0
for case in $cases; do
    # One that runs out is stopped there, and leaves no core dump.
    if prlimit --as=1000000000 --core=0 typst compile --root . --font-path fonts \
        --ignore-system-fonts --input "case=$case" "$doc" "$tmp/$case.pdf" 2> "$tmp/log" \
        && [ ! -s "$tmp/log" ]; then
        echo "  $case: built"
    else
        echo "  $case: $(head -n 1 "$tmp/log")" >&2
        rc=1
    fi
done
[ "$rc" -eq 0 ] || fail "a part deep in others takes more memory than its pages need"
echo "nested-memory: parts three and four deep in others build in a gigabyte of memory"
