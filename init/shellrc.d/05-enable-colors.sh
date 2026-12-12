# Respect existing color preferences, including explicitly empty values.
if [ -z "${NO_COLOR:-}" ]; then
  if [ -z "${LS_COLORS+x}" ] && command -v dircolors >/dev/null 2>&1; then
    if [ -r "$HOME/.dircolors" ]; then
      eval "$(command dircolors -b "$HOME/.dircolors")"
    else
      eval "$(command dircolors -b)"
    fi
  fi
  export CLICOLOR="${CLICOLOR-1}"
fi

# Test the actual option rather than parsing localized help text.
# Reuse the result for the listing aliases below.
_shellrc_ls_color_option=
if [ -z "${NO_COLOR:-}" ]; then
  if command ls --color=auto -d . >/dev/null 2>&1; then
    _shellrc_ls_color_option=--color=auto
  elif command ls -G -d . >/dev/null 2>&1; then
    _shellrc_ls_color_option=-G
  fi
fi
_shellrc_default_alias ls "ls -F${_shellrc_ls_color_option:+ $_shellrc_ls_color_option}"

# Probe grep once; fgrep and egrep are legacy forms of the same utility
# on the supported GNU/BSD systems.
if [ -z "${NO_COLOR:-}" ] && (command grep --color=auto -e '' /dev/null >/dev/null 2>&1; [ "$?" -le 1 ]); then
  _shellrc_default_alias grep 'grep --color=auto'
  _shellrc_default_alias fgrep 'fgrep --color=auto'
  _shellrc_default_alias egrep 'egrep --color=auto'
fi
