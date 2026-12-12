# Replace known bare defaults, not distribution or user-configured prompts.
_shellrc_should_set_bash_prompt() {
  case "${SHELLRC_PROMPT:-auto}" in
    force) return 0 ;;
    auto) ;;
    *) return 1 ;;
  esac
  [ -z "${PROMPT_COMMAND[*]:-}" ] || return 1
  case "${PS1-}" in
    '\s-\v\$ ' | '\h:\W \u\$ ') return 0 ;;
  esac
  return 1
}

_shellrc_set_bash_prompt() {
  local prompt_end='\$'$'\xc2\xa0'
  local chroot_prefix='${debian_chroot:+($debian_chroot)}'
  if [ -z "${NO_COLOR:-}" ] && [ -n "${TERM:-}" ] && [ "$TERM" != dumb ] &&
      command -v tput >/dev/null 2>&1 && tput setaf 1 >/dev/null 2>&1; then
    PS1="$chroot_prefix"'\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]'"$prompt_end"
  else
    PS1="$chroot_prefix"'\u@\h:\w'"$prompt_end"
  fi
  case "${TERM:-}" in
    xterm* | rxvt*) PS1='\[\e]0;\u@\h: \w\a\]'"$PS1" ;;
  esac
}

if _shellrc_should_set_bash_prompt; then
  _shellrc_set_bash_prompt
fi
