#!/bin/sh
# units-settle.sh — a group of units starts on the page its first unit fits on, and settles there.
#
#   sh .github/units-settle.sh
#
# Run by CI on press's typst and on the oldest toolchain. units() lays a group out by the page it
# starts on. Where the first unit did not fit what was left of a page and could break, a group that
# fitted the next page once started on the page before again, and typst went from one to the other
# and gave up, with a warning, which fails a document's audit. A sheet or a group in columns of its
# own, in a unit kept whole, reckoned the unit was its page: its rows ran on past the unit, over
# the footer and off the page, and moved the group again. .github/units-settle.typ sets groups of
# each kind of unit at several heights down a page. The build must print no warning, and compiling
# asserts the page each group starts on, and that a unit holds all of what is in it.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "units-settle: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

typst compile --root . --font-path fonts --ignore-system-fonts .github/units-settle.typ \
    "$tmp/out.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] || {
    cat "$tmp/log" >&2
    fail "a group does not settle, starts on the wrong page, or runs out of a unit"
}
echo "units-settle: a group starts on the page its first unit fits on, and settles there"
