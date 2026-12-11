# macOS: put Homebrew's GNU tools ahead of the BSD ones, under their usual
# names (ls, find, sed, grep, awk...), for whichever are installed (they're
# the 'gnu' package group). Runs after 00-homebrew.sh and before
# 02-paths.sh, so ~/bin and ~/.shellrc/opt/bin still come first.
#
# SHELLRC_GNU_TOOLS=0 in local.d/settings.sh turns this off.
case "$OSTYPE" in
  darwin*) ;;
  *) return 0 ;;
esac
[ -n "$HOMEBREW_PREFIX" ] || return 0
[ "${SHELLRC_GNU_TOOLS:-1}" = "1" ] || return 0

# Each is prepended in turn, so coreutils ends up first
for _gnu_formula in gawk grep gnu-sed findutils coreutils; do
  _gnu_dir="$HOMEBREW_PREFIX/opt/$_gnu_formula/libexec"
  [ -d "$_gnu_dir/gnubin" ] || continue

  pathprepend "$_gnu_dir/gnubin"
  # A trailing empty entry keeps the default man paths
  [ -d "$_gnu_dir/gnuman" ] && export MANPATH="$_gnu_dir/gnuman:${MANPATH}"
done
unset _gnu_formula _gnu_dir
