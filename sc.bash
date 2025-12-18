#!/usr/bin/env bash
set -euo pipefail

# -------------------------
# Internal registries
# -------------------------

declare -A SC_HANDLERS
declare -A SC_HELP
declare -A SC_USAGE

# -------------------------
# Public registration API
# -------------------------

register() {
    local name=""
    local handler=""
    local help=""
    local usage=""

    for arg in "$@"; do
        case "${arg}" in
            name=*)
                name="${arg#name=}"
                ;;
            handler=*)
                handler="${arg#handler=}"
                ;;
            help=*)
                help="${arg#help=}"
                ;;
            usage=*)
                usage="${arg#usage=}"
                ;;
            *)
                echo "sc: invalid register argument: ${arg}" >&2
                exit 1
                ;;
        esac
    done

    if [[ -z "${name}" || -z "${handler}" ]]; then
        echo "sc: register requires name= and handler=" >&2
        exit 1
    fi

    SC_HANDLERS["${name}"]="${handler}"
    SC_HELP["${name}"]="${help}"
    SC_USAGE["${name}"]="${usage}"
}

# -------------------------
# Load user config
# -------------------------

CONFIG="${HOME}/.sc/config.sh"

if [[ -f "${CONFIG}" ]]; then
    # shellcheck disable=SC1090
    source "${CONFIG}"
fi

# -------------------------
# Argument parsing
# -------------------------

cmd="${1:-}"
shift || true

if [[ -z "${cmd}" || "${cmd}" == "--help" || "${cmd}" == "-h" ]]; then
    echo "Usage: sc <command> [args...]"
    echo
    echo "Available commands:"
    echo

    for name in "${!SC_HANDLERS[@]}"; do
        printf "  %-12s %s\n" "${name}" "${SC_HELP[${name}]}"
    done

    exit 0
fi

handler="${SC_HANDLERS[${cmd}]:-}"

if [[ -z "${handler}" ]]; then
    echo "sc: unknown command '${cmd}'" >&2
    echo "Run 'sc --help' to see available commands." >&2
    exit 1
fi

# -------------------------
# Per-command help
# -------------------------

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    echo "Usage:"
    echo "  ${SC_USAGE[${cmd}]:-sc ${cmd}}"
    echo
    echo "${SC_HELP[${cmd}]}"
    exit 0
fi

# -------------------------
# Dispatch
# -------------------------

"${handler}" "$@"
