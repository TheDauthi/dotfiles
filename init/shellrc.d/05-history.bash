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

# Append rather than prepend, so existing prompt hooks run first.
# Bash 3.2 uses a string; newer Bash also supports indexed arrays.
_shellrc_history_hook() {
  local hook declaration
  declaration="$(declare -p PROMPT_COMMAND 2>/dev/null)" || declaration=""
  case "$declaration" in
    'declare -a '*|'declare -ax '*|'declare -xa '*)
      for hook in "${PROMPT_COMMAND[@]}"; do
        [ "$hook" != 'history -a' ] || return 0
      done
      PROMPT_COMMAND+=('history -a')
      ;;
    *)
      case 
      esac
      if [ -z "${PROMPT_COMMAND:-}" ]; then
        PROMPT_COMMAND='history -a'
      else
        PROMPT_COMMAND="$PROMPT_COMMAND"$'\n''history -a'
      fi
      ;;
  esac
}
# Do not attach a writer when history is explicitly disabled.
[ "${HISTSIZE:-0}" != 0 ] && [ "${HISTFILESIZE:-0}" != 0 ] &&
  [ -n "${HISTFILE:-}" ] && _shellrc_history_hook
return 0
\n'"${PROMPT_COMMAND:-}"
      esac
      if [ -z "${PROMPT_COMMAND:-}" ]; then
        PROMPT_COMMAND='history -a'
      else
        PROMPT_COMMAND="$PROMPT_COMMAND"$'\n''history -a'
      fi
      ;;
  esac
}
# Do not attach a writer when history is explicitly disabled.
[ "${HISTSIZE:-0}" != 0 ] && [ "${HISTFILESIZE:-0}" != 0 ] &&
  [ -n "${HISTFILE:-}" ] && _shellrc_history_hook
return 0
\n' in
        *
      esac
      if [ -z "${PROMPT_COMMAND:-}" ]; then
        PROMPT_COMMAND='history -a'
      else
        PROMPT_COMMAND="$PROMPT_COMMAND"$'\n''history -a'
      fi
      ;;
  esac
}
# Do not attach a writer when history is explicitly disabled.
[ "${HISTSIZE:-0}" != 0 ] && [ "${HISTFILESIZE:-0}" != 0 ] &&
  [ -n "${HISTFILE:-}" ] && _shellrc_history_hook
return 0
\nhistory -a\n'*) return 0 ;;
      esac
      if [ -z "${PROMPT_COMMAND:-}" ]; then
        PROMPT_COMMAND='history -a'
      else
        PROMPT_COMMAND="$PROMPT_COMMAND"$'\n''history -a'
      fi
      ;;
  esac
}
# Do not attach a writer when history is explicitly disabled.
[ "${HISTSIZE:-0}" != 0 ] && [ "${HISTFILESIZE:-0}" != 0 ] &&
  [ -n "${HISTFILE:-}" ] && _shellrc_history_hook
return 0
