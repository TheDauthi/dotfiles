####
# upto completion for bash

_upto_bash() {
    local cur=${COMP_WORDS[COMP_CWORD]}
    local d=${PWD//\//\ }
    COMPREPLY=($(compgen -W "$d" -- "$cur"))
}

complete -p upto >/dev/null 2>&1 || complete -F _upto_bash upto
