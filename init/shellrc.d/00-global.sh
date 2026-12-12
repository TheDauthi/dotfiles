# Defaults for file creation and tmux-compatible command-line editing.
if [ -n "${SHELLRC_UMASK-022}" ]; then
  umask "${SHELLRC_UMASK-022}"
fi

# Historically required by our tmux bindings. Allow users to retain vi mode.
if [ "${SHELLRC_EMACS_MODE:-1}" = 1 ]; then
  set -o emacs
fi
