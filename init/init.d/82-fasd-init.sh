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

  # Preserve caller-owned shortcuts across fasd's generated aliases.
  _shellrc_fasd_saved_j="$(alias j 2>/dev/null)" || _shellrc_fasd_saved_j=
  _shellrc_fasd_saved_v="$(alias v 2>/dev/null)" || _shellrc_fasd_saved_v=
  _shellrc_fasd_j_owned=0
  _shellrc_fasd_v_owned=0
  _shellrc_has_command_override j || _shellrc_fasd_j_owned=1
  _shellrc_has_command_override v || _shellrc_fasd_v_owned=1

  eval "$(fasd --init auto)"

  if [ "$_shellrc_fasd_j_owned" = 1 ]; then
    unalias j 2>/dev/null || :
    if typeset -f fasd_cd >/dev/null 2>&1; then
      alias j='fasd_cd -d'
    fi
  else
    unalias j 2>/dev/null || :
    [ -z "$_shellrc_fasd_saved_j" ] || eval "alias ${_shellrc_fasd_saved_j#alias }"
  fi
  if [ "$_shellrc_fasd_v_owned" = 1 ]; then
    unalias v 2>/dev/null || :
    alias v='fasd -f -e "${EDITOR:-vi}"'
  else
    unalias v 2>/dev/null || :
    [ -z "$_shellrc_fasd_saved_v" ] || eval "alias ${_shellrc_fasd_saved_v#alias }"
  fi
  _shellrc_fasd_j_alias="$(alias j 2>/dev/null)" || _shellrc_fasd_j_alias=
  _shellrc_fasd_v_alias="$(alias v 2>/dev/null)" || _shellrc_fasd_v_alias=
  unset _shellrc_fasd_saved_j _shellrc_fasd_saved_v
fi
