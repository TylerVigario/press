#!/bin/sh
# inputs.sh — a build hands a document its inputs, typst's --input, and refuses an option it does
# not take.
#
#   sh .github/inputs.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler. A scratch repository holds
# a copy of the kit under third_party/press, as the README installs it, and a document that does
# not compile without its input, version, which it prints:
#
#   · build.sh prints the value it is given, spaces, quotes, a path and a line break among it;
#   · every compile and query of the document, the audit's too, is given it, by build.sh,
#     build.sh --check, all.sh and watch.sh: a typst first on PATH writes down each call;
#   · the same value again is cached, another is built and stamps the page anew, and one the
#     document does not print is built and leaves the page its stamp;
#   · an input with no key or no =, one named press-…, and an option a tool does not have each
#     stop it, with nothing built.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "inputs: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

repo=$tmp/repo
mkdir -p "$repo/third_party/press" "$repo/docs" "$tmp/bin"
cp -R lib.typ lib press.toml printers.csv template calibration.typ fonts tools "$repo/third_party/press/"
# Code and an open item, so the audit's query of the document runs too.
cat > "$repo/docs/note.typ" <<'TYP'
#import "/third_party/press/lib.typ": *
#show: brief.with(title: [Note], author: "Sam Example")

Version #sys.inputs.version end.

#unsourced[A part number.]

```sh
true
```
TYP
sed 's/\[Note\]/[Other]/' "$repo/docs/note.typ" > "$repo/docs/other.typ"

# A typst that writes down the arguments of each call that reads a document, one call to a line,
# then runs the real one; watch, which would not return, it only writes down.
real=$(command -v typst)
cat > "$tmp/bin/typst" <<SH
#!/bin/sh
case \${1:-} in
    compile | query | eval | watch)
        case " \$* " in *"docs/"*) { printf '%s|' "\$@" | tr '\n' ' '; echo; } >> "$tmp/calls" ;; esac ;;
esac
[ "\${1:-}" != watch ] || exit 0
exec "$real" "\$@"
SH
chmod +x "$tmp/bin/typst"
PATH=$tmp/bin:$PATH
export PATH
cd "$repo"
tools=third_party/press/tools

# run <tool> <arguments...>: its output, in $out, and its status, in $s; $tmp/calls starts empty.
run() {
    tool=$1; shift
    : > "$tmp/calls"
    s=0
    out=$(sh "$tools/$tool" "$@" 2>&1) || s=$?
}
bad() { printf '%s\n' "$out" >&2; fail "$*"; }
# given <what> <least>: at least that many calls read a document, and each was given the input.
given() {
    n=$(wc -l < "$tmp/calls" | tr -d ' ')
    [ "$n" -ge "$2" ] || { cat "$tmp/calls" >&2; bad "$1 ran typst on a document $n times, not $2 or more"; }
    if grep -v '|--input=version=' "$tmp/calls" >&2; then fail "$1 ran typst as above, without the input"; fi
    echo "inputs: $1 gives the input to each of its $n runs of typst"
}
# prints <pdf> <text>: the PDF's words, on one line, hold that text.
prints() {
    words=$(pdftotext "$1" - | tr -s ' \n\f' '   ')
    case $words in *"$2"*) ;; *) fail "$1 does not print: $2, but: $words" ;; esac
}

run build.sh docs/note.typ
[ "$s" -ne 0 ] || bad "the document built without its input, so this check proves nothing"

run build.sh --input version=1.4.0 docs/note.typ
[ "$s" -eq 0 ] || bad "a build given its input failed"
prints print/docs/note.pdf "Version 1.4.0 end."
# The build, then the audit's query and its copy as PDF/A.
given build.sh 3

run build.sh --input version=1.4.0 docs/note.typ
case $out in *": cached, "*) ;; *) bad "the same input again was not cached" ;; esac
run build.sh --input version=1.4.0 --input unread=1 docs/note.typ
case $out in *": unchanged, "*) ;; *) bad "an input the document does not print did not leave the page unchanged" ;; esac
# One input whose value reads as the two just given: another build, not the record's.
run build.sh --input "version=1.4.0 --input=unread=1" docs/note.typ
case $out in *": changed, "*) ;; *) bad "another value was not built, and the page stamped, anew" ;; esac
prints print/docs/note.pdf "Version 1.4.0 --input=unread=1 end."
# inputs.sh decides what typst is given, so a change to it is built, as one to stamp.sh is.
echo '# edited' >> "$tools/inputs.sh"
run build.sh --input "version=1.4.0 --input=unread=1" docs/note.typ
case $out in *": unchanged, "*) ;; *) bad "a build after a change to inputs.sh was not made again" ;; esac
echo "inputs: the same input is cached, another is built, and only what the page prints stamps it anew"

value="it's \"2\" \$HOME /docs \\ a
b"
run build.sh "--input=version=$value" docs/note.typ
[ "$s" -eq 0 ] || bad "a build given a value with spaces, quotes and a line break failed"
run build.sh "--input=version=$value" docs/note.typ
case $out in *": cached, "*) ;; *) bad "a value with a line break was not cached" ;; esac
# typst's own comparison, as the page's words would lose the line break.
cat > docs/value.typ <<'TYP'
#import "/third_party/press/lib.typ": *
#show: brief.with(title: [Value], author: "Sam Example")
#assert.eq(sys.inputs.version, read("/value"))
Same.
TYP
printf '%s' "$value" > value
run build.sh "--input=version=$value" docs/value.typ
[ "$s" -eq 0 ] || bad "the document was given another value than build.sh was"
rm docs/value.typ
echo "inputs: a value keeps its spaces, quotes, path and line break"

run build.sh --check --input version=2 docs/note.typ
[ "$s" -eq 0 ] || bad "build.sh --check, given the input, failed"
given "build.sh --check" 3
run all.sh --input version=3 docs
[ "$s" -eq 0 ] || bad "all.sh, given the input, failed"
prints print/docs/note.pdf "Version 3 end."
prints print/docs/other.pdf "Version 3 end."
given all.sh 6
run all.sh --check --input version=3 docs
[ "$s" -eq 0 ] || bad "all.sh --check, given the input, failed"
given "all.sh --check" 6
run watch.sh --input version=4 docs/note.typ
[ "$s" -eq 0 ] || bad "watch.sh, given the input, failed"
given watch.sh 1

# refused <says> <tool> <arguments...>: the tool stops with status 2 and that message, having run
# typst on nothing and built nothing.
refused() {
    says=$1; shift
    rm -rf print
    run "$@"
    [ "$s" -eq 2 ] || bad "$* exited $s, not 2"
    case $out in *"$says"*) ;; *) bad "$* was refused without saying: $says" ;; esac
    [ ! -s "$tmp/calls" ] && [ ! -e print ] || bad "$* was refused after it built something"
}
for t in build.sh all.sh watch.sh; do
    d=docs/note.typ
    [ "$t" != all.sh ] || d=docs
    refused "is press's own" "$t" --input press-scans=hidden "$d"
    refused "is press's own" "$t" --input " press-updated=now" "$d"
    refused "takes key=value" "$t" --input version "$d"
    refused "takes key=value" "$t" --input =1 "$d"
    refused "$t has no option --inputs" "$t" --inputs version=1 "$d"
    refused "usage: " "$t" --input
done
echo "inputs: an input with no key or no =, one named press-… and an unknown option are refused"
