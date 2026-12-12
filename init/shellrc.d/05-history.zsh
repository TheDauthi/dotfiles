[ "${SHELLRC_HISTORY:-1}" = 1 ] || return 0

# Stock zsh has HISTSIZE=30, SAVEHIST=0 and no HISTFILE.
# Only enable persistence automatically when no history file was configured.
if [[ -z "${HISTFILE+x}" ]]; then
  HISTFILE="$HOME/.zsh_history"
  (( SAVEHIST != 0 )) || SAVEHIST=32768
fi
case "$HISTSIZE" in
  30) HISTSIZE=32768 ;;
esac

setopt hist_ignore_space hist_ignore_dups
# Do not change the user's existing sharing or timestamp-writing mode.
if [[ -n "$HISTFILE" ]] && (( SAVEHIST > 0 && HISTSIZE > 0 )) &&
    [[ ! -o share_history && ! -o inc_append_history_time ]]; then
  setopt inc_append_history
fi
return 0
