#!/bin/sh
# sheet-work.sh — a sheet is not measured over again for each part round it.
#
#   sh .github/sheet-work.sh
#
# Run by CI on press's typst and on the oldest toolchain. To level its columns a sheet measures
# each of its rows, and a unit or a group of units round it measures what it holds. Each cell once
# measured itself in every one of those as well, to see whether a page could hold it, and a sheet
# in a unit in a group took ten times as long to build as in one column on the page. And each part
# measures what it holds before it draws it, and each part in it once did both again: a sheet of 48
# rows with notes was set three or four times more for each part round it, and four deep took 2.7
# GB where 1 GB does. A callout says how tall it is only where a part round it asks, or the sheet
# in it is set again to find out. This compiles .github/sheet-work.typ and counts, in typst's own
# record of the build, how often it calls layout() and how many tables it sets, for each row of the
# sheets. A count is the same on every machine, as a time is not. A typst that counts otherwise
# fails here: check that sheets build as fast as they did, then set the limits to what it counts.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "sheet-work: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

for where in page unit callout group nested; do
    typst compile --root . --font-path fonts --ignore-system-fonts --input "where=$where" \
        --timings "$tmp/$where.json" .github/sheet-work.typ "$tmp/$where.pdf"
done
python3 - "$tmp" <<'PY' || fail "a sheet is laid out more often than it needs to be"
import collections, json, sys

ROWS = 4 * 12
over = False
for where, layouts, tables in (("page", 12, 3), ("unit", 8, 8), ("callout", 12, 3),
                              ("group", 8, 11), ("nested", 8, 5)):
    with open(f"{sys.argv[1]}/{where}.json") as f:
        n = collections.Counter(e["name"] for e in json.load(f) if e["ph"] == "B")
    for what, name, most in (("layout() calls", "layout", layouts),
                             ("tables", "layout_table", tables)):
        each = n[name] / ROWS
        if not 0 < each <= most:
            over = True
        print(f"  {where}: {each:.1f} {what} a row, {most} at most")
sys.exit(over)
PY
echo "sheet-work: a sheet is not measured over again for each part round it"
