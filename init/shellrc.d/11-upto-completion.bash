# Complete literal ancestor names, including names containing spaces.
_upto_bash() {
  local current="${COMP_WORDS[COMP_CWORD]}" ancestor="$PWD" name
  COMPREPLY=()
  while [ "$ancestor" != / ]; do
    name="${ancestor##*/}"
    case "$name" in "$current"*) COMPREPLY+=("$name");; esac
    ancestor="${ancestor%/*}"
    ancestor="${ancestor:-/}"
  done
}
complete -p upto >/dev/null 2>&1 || complete -F _upto_bash upto
