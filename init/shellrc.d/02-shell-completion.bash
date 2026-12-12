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

# Modern bash-completion can load command definitions lazily.
# Do not register a fallback over an already registered or loadable completion.
_shellrc_has_bash_completion() {
  complete -p "$1" >/dev/null 2>&1 && return 0
  declare -F _completion_loader >/dev/null || return 1
  # Use the framework's own lookup, including user and Homebrew paths.
  _completion_loader "$1" >/dev/null 2>&1 || :
  complete -p "$1" >/dev/null 2>&1
}
