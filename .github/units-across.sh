#!/bin/sh
# units-across.sh — units(across:) sets its units in that many columns, under "stacks" split where
# the tallest is the shortest it can be and the columns most nearly level.
#
#   sh .github/units-across.sh
#
# Run by CI on press's typst and on the oldest toolchain. .github/units-across.typ sets groups in
# one to five columns, and compiling asserts where each unit is: every split is compared with every
# other way to split the group. It asserts the rows of "grid" in three columns too, and units after
# one taller than a column on the page it starts on, split between the columns that are left, and
# that what follows a group starts on the page the group ends on. A pack or a number of columns
# units() has not must stop the build with a message that names it.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "units-across: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

build() {
    typst compile --root . --font-path fonts --ignore-system-fonts "$@" "$tmp/out.pdf" 2> "$tmp/log"
}
for case in split grid tall after; do
    build --input "case=$case" .github/units-across.typ && [ ! -s "$tmp/log" ] ||
        { cat "$tmp/log" >&2; fail "$case does not build, or builds with a warning"; }
done
# refused <arguments> <words>: units(<arguments>) stops the build, and says so in those words.
refused() {
    printf '#import "/lib.typ": *\n#units(%s, [One], [Two])\n' "$1" |
        build - && fail "units($1) builds"
    grep -qF "$2" "$tmp/log" || { cat "$tmp/log" >&2; fail "units($1) does not say: $2"; }
}
refused 'pack: "single"' 'units(pack: "single") is units(across: 1)'
refused 'pack: "stack"' 'units(pack:) expects "stacks" or "grid"; got "stack"'
refused 'pack: 3' 'units(pack:) expects "stacks" or "grid"; got 3'
refused 'across: 0' 'units(across:) takes a number of columns, 1 or more; got 0'
refused 'across: 2.5' 'units(across:) takes a number of columns, 1 or more; got 2.5'
echo "units-across: units sit in as many columns as across says, split where they are most level"
