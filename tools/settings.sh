# shellcheck shell=sh
# settings.sh — the repository's settings, .press.toml, read with `.` by stamp.sh, check.sh and
# watch.sh.
#
# .press.toml sits at the repository's root, where the tools run, and holds what is the same for
# each of its documents and each build of them, so it is written once, where every build reads
# it, as a site's settings are in Hugo's or Jekyll's configuration:
#
#   timezone = "America/Los_Angeles"     the zone the stamp prints in (stamp.sh)
#   fonts = "fonts"                      the folder the repository's own fonts are in
#
# It is a small part of TOML: each line blank, a # comment, or a setting, name = "value" or
# name = 'value', a comment after it if any. A line that is none of those, a name press does not
# know or one given twice fails the build, rather than leaving a setting unread. Its own name
# keeps it apart from press.toml, the kit's, which marks press's folder.
settings=.press.toml

# setting <name>: its value, or nothing where the file does not set it. The whole file is read
# each time, so a fault anywhere in it fails whatever asks.
setting() {
    LC_ALL=C awk -v want="$1" -v sq="'" -v file="$settings" '
        function bad(why) { printf "press: %s, line %d: %s\n       %s\n", file, NR, why, $0 > "/dev/stderr"; fail = 1 }
        NR == 1 { sub(/^\357\273\277/, "") }
        { sub(/\r$/, "") }
        /^[ \t]*(#.*)?$/ { next }
        !match($0, /^[ \t]*[A-Za-z0-9_-]+[ \t]*=[ \t]*/) { bad("not a setting, name = \"value\""); next }
        {
            name = substr($0, 1, RLENGTH); sub(/^[ \t]*/, "", name); sub(/[ \t]*=.*$/, "", name)
            v = substr($0, RLENGTH + 1)
            if (v ~ /^"[^"\\]*"[ \t]*(#.*)?$/) q = "\""
            else if (v ~ ("^" sq "[^" sq "]*" sq "[ \t]*(#.*)?$")) q = sq
            else { bad("its value is not one quoted string"); next }
            v = substr(v, 2); v = substr(v, 1, index(v, q) - 1)
            if (name != "timezone" && name != "fonts") {
                bad("press has no setting " name "; it has timezone and fonts"); next
            }
            if (name in seen) { bad(name " is set twice"); next }
            seen[name] = 1
            if (name == want) found = v
        }
        END { if (fail) exit 1; if (found != "") print found }
    ' "$settings"
}

# own_fonts <typst flags...>: the folder of the repository's own fonts, in $own, and what gives it
# to typst beside the flags given, in $own_flags, for the caller's
#
#   own_fonts "$@" || exit 1
#   eval "set -- \"\$@\" $own_flags"
#
# Both are empty where the file names no folder. The folder comes after press's, so where both
# hold the same face, press's is the one drawn. It is inside the repository, by its path from the
# root and wherever a link in that path leads: fonts kept anywhere else would make a page differ
# from one machine to the next.
own_fonts() {
    own='' own_flags=''
    [ -f "$settings" ] || return 0
    own=$(setting fonts) || return 1
    [ -n "$own" ] || return 0
    # / between names, as every machine reads it, and none at the end.
    own=$(printf '%s' "$own" | tr '\\' '/')
    own=${own%/}
    inside=
    case $own in
        '' | /* | *:* | .. | ../* | */.. | */../*) ;;
        *) if real=$(cd "./$own" 2>/dev/null && pwd -P); then
               top=$(pwd -P)
               case $real in "${top%/}"/*) inside=1 ;; esac
           fi ;;
    esac
    if [ -z "$inside" ]; then
        echo "press: $settings's fonts names no folder inside the repository: $own" >&2
        echo "       give the folder's path from the root, as fonts = \"fonts\"; fonts kept anywhere" >&2
        echo "       else would make a page differ from one machine to the next" >&2
        return 1
    fi
    # Given once: check.sh and stamp.sh each ask, and run each other with the flags they were given.
    given='' next=''
    for a in "$@"; do
        [ -z "$next" ] || a=--font-path=$a
        next=
        case $a in
            --font-path) next=1 ;;
            --font-path="$own") return 0 ;;
            --font-path=*) given=1 ;;
        esac
    done
    # shellcheck disable=SC2016  # the caller's eval reads the names
    own_flags='--font-path "$own"'
    # typst reads TYPST_FONT_PATHS only where no flag names a path, so one added here would hide it.
    # shellcheck disable=SC2016  # as above
    [ -n "$given" ] || [ -z "${TYPST_FONT_PATHS:-}" ] || own_flags='--font-path "$TYPST_FONT_PATHS" '$own_flags
}
