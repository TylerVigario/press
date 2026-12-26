#!/bin/sh
# repo-fonts.sh — a repository's own fonts, in the folder its .press.toml names, reach every build
# and pass its audit, and no other font does.
#
#   sh .github/repo-fonts.sh
#
# Run by CI on press's typst and on the oldest toolchain, with poppler and a Python. A scratch
# repository holds a copy of the kit under third_party/press, as the README installs it, and a
# folder with two families press does not have, press's faces under other names in files named
# for neither: Sample Display, regular, bold, condensed and italic, which draws 漢 too, as no face
# of press's or typst's does, and Sample Marks, which draws no letter. Its document sets its title
# in the one and a line in every face of both:
#
#   · with no .press.toml the build fails, and so does the audit given the folder as a flag alone;
#   · with it, build.sh, build.sh --check, all.sh, stamp.sh and watch.sh each give every compile and
#     query of the document the folder, once and after press's: a typst first on PATH writes down
#     each call; and the page is set in those faces and passes the audit;
#   · stamp.sh gives it beside the paths in TYPST_FONT_PATHS, too, where its flags name none;
#   · 漢 is no missing character, by the audit's PDF/A copy, and by its probe where a PDF placed in
#     the page stops that copy;
#   · a character drawn from typst's own fonts still fails;
#   · a font changed in the folder is a new build, never a cached one, whatever its name's case;
#   · a face the folder holds under the name of one of press's leaves press's drawn;
#   · a path from outside the repository, up through .., to nothing, to the root itself or through
#     a link out stops each tool before it runs typst, naming the file.
set -eu
cd "$(dirname "$0")/.."

fail() { echo "repo-fonts: $*" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
py=${PRESS_PYTHON:-python3}

repo=$tmp/repo
# A name a shell would split or end a quote at, as a folder's can be.
own="brand's own/faces"
mkdir -p "$repo/third_party/press" "$repo/docs" "$repo/$own" "$tmp/bin" "$tmp/outside"
cp -R lib.typ lib press.toml printers.csv template calibration.typ fonts tools "$repo/third_party/press/"

# face <source> <file> <family> <PostScript name> <weight> <width>: the source under another name,
# at the weight and the width given, as OS/2 counts them, drawing 漢 with its H if it has one.
cat > "$tmp/face.py" <<'PY'
import struct, sys

src, dst, family, ps, weight, width = sys.argv[1:]
data = open(src, "rb").read()
count = struct.unpack(">H", data[4:6])[0]
tables = {}
for i in range(count):
    tag, _, at, size = struct.unpack(">4sIII", data[12 + 16 * i:28 + 16 * i])
    tables[tag] = data[at:at + size]

# The names a font goes by: family, style, full name and PostScript name, as Windows encodes them.
records, text = b"", b""
for ident, name in ((1, family), (2, "Regular"), (4, family), (6, ps)):
    name = name.encode("utf-16-be")
    records += struct.pack(">HHHHHH", 3, 1, 0x409, ident, len(name), len(text))
    text += name
tables[b"name"] = struct.pack(">HHH", 0, 4, 6 + len(records)) + records + text

# The characters it draws, from its table of every character (format 12), and one more.
cmap = tables[b"cmap"]
for i in range(struct.unpack(">H", cmap[2:4])[0]):
    at = struct.unpack(">I", cmap[8 + 8 * i:12 + 8 * i])[0]
    if struct.unpack(">H", cmap[at:at + 2])[0] == 12:
        break
else:
    sys.exit(f"{src} has no table of every character")
n = struct.unpack(">I", cmap[at + 12:at + 16])[0]
groups = [struct.unpack(">III", cmap[at + 16 + 12 * i:at + 28 + 12 * i]) for i in range(n)]
h = [glyph + ord("H") - first for first, last, glyph in groups if first <= ord("H") <= last]
groups = sorted(groups + [(ord("漢"), ord("漢"), glyph) for glyph in h])
tables[b"cmap"] = (struct.pack(">HHHHI", 0, 1, 3, 10, 12)
                   + struct.pack(">HHIII", 12, 0, 16 + 12 * len(groups), 0, len(groups))
                   + b"".join(struct.pack(">III", *g) for g in groups))
os2 = tables[b"OS/2"]
tables[b"OS/2"] = os2[:4] + struct.pack(">HH", int(weight), int(width)) + os2[8:]

head, body = data[:12], b""
for tag in sorted(tables):
    table = tables[tag]
    head += struct.pack(">4sIII", tag, 0, 12 + 16 * count + len(body), len(table))
    body += table + b"\0" * (-len(table) % 4)
open(dst, "wb").write(head + body)
PY
# Made beside and moved into place: Git for Windows' sh gives Python a path of its own as Windows
# writes it, but not one with a ' in it.
face() {
    "$py" "$tmp/face.py" "$1" "$tmp/face.ttf" "$3" "$4" "$5" "$6" && mv "$tmp/face.ttf" "$2" \
        || fail "could not make $2"
}
face fonts/NotoSans-Bold.ttf "$repo/$own/one.ttf" "Sample Display" SampleDisplay-Regular 400 5
face fonts/NotoSans-Bold.ttf "$repo/$own/two.ttf" "Sample Display" SampleDisplay-Bold 700 5
face fonts/NotoSans-Bold.ttf "$repo/$own/three.ttf" "Sample Display" SampleDisplay-Condensed 400 3
face fonts/NotoSans-Italic.ttf "$repo/$own/four.ttf" "Sample Display" SampleDisplay-Italic 400 5
face fonts/NotoSansSymbols2-Regular.ttf "$repo/$own/five.ttf" "Sample Marks" SampleMarks-Regular 400 5
cp "$repo/$own/one.ttf" "$tmp/outside/"

# An open item, so the audit's query of the document runs too.
cat > "$repo/docs/note.typ" <<'TYP'
#import "/third_party/press/lib.typ": *
#show: brief.with(title: [Note], author: "Sam Example",
  title-block: title-block.with(face: ("Sample Display", ..face-display)))

