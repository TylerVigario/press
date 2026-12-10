#!/bin/sh
# bundle.sh — build the release bundle: the kit a repo holds, none of press's machinery, and
# the installers that fetch it.
#
#   sh .github/bundle.sh <out dir>
#
# Writes into <out dir>:
#
#   press.tar.gz, press.zip  each holding press/ with exactly the files below;
#   install.sh, install.ps1  the installers, with press.toml's version and their archive's
#                            SHA-256 written in, so each release's installer installs that
#                            release and refuses any other bytes;
#   SHA256SUMS               all four.
#
# The release attaches all five, and the provenance it signs over them; CI builds them on
# every pull request, installs the kit into a scratch repo (.github/bundle-check.sh) and runs
# the installers (.github/install-check.sh).
#
# An ALLOWLIST, not the tree minus exclusions: a file press adds to its own machinery
# (.github/, CLAUDE.md, the changelog) stays out without anyone remembering to leave it out,
# and a file the kit needs is added here on purpose.
#
# Reproducible: every file carries one commit's time, names are sorted, owners zeroed and modes
# set, whatever the umask, and the archives are made by the tools, at the versions, named below,
# so a release's tag always yields the bytes it published, and its sums can be rebuilt and
# compared. The time is the newest commit's that is not a release's own. The release run builds
# the bundle before the forge records its `release:` commit, so a rebuild from the tag skips
# that commit to reach the same time.
set -eu
cd "$(dirname "$0")/.."
# The time comes from the history, so a tree without one, as `git archive` or a release's
# source download gives it, cannot rebuild a release's bytes: it is refused, not dated now.
# A tree inside another repository's checkout is refused too: that history is not its own.
top=$(git rev-parse --show-toplevel 2>/dev/null || true)
[ -n "$top" ] && [ "$(cd "$top" && pwd -P)" = "$(pwd -P)" ] \
    || { echo "bundle: $(pwd) is not a git checkout of press; the bundle's time comes from its" >&2
         echo "        history, so build it from a clone" >&2
         exit 1; }

out=${1:?usage: sh .github/bundle.sh <out dir>}
version=$(sed -n 's/^version *= *"\(.*\)"$/\1/p' press.toml)
[ -n "$version" ] || { echo "bundle: press.toml has no version line" >&2; exit 1; }
kit="lib.typ lib press.toml template calibration.typ fonts tools press.just README.md FONTS.md PRINTERS.md printers.csv LICENSE .gitignore .gitattributes"

# The archives' bytes follow the tools that make them as well as the tree, so the tree names
# each tool by its upstream version and makes them with no other; a distribution's own revision
# of that version is the same version. A rebuild of a release takes the tools its tag's
# bundle.sh names. These are Ubuntu 26.04's, which `ubuntu-latest` is now, and the jobs that
# build the bundle, CI's and the release's, run on `ubuntu-latest`: when GitHub moves the label
# to an image with other versions, this refuses there until they are named here.
bad=
uses() {  # uses <tool> <version> <the version of this system's, empty for none>
    [ "$3" = "$2" ] && return
    echo "bundle: the archives are made with $1 $2, and this system's is" \
         "${3:-not $1, or missing}" >&2
    bad=1
}
uses "GNU tar" 1.35 "$(tar --version 2>/dev/null | sed -n '1s/^tar (GNU tar) //p')"
uses gzip 1.14 "$(gzip --version 2>/dev/null | sed -n '1s/^gzip //p')"
uses Zip 3.0 "$(zip -v 2>/dev/null | sed -n 's/^This is Zip \([^ ]*\) .*/\1/p')"
[ -z "$bad" ] || exit 1

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -p "$tmp/press"
for f in $kit; do
    [ -e "$f" ] || { echo "bundle: $f is in the kit but not in the tree" >&2; exit 1; }
    cp -R "$f" "$tmp/press/"
done
# Leftovers a working tree can hold and a release must not.
find "$tmp/press" -name __pycache__ -prune -exec rm -rf {} +
find "$tmp/press" -name '*.pyc' -exec rm -f {} +
# The modes the archives record, set rather than taken from the umask, which mkdir, cp and the
# checkout before them all apply: every directory 755, every file 644, and a file git keeps
# executable 755, as a umask of 022 gives them.
find "$tmp/press" -type d -exec chmod 755 {} +
find "$tmp/press" -type f -exec chmod 644 {} +
# shellcheck disable=SC2086  # $kit is a list of paths, none with a space
git ls-files -s -- $kit | awk '$1 == "100755" { print $4 }' | while IFS= read -r f; do
    chmod 755 "$tmp/press/$f"
done

when=$(git log -1 --format=%ct --invert-grep --grep='^release: v')
# A clone holding only a release's own commit, as `git clone --depth 1 --branch v<version>`
# makes, has no commit to take the time from, and its bytes could not be the published ones.
[ -n "$when" ] || { echo "bundle: HEAD is a release's own commit and the history stops there;" >&2
                    echo "        fetch the commit before it (git fetch --deepen 1) and run this again" >&2
                    exit 1; }
find "$tmp/press" -exec touch -h -d "@$when" {} +

mkdir -p "$out"
out=$(cd "$out" && pwd)
(cd "$tmp" && tar --sort=name --mtime="@$when" --owner=0 --group=0 --numeric-owner -cf - press \
    | gzip -n -9 > "$out/press.tar.gz")
rm -f "$out/press.zip"
(cd "$tmp" && find press | LC_ALL=C sort | TZ=UTC zip -q -X -@ "$out/press.zip")

# Each installer carries the sum of the archive it fetches: the tarball for sh, the zip for
# PowerShell.
for i in sh:press.tar.gz ps1:press.zip; do
    sum=$(sha256sum "$out/${i#*:}")
    sed -e "s/@VERSION@/$version/g" -e "s/@SHA256@/${sum%% *}/g" "install.${i%%:*}" > "$out/install.${i%%:*}"
    ! grep -q '@VERSION@\|@SHA256@' "$out/install.${i%%:*}" \
        || { echo "bundle: install.${i%%:*} still has a placeholder" >&2; exit 1; }
done
(cd "$out" && sha256sum press.tar.gz press.zip install.sh install.ps1 > SHA256SUMS)
echo "bundle: $out/press.tar.gz, press.zip, install.sh, install.ps1, SHA256SUMS (press $version)"
