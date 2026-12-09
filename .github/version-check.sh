#!/bin/sh
# version-check.sh — press.toml's version is the newest release's.
#
#   sh .github/version-check.sh
#
# Run by CI on every pull request and by the Release workflow before it derives a version. Only
# the release writes press.toml's version, and it moves main to the commit that records it only
# once the release is published, so main's is always the newest release tag's. Any other is a
# hand edit, or a release that published and stopped before it moved main. That one fails here
# on every pull request, so nothing merges until a new Release run finishes it, and main stays
# where that run can fast-forward it. Needs the history and the tags (fetch-depth: 0).
set -eu
cd "$(dirname "$0")/.."

fail() { echo "version-check: $*" >&2; exit 1; }
semver='^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'
v=$(sed -n 's/^version *= *"\(.*\)"$/\1/p' press.toml)
echo "$v" | grep -qE "$semver" || fail "press.toml has no version line a release can rewrite"
newest=$(git tag --list 'v*' | sed 's/^v//' | { grep -E "$semver" || true; } | sort -V | tail -n 1)
if [ -z "$newest" ]; then
    echo "version-check: no release yet; press.toml says $v"
    exit 0
fi
if [ "$v" = "$newest" ]; then
    echo "version-check: press.toml says $v, the newest release"
    exit 0
fi
git merge-base --is-ancestor "v$newest^{commit}" HEAD \
    || fail "v$newest is published and main does not record it: its release stopped before it
       moved main. Run the Release workflow, with auto, to finish it"
fail "press.toml says $v and the newest release is $newest; only the Release workflow writes the
       version"
