# Language version managers: set up whichever of rbenv, plenv, pyenv and
# nodenv is installed in ~/.<name> (see 'shellrc install <language>').
#
# 'init -' sets up both the shims on PATH and the shell function (so that
# e.g. 'pyenv shell' works). pyenv used to need 'init --path' for the
# first part only; current versions do both with 'init -'.
for _langenv in rbenv plenv pyenv nodenv; do
  [ -d "$HOME/.$_langenv" ] || continue

  pathprepend "$HOME/.$_langenv/bin"
  if _langenv_init="$("$_langenv" init - 2>/dev/null)"; then
    eval "$_langenv_init"
  fi
done
unset _langenv _langenv_init
