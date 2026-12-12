[ "${SHELLRC_HISTORY:-1}" = 1 ] || return 0

# Preserve explicitly disabled history and custom limits. Bash's stock
# interactive limits are 500; Debian's skeleton uses 1000/2000.
case "${HISTSIZE-500}" in
  500|1000) HISTSIZE=32768 ;;
esac
case "${HISTFILESIZE-500}" in
  500|2000) HISTFILESIZE=32768 ;;
esac
export HISTSIZE HISTFILESIZE
export HISTCONTROL="${HISTCONTROL-erasedups:ignoreboth}"
export HISTIGNORE="${HISTIGNORE-ls:cd:cd -:pwd:exit:date:* --help}"

shopt -s histappend

# Append after existing hooks. Bash 3.2 uses a scalar; modern Bash
# supports indexed arrays. Never convert between those representations.
_shellrc_history_hook() {
  local hook declaration
  declaration="$(declare -p PROMPT_COMMAND 2>/dev/null)" || declaration=""
  case "$declaration" in
    'declare -a '*|'declare -ax '*)
      for hook in "${PROMPT_COMMAND[@]}"; do
        [ "$hook" != 'history -a' ] || return 0
      done
      PROMPT_COMMAND+=('history -a')
      ;;
    *)
      case $'\n'"${PROMPT_COMMAND:-}"$'\n' in
        *$'\nhistory -a\n'*) return 0 ;;
      esac
      case ";${PROMPT_COMMAND:-};" in
        *';history -a;'*) return 0 ;;
      esac
      PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND$'\n'}history -a"
      ;;
  esac
}
# Do not attach a writer when history is explicitly disabled.
[ "${HISTSIZE:-0}" != 0 ] && [ "${HISTFILESIZE:-0}" != 0 ] &&
  [ -n "${HISTFILE:-}" ] && _shellrc_history_hook
return 0
