# Prettify mount output only if column is available and no wrapper exists.
_shellrc_has_command_override mount && return 0
command -v column >/dev/null 2>&1 || return 0
command -v mount >/dev/null 2>&1 || return 0

function mount {
  if [ "$#" -eq 0 ]; then
    command mount | column -t
  else
    command mount "$@"
  fi
}
