#!/bin/sh
# fetch.sh — download a file, trying again where the server or the network failed, and say how
# each try went.
#
#   sh third_party/press/tools/fetch.sh <url> <file>
#
# install-typst.sh downloads typst with it, and press's CI its tools. A download from GitHub's
# releases takes two hops: github.com answers with a redirect, and its asset host serves the file.
# A failure prints only its status, which names neither hop, so a slow redirect and a slow file
# look the same. This says, for each try, the host that answered each hop, its status, and the
# IDs it gave the request (github.com's request ID and edge region, the asset host's caches); then
# how long the last try's hops took. Said on stderr, after the download, whether it worked or not.
set -eu

[ $# -eq 2 ] && [ -n "$1" ] && [ -n "$2" ] || { echo "usage: sh fetch.sh <url> <file>" >&2; exit 2; }
url=$1 out=$2
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# --fail so an HTML error page is an error rather than an archive that fails to extract with a
# message about its format. A try that failed where the server or the network did is tried again,
# after waits of 1, 2, 4, 8 and 16 seconds: one with no answer, a timeout or a lost connection, and
# one answered 408, 429 or any status from 500 up, which is the server's, the 618 GitHub's asset
# host has answered among them. curl's own --retry takes only 408, 429, 500, 502, 503, 504, 522
# and 524 as a server's, so fetch.sh tries again itself. Any other 4xx is not tried again: a file
# that is not there is not there on the next try. Each try's responses are kept, and the last try
# timed and its error said.
rc=1 try=0 pause=1
while [ "$rc" -ne 0 ]; do
    try=$((try + 1))
    rc=0
    said=$(curl --fail --silent --show-error --location --dump-header "$tmp/headers.$try" \
        --write-out '%{http_code} %{time_redirect} %{time_starttransfer} %{time_total}' \
        --output "$out" "$url" 2> "$tmp/error") || rc=$?
    status=${said%% *} times=${said#* }
    [ "$rc" -ne 0 ] && [ "$try" -le 5 ] || break
    case $status in 000 | 408 | 429 | 5?? | [6-9]??) ;; *) break ;; esac
    sleep "$pause"
    pause=$((pause * 2))
done
cat "$tmp/error" >&2
cat "$tmp"/headers.* > "$tmp/headers" 2> /dev/null || :

echo "fetch: ${url##*/}" >&2
# A try is its responses up to the first that is not a redirect; each response's host is the one
# the response before it in the try pointed to, or the URL's own.
[ -s "$tmp/headers" ] && awk -v first="$(printf '%s' "$url" | sed 's|^[a-z]*://||; s|[/:?].*||')" '
    function value(v) { v = $0; sub(/^[^:]*:[ \t]*/, "", v); return v }
    function hop(ids) {
        ids = (id != "" ? "request " id : "") (region != "" ? ", " region : "")
        if (served != "") ids = served (cache != "" ? "; " cache : "")
        line = line (line != "" ? " -> " : "") host " " status (ids != "" ? " [" ids "]" : "")
        id = region = served = cache = ""
    }
    { sub(/\r$/, "") }
    /^HTTP\// {
        if (status != "") hop()
        if (status !~ /^3/ && line != "") { printf "fetch:   try %d: %s\n", ++n, line; line = "" }
        host = (status ~ /^3/ && to != "") ? to : first
        status = $2; to = ""
        next
    }
    { name = tolower($0); sub(/:.*/, "", name) }
    name == "location" { to = value(); if (to ~ /^\//) to = host; else { sub(/^[a-z]*:\/\//, "", to); sub(/[\/:?].*/, "", to) } }
    name == "x-github-request-id" { id = value() }
    name == "x-github-edge-region" { region = value() }
    name == "x-served-by" { served = value() }
    name == "x-cache" { cache = value() }
    END { if (status != "") hop(); if (line != "") printf "fetch:   try %d: %s\n", ++n, line }
' "$tmp/headers" >&2
[ -n "$times" ] && printf '%s\n' "$times" | awk '{
    printf "fetch:   the last try: %s%.2fs to its first byte, %.2fs in all\n",
        ($1 > 0 ? sprintf("redirects %.2fs, ", $1) : ""), $2, $3 }' >&2
exit "$rc"
