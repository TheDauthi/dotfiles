# Homebrew on macOS: set up its environment the way `brew shellenv` does,
# but without running brew, which is slow to start and this runs for every
# shell. Skipped if HOMEBREW_PREFIX is already set (your profile already ran
# shellenv). Linux uses system packages, so Linuxbrew is left alone.
case "$OSTYPE" in
  darwin*) ;;
  *) return 0 ;;
esac

if [ -z "$HOMEBREW_PREFIX" ]; then
  # Apple Silicon, then Intel
  for _brew_prefix in /opt/homebrew /usr/local; do
    [ -x "$_brew_prefix/bin/brew" ] || continue

    export HOMEBREW_PREFIX="$_brew_prefix"
    export HOMEBREW_CELLAR="$_brew_prefix/Cellar"
    if [ "$_brew_prefix" = "/usr/local" ]; then
      export HOMEBREW_REPOSITORY="/usr/local/Homebrew"
    else
      export HOMEBREW_REPOSITORY="$_brew_prefix"
    fi

    pathprepend "$_brew_prefix/sbin"
    pathprepend "$_brew_prefix/bin"

    # Same as shellenv: man finds brew's pages via PATH; a leading empty
    # MANPATH entry keeps the system defaults when MANPATH is set
    [ -z "$MANPATH" ] || export MANPATH=":${MANPATH#:}"
    export INFOPATH="$_brew_prefix/share/info:${INFOPATH:-}"
    break
  done
  unset _brew_prefix
fi
