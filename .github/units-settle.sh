#!/bin/sh
# units-settle.sh — a group of units starts on the page its first unit fits on, and settles there,
# with typst's passes to spare.
#
#   sh .github/units-settle.sh
#
# Run by CI on press's typst and on the oldest toolchain. units() lays a group out by the page it
# starts on. Where the first unit did not fit what was left of a page and could break, a group that
# fitted the next page once started on the page before again, and typst went from one to the other
# and gave up, with a warning, which fails a document's audit. A sheet or a group in columns of its
# own, in a unit kept whole, reckoned the unit was its page: its rows ran on past the unit, over
# the footer and off the page, and moved the group again. A unit that holds a contents list, which
# is empty on typst's first pass, was once taken to run past the page it had ended on then, and was
# broken on a page that had room for it. .github/units-settle.typ sets groups of each kind of unit
# at several heights down a page. The build must print no warning, and compiling asserts the page
# each group starts on, and that a unit holds all of what is in it.
#
# typst gives up after five passes, and a document needs some of them for itself, its page numbers
# and its footnotes, so a group is to take as few as it can. A price list as tall as a page once
# took four, and failed its build with a link in it, by what a part made of its place where it had
# none: on the first pass, when nothing has, it was the paper's top corner, where units() found
# more room than a page has and a link took itself to be in the header; and a part in a group had
# none again whenever the group was laid out another way. .github/units-passes.typ is that list,
# and each is set here at a length that one of these moved it on a later pass than it says. One
# that fits a page without its footnotes and not with them moves on the second, since the first is
# the one that finds the notes. One after a unit that holds a note stands as soon as one alone: the
# unit is drawn otherwise once its note is found, and typst, which counts the blocks each line of
# press makes, once took every part after it for another, with no place for a pass. A callout whose
# footnotes send it on finds them without a pass of its own, where one that took its own mark for
# that of a part kept whole in it waited one: .github/callout-passes.typ sets two, and typst's own
# record of the build says how many passes it took. Nor does a label that runs on to another page,
# which says nothing of the room under it, keep a callout from settling.
#
# Nor does a document with a dozen groups, or sheets in columns, that each run past their page. The
# last page of each is split level by where typst put it, so each once ended where it is to end a
# pass after it started there, and with four of them typst gave up. .github/runs-passes.typ sets a
# dozen of each, of both with other parts between, and of groups where one holds a unit taller than
# a page, and six in a table's cell between a head and a foot. It sets one after a group with a
# footnote on its page too, where the part after it was once taken to start too high. And it sets
# two units side by side after three groups, which are to be on one page: a group is split where it
# starts too near a page's foot for all of it, and two that only passed there on their way to the
# next page stayed split, one on each, or went from one page to the other.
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

# passes <rows> <across> <links> <down> <last> [noted]: the last pass that moves anything in the
# list, after a unit with a note where it says so, is <last>, or one before it.
passes() {
    last=$(typst eval --root . --font-path fonts --ignore-system-fonts --input "rows=$1" \
        --input "across=$2" --input "links=$3" --input "down=$4" --input "above=${6:-}" \
        --in .github/units-passes.typ \
        'query(<last>).first().value' 2>/dev/null) || last=
    list="a list of $1 rows, $2 across, a link in every $3, ${4}pt down,"
    [ -z "${6:-}" ] || list="after a unit with a note, $list"
    [ -n "$last" ] || fail "$list does not compile"
    [ "$last" -le "$5" ] || fail "$list moves on pass $last, and is to stand by pass $5"
}
passes 20 1 3 0 1
passes 49 1 3 0 1
passes 47 1 3 0 2
passes 49 1 3 120 2
passes 98 2 1000 120 2
passes 20 1 3 0 1 noted
passes 120 2 1000 120 2 noted

# took <most> <what> <file> [<option>...]: the document settles, in no more than <most> passes.
took() {
    most=$1 what=$2 file=$3
    shift 3
    typst compile --root . --font-path fonts --ignore-system-fonts --timings "$tmp/took.json" "$@" \
        "$file" "$tmp/took.pdf" 2> "$tmp/log" && [ ! -s "$tmp/log" ] || {
        cat "$tmp/log" >&2
        fail "$what: does not build, or does not settle"
    }
    passes=$(python3 - "$tmp/took.json" <<'PY'
import json, sys
with open(sys.argv[1]) as f:
    print(sum(e["name"] == "layout document" and e["ph"] == "B" for e in json.load(f)))
PY
)
    [ "$passes" -le "$most" ] || fail "$what: takes $passes passes, and is to take $most at most"
}
took 3 "two callouts with footnotes" .github/callout-passes.typ
runs=.github/runs-passes.typ
took 3 "twelve groups that run past their page" $runs --input kind=groups
took 3 "twelve sheets in columns that run past their page" $runs --input kind=lists
took 4 "groups and sheets that run past their page, with parts between" $runs --input kind=mixed
took 5 "groups that run past their page, two with a unit taller than one" $runs --input kind=tall
took 5 "groups that run past their page in a table's cell" $runs --input kind=cell
took 5 "a group after one with a footnote on its page" $runs --input kind=noted
for down in 1 8 11 23; do
    took 5 "two units side by side, at length $down," $runs --input kind=pair --input "down=$down"
done
echo "units-settle: a group starts on the page its first unit fits on, and settles"
