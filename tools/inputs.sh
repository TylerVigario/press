# shellcheck shell=sh
# inputs.sh — the inputs a run is given, read with `.` by build.sh, all.sh and watch.sh.
#
# An input is typst's own, `--input key=value`, and a document reads it as typst documents,
# sys.inputs.at("key", default: none): the release it is built for, printed on its cover. Each
# tool gives every document it builds the same ones, and the audit's compiles get them too, so
# it reads the page the build made.
#
# A key that starts with press- is press's own (press-updated is the stamp, and press-scans hides
# each scan from the audit's copy), so none is taken from outside.

# with_inputs reads $inputs as shell words: each input quoted, so a space, a quote or a line break
# in a value reaches typst as it was given.
inputs=
# take_input <key=value>: add one, or refuse it as typst would, before anything is built.
take_input() {
    # typst drops the spaces around a key and a value, so " press-scans" is press-scans to it.
    case $1 in
        *=*) key=$(printf '%s' "${1%%=*}" | tr -d '[:space:]') ;;
        *) key= ;;
    esac
    case $key in
        '') echo "press: --input takes key=value, not: $1" >&2; exit 2 ;;
        press-*) echo "press: --input $key: a name that starts with press- is press's own" >&2; exit 2 ;;
    esac
    inputs="$inputs '--input=$(printf '%s\n' "$1" | sed "s/'/'\\\\''/g")'"
    # Git for Windows' sh writes a path in an argument the Windows way when it runs typst.exe,
    # so key=/docs would arrive as key=C:/Program Files/Git/docs. This leaves an input as it is.
    MSYS2_ARG_CONV_EXCL="--input=${given_excl:+;$given_excl}"
    export MSYS2_ARG_CONV_EXCL
}
given_excl=${MSYS2_ARG_CONV_EXCL:-}
# with_inputs <command...>: run it with the inputs after its own arguments.
with_inputs() { eval "\"\$@\" $inputs"; }