#let own = text.with(font: "Sample Display")
Words in press's faces, #own[regular], #own(weight: 700)[bold], #own(stretch: 75%)[condensed],
#own(style: "italic")[italic], #text(font: "Sample Marks")[✓] and 漢.

#unsourced[A part number.]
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
press=third_party/press
flags="--root . --font-path $press/fonts --ignore-system-fonts"

# run <command...>: its output, in $out, and its status, in $s; $tmp/calls starts empty.
run() {
    : > "$tmp/calls"
    s=0
    out=$("$@" 2>&1) || s=$?
}
bad() { printf '%s\n' "$out" >&2; fail "$*"; }
says() { case $out in *"$1"*) ;; *) bad "$2" ;; esac; }
# given <what> <least>: at least that many calls read a document, and each was given the folder
# once, after press's.
given() {
    n=$(wc -l < "$tmp/calls" | tr -d ' ')
    [ "$n" -ge "$2" ] || { cat "$tmp/calls" >&2; bad "$1 ran typst on a document $n times, not $2 or more"; }
    if ! awk -v own="|--font-path|$own|" -v kit="$press/fonts" '
            { at = index($0, own); if (!at || index(substr($0, at + 1), own) || index($0, kit) > at) { print; bad = 1 } }
            END { exit bad }' "$tmp/calls" >&2; then
        fail "$1 ran typst as above, not given $own once and after press's fonts"
    fi
    echo "repo-fonts: $1 gives the folder to each of its $n runs of typst"
}
# drawn <pdf>: it is set in each of the repository's faces.
drawn() {
    pdffonts "$1" > "$tmp/drawn"
    for f in SampleDisplay-Regular SampleDisplay-Bold SampleDisplay-Condensed SampleDisplay-Italic \
            SampleMarks-Regular; do
        grep -q "+$f" "$tmp/drawn" || { cat "$tmp/drawn" >&2; fail "$1 is set in no $f"; }
    done
}

run sh "$press/tools/build.sh" docs/note.typ
[ "$s" -ne 0 ] || bad "the document built with no folder named, so this check proves nothing"
says "unknown font family: sample display" "a build with no folder named failed for another reason"
# shellcheck disable=SC2086  # $flags is flags
run sh "$press/tools/check.sh" docs/note.typ print/docs/note.pdf "$press" $flags --font-path "$own"
[ "$s" -ne 0 ] || bad "the audit passed a face no .press.toml names"
says "  SampleDisplay-Regular" "the audit did not name the face no .press.toml names"
echo "repo-fonts: a face no .press.toml names fails the build, and the audit"

printf '# press\r\nfonts = "%s"\r\n' "$own" > .press.toml
run sh "$press/tools/build.sh" docs/note.typ
[ "$s" -eq 0 ] || bad "a build with the folder named failed"
# The build, then the audit's query and its copy as PDF/A.
given build.sh 3
drawn print/docs/note.pdf
run sh "$press/tools/build.sh" docs/note.typ
says ": cached, " "a second build was not cached"
run sh "$press/tools/build.sh" --check docs/note.typ
[ "$s" -eq 0 ] || bad "build.sh --check, with the folder named, failed"
given "build.sh --check" 3
rm -rf print
run sh "$press/tools/all.sh"
[ "$s" -eq 0 ] || bad "all.sh, with the folder named, failed"
given all.sh 6
drawn print/docs/other.pdf
run sh "$press/tools/watch.sh" docs/note.typ
[ "$s" -eq 0 ] || bad "watch.sh, with the folder named, failed"
given watch.sh 1
# shellcheck disable=SC2086  # $flags is flags
run sh "$press/tools/stamp.sh" docs/note.typ print/stamp.pdf $flags
[ "$s" -eq 0 ] || bad "stamp.sh, with the folder named, failed"
given stamp.sh 3
drawn print/stamp.pdf
run env TYPST_ROOT=. TYPST_FONT_PATHS="$press/fonts" TYPST_IGNORE_SYSTEM_FONTS=true \
    sh "$press/tools/stamp.sh" docs/note.typ print/env.pdf
