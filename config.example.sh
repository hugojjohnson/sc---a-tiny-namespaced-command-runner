# Save this in. ~/.sc/config.sh

register \
    name=build \
    handler=sc_build \
    help="Build the project" \
    usage="sc build [debug|release]"

sc_build() {
    local mode="${1:-release}"

    if [[ "${mode}" == "debug" ]]; then
        ./build -t debug -o out
    else
        ./build -t release -o out
    fi
}