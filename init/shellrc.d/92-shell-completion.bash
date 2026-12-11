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
