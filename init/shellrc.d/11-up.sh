####
# Move up $1 directories
up() {
    if [[ "$1" == "-h" || "$1" == "--help" ]]; then
        cat <<HELP
up
Usage: up [ count ]

Moves up [count] directories
HELP
        return
    fi

    local count=${1:-1}
    local cdstr=""
    local i
    # C-style loop: bash won't expand {1..$count}
    for (( i = 0; i < count; i++ )); do
        cdstr="../$cdstr"
    done
    cd "$cdstr" || return
}