[ "$s" -eq 0 ] || bad "stamp.sh, given press's fonts by TYPST_FONT_PATHS, failed"
given "stamp.sh, with TYPST_FONT_PATHS," 3
drawn print/env.pdf

# A PDF placed without scan() stops the PDF/A copy, so the characters typed are probed instead.
printf '#set page(width: 2cm, height: 2cm)\n#square()\n' > blank.typ
"$real" compile blank.typ docs/blank.pdf
cat > docs/placed.typ <<'TYP'
#import "/third_party/press/lib.typ": *
#show: brief.with(title: [Placed], author: "Sam Example")
#image("blank.pdf", width: 2cm)
A character of its own, 漢.
TYP
run sh "$press/tools/build.sh" docs/placed.typ
[ "$s" -eq 0 ] || bad "a character the repository's face draws failed the audit's probe"
says "does not compile as PDF/A-2b" "a PDF placed in the page did not send the audit to its probe"
mv .press.toml off.toml
run sh "$press/tools/build.sh" docs/placed.typ
says "MISSING a character no face draws: 漢" "some other face draws 漢, so it proves nothing"
mv off.toml .press.toml
echo "repo-fonts: a character only the repository's face draws is not missing, and is without it"

cat > docs/gear.typ <<'TYP'
#import "/third_party/press/lib.typ": *
#show: brief.with(title: [Gear], author: "Sam Example",
  title-block: title-block.with(face: ("Sample Display", ..face-display)))
A gear ⚙ press has no face for.
TYP
run sh "$press/tools/build.sh" docs/gear.typ
[ "$s" -ne 0 ] || bad "a character drawn from typst's own fonts passed the audit"
says "  DejaVuSansMono" "the audit did not name the typst font a character was drawn from"
! printf '%s\n' "$out" | grep -q '^  Sample' || bad "the audit named the repository's own face too"
echo "repo-fonts: a character drawn from typst's own fonts still fails"

mv "$own/one.ttf" "$own/ONE.TTF"
run sh "$press/tools/build.sh" docs/note.typ
[ "$s" -eq 0 ] || bad "a build with the font's name in capitals failed"
drawn print/docs/note.pdf
face "$press/fonts/NotoSans-Regular.ttf" "$own/ONE.TTF" "Sample Display" SampleDisplay-Regular 400 5
run sh "$press/tools/build.sh" docs/note.typ
says ": changed, " "a font changed in the folder did not change the page"
echo "repo-fonts: a font changed in the folder is built, not cached"

cat > docs/plain.typ <<'TYP'
#import "/third_party/press/lib.typ": *
#show: brief.with(title: [Plain], author: "Sam Example")
Words in press's faces.
TYP
mv .press.toml off.toml
run sh "$press/tools/build.sh" docs/plain.typ
[ "$s" -eq 0 ] || bad "a document in press's faces failed with no folder named"
cp print/docs/plain.pdf "$tmp/plain.pdf"
mv off.toml .press.toml
face "$press/fonts/NotoSans-Bold.ttf" "$own/regular.ttf" "Noto Sans" NotoSans-Regular 400 5
run sh "$press/tools/build.sh" docs/plain.typ
says ": unchanged, " "a folder holding another Noto Sans changed a page set in press's"
cmp -s print/docs/plain.pdf "$tmp/plain.pdf" || fail "a folder holding another Noto Sans changed the PDF"
rm "$own/regular.ttf"
echo "repo-fonts: press's own face is the one drawn where the folder holds another by its name"

# refused <what> <folder>: each tool fails, naming the file, before it runs typst on a document.
refused() {
    printf 'fonts = "%s"\n' "$2" > .press.toml
    rm -rf print
    for t in build.sh "build.sh --check" all.sh watch.sh; do
        d=docs/note.typ
        [ "$t" != all.sh ] || d=docs
        # shellcheck disable=SC2086  # $t is a tool and its option
        run sh "$press/tools/"$t "$d"
        [ "$s" -ne 0 ] || bad "$t took a folder $1"
        says ".press.toml's fonts names no folder inside the repository: " \
            "$t refused a folder $1 without naming .press.toml"
        [ ! -s "$tmp/calls" ] && [ ! -e print ] || bad "$t refused a folder $1 after it built something"
    done
    echo "repo-fonts: a folder $1 is refused"
}
refused "given from the machine's root" "$tmp/outside"
refused "that is there, with a / before it" "/$own"
refused "given from this machine's root, though inside" "$repo/$own"
refused "outside the repository" ../outside
refused "reached through .." "docs/../../repo/$own"
refused "that is not there" fonts
refused "that is the repository itself" .
refused "with a drive's letter" "C:/fonts"
ln -s "$tmp/outside" linked
# Git for Windows' ln copies the folder where it may not link.
if [ -L linked ]; then refused "linked from outside the repository" linked; fi
