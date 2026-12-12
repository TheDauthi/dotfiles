####
# edit: open files in the nicest editor available here. It always opens
# something.
#
# Chosen once per shell, first match wins:
#   1. SHELLRC_EDITOR, if set (e.g. in local.d), used as is
#   2. Inside VS Code's terminal (also Remote-SSH and forks like Cursor):
#      that editor, since that's where you're working
#   3. With a display, and not over SSH (even with X11 forwarding): GUI
#      text editors, then GUI IDEs; on macOS, then
#      'open -t' (the default text editor)
#   4. Terminal: $VISUAL, $EDITOR, then nvim, vim, vi, nano, ed
#
# If neither VISUAL nor EDITOR is set, VISUAL is set to the chosen editor in
# its blocking form (e.g. "subl -w"), so git and friends wait for it. EDITOR,
# if unset, gets a terminal editor (nvim, vim, vi, nano).
#
# Plain sh compatible: lists are argument lists, not arrays.

# Print the first of the given commands that exists
_edit_first() {
  for _edit_candidate in "$@"; do
    if command -v "$_edit_candidate" >/dev/null 2>&1; then
      echo "$_edit_candidate"
      return 0
    fi
  done
  return 1
}

# True if GUI editors can show up here: never over SSH (with X11 forwarding
# DISPLAY is set, but a GUI editor across the tunnel is slow; a terminal
# editor is nicer). Otherwise macOS, WSL (its editors open on the Windows
# side), or a Linux/BSD session with a display.
_edit_has_display() {
  [ -z "$SSH_CONNECTION" ] || return 1
  is_osx && return 0
  if [ -n "$DISPLAY" ] || [ -n "$WAYLAND_DISPLAY" ]; then
    return 0
  fi
  is_linux || return 1
  if [ -n "${WSL_INTEROP:-}" ] || [ -n "${WSL_DISTRO_NAME:-}" ]; then
    return 0
  fi
  case "$(uname -r)" in
    *[Mm]icrosoft*) return 0 ;;
  esac
  return 1
}

# Flag that makes a GUI editor wait until the file is closed; empty if it
# has none we know of (it then isn't used for VISUAL).
_edit_wait_flag() {
  case "$1" in
    subl|mate|gedit)        echo "-w" ;;
    zed|code|cursor|codium) echo "--wait" ;;
    kate)                   echo "--block" ;;
    # 'open -t -W' would wait for TextEdit to quit, not for the file to
    # close, so open gets no flag and isn't used for VISUAL.
  esac
}

# Set _edit_command to the editor to use, and _edit_kind to gui or
# terminal (decides how VISUAL is set). No subshell, so both survive.
_edit_choose() {
  _edit_kind="gui"

  if [ -n "$SHELLRC_EDITOR" ]; then
    _edit_command="$SHELLRC_EDITOR"
    _edit_kind="explicit"
    return
  fi

  if [ "$TERM_PROGRAM" = "vscode" ]; then
    _edit_command="$(_edit_first code cursor codium)" && return
  fi

  if _edit_has_display; then
    # Text editors first, then IDEs
    _edit_command="$(_edit_first subl zed mate gnome-text-editor gedit kate code cursor codium)" && return
    if is_osx; then
      _edit_command="open -t"
      return
    fi
  fi

  _edit_kind="terminal"

  # VISUAL/EDITOR may carry arguments; check the command itself
  for _edit_candidate in "$VISUAL" "$EDITOR"; do
    [ -n "$_edit_candidate" ] || continue
    if command -v "${_edit_candidate%% *}" >/dev/null 2>&1; then
      _edit_command="$_edit_candidate"
      return
    fi
  done

  _edit_command="$(_edit_first nvim vim vi nano ed)"
}

_edit_choose

# Programs like git need an editor that blocks until you're done. Only
# when the user hasn't chosen one: a terminal editor as is, a GUI editor
# with its wait flag (or not at all if we don't know its flag).
if [ -n "$_edit_command" ] && [ -z "${VISUAL+x}${EDITOR+x}" ]; then
  case "$_edit_kind" in
    terminal) export VISUAL="$_edit_command" ;;
    gui)
      _edit_wait="$(_edit_wait_flag "${_edit_command%% *}")"
      [ -n "$_edit_wait" ] && export VISUAL="$_edit_command $_edit_wait"
      ;;
  esac
fi
unset _edit_wait _edit_kind _edit_candidate

# EDITOR, if unset: a terminal editor, since programs that use EDITOR
# (rather than VISUAL) generally expect one. Set after the VISUAL check
# above, which only applies when neither was set by you.
if [ -z "${EDITOR+x}" ]; then
  _edit_terminal="$(_edit_first nvim vim vi nano)" && export EDITOR="$_edit_terminal"
  unset _edit_terminal
fi

_shellrc_has_command_override edit && return 0

function edit {
  if [ -z "$_edit_command" ]; then
    echo "edit: no editor found (tried GUI editors, \$VISUAL, \$EDITOR, nvim, vim, vi, nano, ed)" >&2
    return 1
  fi
  # eval, because the command may carry its own arguments ("open -t")
  eval "$_edit_command \"\$@\""
}
