#!/bin/sh
# setup.sh — set a clone of press up for changing it. Run it once in a clone, and again after
# cocogitto's pin moves.
#
#   sh .github/setup.sh
#
# Points git at .github/hooks for every worktree of the clone. The hooks are tracked, so a
# worktree added later has them with nothing of its own to set up. Its commit-msg hook checks
# each message as CI checks a pull request's title, with cocogitto at the version
# .github/setup-cog.sh pins, which this installs in press-tools/ in the clone's git directory:
# shared by every worktree, and never tracked.
#
# The hooks are not a gate; CI's checks are, and `git commit --no-verify` skips them.
# cocogitto is pinned for Linux on x86_64, as CI runs; on any other system this says so and
# fails with the hooks in place, and the hook says each message went unchecked.
set -eu
cd "$(dirname "$0")/.."

common=$(cd "$(git rev-parse --git-common-dir)" && pwd)

# A hook of one's own stops running once git looks here instead: say which.
before=$(git config --type=path core.hooksPath || true)
git config --local core.hooksPath .github/hooks
case $before in
    .github/hooks) ;;
    *) own=$(find "${before:-$common/hooks}" -type f ! -name '*.sample' 2>/dev/null \
                 | sed 's|.*/||' | sort | paste -s -d ' ' -)
       [ -z "$own" ] || echo "setup: git ran the hooks in ${before:-$common/hooks}, and now" \
                             "runs .github/hooks instead of these: $own" ;;
esac
echo "setup: git runs the hooks in .github/hooks"

sh .github/setup-cog.sh "$common/press-tools" \
    || { echo "setup: cocogitto is not installed, so the commit-msg hook checks nothing" >&2
         exit 1; }
