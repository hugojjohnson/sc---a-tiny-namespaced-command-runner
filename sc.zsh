#!/usr/bin/env zsh
set -euo pipefail

typeset -A SC_HANDLERS
typeset -A SC_HELP
typeset -A SC_USAGE

register() {
    local name=""
    local handler=""
    local help=""
    local usage=""

    for arg in "$@"; do
        case "$arg" in
            name=*) name="${arg#name=}" ;;
            handler=*) handler="${arg#handler=}" ;;
            help=*) help="${arg#help=}" ;;
            usage=*) usage="${arg#usage=}" ;;
            *) echo "sc: invalid register argument: $arg" >&2; exit 1 ;;
        esac
    done

    if [[ -z "$name" || -z "$handler" ]]; then
        echo "sc: register requires name= and handler=" >&2
        exit 1
    fi

    SC_HANDLERS[$name]=$handler
    SC_HELP[$name]=$help
    SC_USAGE[$name]=$usage
}

CONFIG="${HOME}/.sc/config.sh"
[[ -f "$CONFIG" ]] && source "$CONFIG"

cmd="${1:-}"

# Only shift if there are args
(( $# > 0 )) && shift

if [[ -z "$cmd" || "$cmd" == "--help" || "$cmd" == "-h" ]]; then
    echo "Usage: sc <command> [args...]"
    echo
    echo "Available commands:"
    echo
    for name in ${(k)SC_HANDLERS}; do
        printf "  %-12s %s\n" "$name" "${SC_HELP[$name]}"
    done
    exit 0
fi

handler="${SC_HANDLERS[$cmd]:-}"

if [[ -z "$handler" ]]; then
    echo "sc: unknown command '$cmd'" >&2
    echo "Run 'sc --help' to see available commands." >&2
    exit 1
fi

# Command-specific help
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    echo "Usage:"
    echo "  ${SC_USAGE[$cmd]:-sc $cmd}"
    echo
    echo "${SC_HELP[$cmd]}"
    exit 0
fi

# Execute handler
"$handler" "$@"
