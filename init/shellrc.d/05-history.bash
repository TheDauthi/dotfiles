# Leave disabled history and explicit opt-outs alone.
[ "${SHELLRC_HISTORY:-1}" = 1 ] || return 0
[[ -o history ]] || return 0
[ "${HISTSIZE-}" != 0 ] && [ "${HISTFILESIZE-}" != 0 ] || return 0
[ -n "${HISTFILE-}" ] && [ "$HISTFILE" != /dev/null ] || return 0

case "${HISTSIZE-}" in
  500|1000) export HISTSIZE=32768 ;;
esac
case "${HISTFILESIZE-}" in
  500|1000|2000) export HISTFILESIZE=32768 ;;
esac
export HISTCONTROL="${HISTCONTROL-erasedups:ignoreboth}"
export HISTIGNORE="${HISTIGNORE-ls:cd:cd -:pwd:exit:date:* --help}"
shopt -s histappend

_shellrc_append_history_hook() {
  local declaration attributes hook
  declaration="$(declare -p PROMPT_COMMAND 2>/dev/null)" || declaration=
  attributes="${declaration#declare -}"
  attributes="${attributes%% *}"
  case "$attributes" in
    *r*) return 0 ;;
  esac
  case "$attributes" in
    *a*)
      for hook in "${PROMPT_COMMAND[@]}"; do
        [ "$hook" != 'history -a' ] || return 0
      done
      # Before Bash 5.1 only element zero is executed.
      if (( BASH_VERSINFO[0] > 5 || (BASH_VERSINFO[0] == 5 && BASH_VERSINFO[1] >= 1) )); then
        PROMPT_COMMAND+=('history -a')
        return 0
      fi
      ;;
    *A*) return 0 ;;
  esac

  case "${PROMPT_COMMAND-}" in
    'history -a'|*';history -a'|*';history -a;'*|'history -a;'*|*$'\nhistory -a') return 0 ;;
  esac
  if [ -n "${PROMPT_COMMAND:-}" ]; then
    PROMPT_COMMAND="$PROMPT_COMMAND"$'\n''history -a'
  else
    PROMPT_COMMAND='history -a'
  fi
}
_shellrc_append_history_hook
