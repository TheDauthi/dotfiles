# fasd comes from the system or from ~/.shellrc/opt (see tools.d/fasd.sh)
if command -v fasd >/dev/null 2>&1; then
  # The original fasd (incl. Debian's 1.0.1 package) keeps its history in
  # ~/.fasd; newer versions use ~/.cache/fasd. If the history is still in
  # the old place, keep using it rather than starting over.
  _fasd_new_data="${XDG_CACHE_HOME:-$HOME/.cache}/fasd"
  if [ -z "$_FASD_DATA" ] && [ -f "$HOME/.fasd" ] && [ ! -f "$_fasd_new_data" ]; then
    export _FASD_DATA="$HOME/.fasd"
  fi

  # fasd writes temp files next to its data file but doesn't create the
  # directory, so on a fresh account (no ~/.cache) it records nothing.
  _fasd_data_dir="$(dirname "${_FASD_DATA:-$_fasd_new_data}")"
  mkdir -p "$_fasd_data_dir"
  unset _fasd_new_data _fasd_data_dir

  eval "$(fasd --init auto)"
  alias j='fasd_cd -d'
fi
