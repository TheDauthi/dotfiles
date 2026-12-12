# Defer completion discovery until the first request.
command -v ssh >/dev/null 2>&1 || return 0
complete -p ssh >/dev/null 2>&1 || complete -F _shellrc_load_standard_completion ssh
