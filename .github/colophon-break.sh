#!/bin/sh
# colophon-break.sh — a colophon's hairline never ends a page apart from its words.
#
#   sh .github/colophon-break.sh
#
# Run by CI on press's typst and on the oldest toolchain. A colophon is a hairline and the words
# under it, and the hairline is a sticky block, which typst keeps with what follows it.
# .github/colophon-break.typ starts a colophon where its hairline fits at the foot of a page and
# its first line does not. The hairline is not text, so the probe is drawn twice, once with a page
# break before the colophon, and each page must come out the same: it left nothing behind.
# Its spacer is sized by hand, so both are drawn again against a copy of lib with no block
# sticky, where the hairline must be left behind: else the spacer no longer sets the colophon
# where it can, and the check would pass whether the hairline is sticky or not.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "colophon-break: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# The same probe against a copy of lib whose blocks are none of them sticky.
mkdir -p "$tmp/unstuck/.github"
cp -R lib lib.typ press.toml printers.csv "$tmp/unstuck/"
cp .github/colophon-break.typ "$tmp/unstuck/.github/"
grep -q 'sticky: true' "$tmp"/unstuck/lib/*.typ || fail "lib has no sticky: true to take out"
for f in "$tmp"/unstuck/lib/*.typ; do
    sed 's/sticky: true/sticky: false/g' "$f" > "$f.new" && mv "$f.new" "$f"
done
for at in no yes; do
    mkdir "$tmp/$at" "$tmp/unstuck-$at"
    typst compile --root . --font-path fonts --ignore-system-fonts --input "break=$at" \
        .github/colophon-break.typ "$tmp/$at/{p}.png"
    typst compile --root "$tmp/unstuck" --font-path fonts --ignore-system-fonts \
        --input "break=$at" "$tmp/unstuck/.github/colophon-break.typ" "$tmp/unstuck-$at/{p}.png"
done
! cmp -s "$tmp/unstuck-no/1.png" "$tmp/unstuck-yes/1.png" || fail "with no block sticky, the" \
    "colophon's hairline still opens page 2 with its words: the spacer no longer sets it at a" \
    "page's foot; resize it"
[ -f "$tmp/no/2.png" ] && [ ! -f "$tmp/no/3.png" ] || fail "the probe should print on 2 pages"
for page in 1 2; do
    cmp -s "$tmp/no/$page.png" "$tmp/yes/$page.png" ||
        fail "page $page differs from the colophon set after a page break: its hairline ends page 1"
done
echo "colophon-break: a colophon's hairline stays on the page with its words"
