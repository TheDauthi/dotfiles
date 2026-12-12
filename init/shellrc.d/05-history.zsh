# Leave disabled history and explicit opt-outs alone.
[ "${SHELLRC_HISTORY:-1}" = 1 ] || return 0
(( HISTSIZE > 0 )) || return 0
[[ "${HISTFILE-}" != /dev/null ]] || return 0
# Bare zsh has no HISTFILE and SAVEHIST=0.
if [[ -z "${HISTFILE+x}" ]]; then
  HISTFILE="$HOME/.zsh_history"
  (( SAVEHIST > 0 )) || SAVEHIST=32768
fi
[[ -n "$HISTFILE" ]] && (( SAVEHIST > 0 )) || return 0

case "$HISTSIZE" in
  30|1000|10000) HISTSIZE=32768 ;;
esac
case "$SAVEHIST" in
  1000|10000) SAVEHIST=32768 ;;
esac
(( HISTSIZE >= SAVEHIST )) || HISTSIZE=$SAVEHIST
setopt hist_ignore_space hist_ignore_dups
if [[ ! -o share_history && ! -o inc_append_history_time ]]; then
  setopt inc_append_history
fi
