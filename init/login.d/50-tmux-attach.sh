# Attach new interactive shells to tmux. How it connects (grouped or shared
# session) is set by SHELLRC_TMUX_MODE; see shellrc.d/08-tmux.sh.
#
# Turn it off:
#   per machine:     SHELLRC_TMUX_ATTACH=0 in local.d
#   per connection:  LC_SHELLRC_TMUX_ATTACH=0 ssh host
#                    (LC_* gets through the default AcceptEnv on most sshd
#                    configs, including Debian and RHEL)

_shellrc_tmux_should_attach() {
  # A per-connection setting beats the per-machine one
  local attach="${LC_SHELLRC_TMUX_ATTACH:-${SHELLRC_TMUX_ATTACH:-1}}"

  [ "$attach" = 1 ] || return 1
  command -v tmux >/dev/null 2>&1 || return 1

  # Already inside a multiplexer
  [ -z "$TMUX" ] || return 1
  [ -z "$STY" ] || return 1

  # Not a real terminal
  [ -t 0 ] && [ -t 1 ] || return 1
  [ "$TERM" != "dumb" ] || return 1

  # Editor terminals. VS Code (and forks like Cursor) also runs a hidden
  # login shell at startup just to read the environment; attaching there
  # hangs VS Code.
  [ "$TERM_PROGRAM" != "vscode" ] || return 1
  [ -z "$VSCODE_RESOLVING_ENVIRONMENT" ] || return 1
  [ "$TERMINAL_EMULATOR" != "JetBrains-JediTerm" ] || return 1

  return 0
}

if _shellrc_tmux_should_attach; then
  _shellrc_tmux_connect
fi

unset -f _shellrc_tmux_should_attach
