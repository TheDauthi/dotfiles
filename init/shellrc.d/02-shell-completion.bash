# Do not initialize bash-completion twice.
if [ -z "${BASH_COMPLETION_VERSINFO+x}" ] &&
    ! declare -F _completion_loader >/dev/null; then
  # bash-completion, wherever it's installed (it's never installed for you).
  # The first one found is enough.
  for _bash_completion in \
      /usr/share/bash-completion/bash_completion \
      /etc/bash_completion \
      "${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh}" \
      /usr/local/share/bash-completion/bash_completion; do
    [ -n "$_bash_completion" ] && [ -f "$_bash_completion" ] || continue
    . "$_bash_completion"
    break
  done
  unset _bash_completion
fi

# Only resolve standard-command completions when first requested.
_shellrc_load_standard_completion() {
  local completion_command="$1"
  shift
  complete -r "$completion_command"
  if declare -F _completion_loader >/dev/null; then
    _completion_loader "$completion_command" "$@" || :
    local registration
    registration="$(complete -p "$completion_command" 2>/dev/null)" || registration=
    case "$registration" in
      *' -F _minimal '*|*' -F _comp_complete_minimal '*) ;;
      ?*) return 124 ;;
    esac
  fi
  complete -r "$completion_command" 2>/dev/null || :
  source "$HOME/.shellrc/shellrc.d/60-$completion_command-completion.inc"
  return 124
}
