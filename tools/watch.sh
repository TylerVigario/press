#!/bin/sh
# watch.sh — recompile one document on every save, to print/<same path>.watch.pdf
#
# Run from the project root, by whatever runs the repo's builds; press.just's `watch` is this:
#
#   sh third_party/press/tools/watch.sh docs/guide.typ
#   sh third_party/press/tools/watch.sh --input version=1.4.0 docs/guide.typ
#
# --input key=value, given once for each, is an input the document reads, as build.sh gives it
# (inputs.sh). The fonts are press's and the folder of them .press.toml names, as in a build
# (settings.sh).
#
# A preview, beside the PDF build.sh makes rather than over it. typst watch passes no stamp, so
# writing over print/<doc>.pdf would leave a PDF whose date stamp.sh cannot read, and the next
# build would re-stamp a page that never changed, saying "reprint" about it. The preview's
# footer says it is not stamped; build.sh makes the copy to print. It is not audited.
set -eu

usage() { echo "usage: sh <press>/tools/watch.sh [--input <key=value>]... <doc.typ>" >&2; exit 2; }
press=$(dirname "$(dirname "$0")")
# shellcheck source=tools/inputs.sh
. "$press/tools/inputs.sh"
# shellcheck source=tools/settings.sh
. "$press/tools/settings.sh"
while [ $# -gt 0 ]; do
    case $1 in
        --input) [ $# -ge 2 ] || usage; take_input "$2"; shift 2 ;;
        --input=*) take_input "${1#--input=}"; shift ;;
        -*) echo "press: watch.sh has no option $1" >&2; usage ;;
        *) break ;;
    esac
done
[ $# -eq 1 ] || usage
src=$(printf '%s' "$1" | tr '\\' '/')
src=${src#./}
case $src in
    *.typ) ;;
    *) echo "press: $1 is not a .typ file" >&2; exit 1 ;;
esac
pdf="print/${src%.typ}.watch.pdf"
set -- --root . --font-path "$press/fonts" --ignore-system-fonts
own_fonts "$@" || exit 1
eval "set -- \"\$@\" $own_flags"
mkdir -p "$(dirname "$pdf")"
with_inputs exec typst watch "$@" "$src" "$pdf"
