####
# tmux session helpers
#
# A bare `tmux` and the login.d auto-attach both connect through
# _shellrc_tmux_connect. SHELLRC_TMUX_MODE (set it in local.d) picks how:
#
#   grouped  (default) Each terminal gets its own session, grouped with a
#            per-host base session: the windows are shared, but each
#            terminal views them independently. A new terminal opens on a
#            fresh window. Its session is removed when that terminal
#            detaches or closes; the base session and its windows stay.
#   shared   Every terminal attaches to the same per-host session, so they
#            all show the same window.
#
# Each mode is a _shellrc_tmux_<mode> function; adding a mode means adding
# a function.

# Session base name: the short hostname (tmux session names can't contain '.')
_shellrc_tmux_base() {
  local host="${HOSTNAME:-${HOST:-$(uname -n)}}"
  echo "${host%%.*}"
}

_shellrc_tmux_shared() {
  command tmux new-session -A -s "$(_shellrc_tmux_base)"
}

_shellrc_tmux_grouped() {
  local base session
  base="$(_shellrc_tmux_base)"
  session="${base}-$$"

  # First terminal on this host: the new base session's first window is
  # already fresh, so don't add another one below.
  local need_window=1
  if ! command tmux has-session -t "=${base}" 2>/dev/null; then
    # Another terminal starting at the same moment may win the race to
    # create it; that's fine, we just join its group below.
    command tmux new-session -d -s "$base" 2>/dev/null && need_window=0
  fi

  command tmux new-session -d -t "=${base}" -s "$session" || return
  [ "$need_window" = 1 ] && command tmux new-window -t "=${session}:"

  # destroy-unattached is set from inside the attach so it can't fire
  # before this terminal is attached.
  command tmux attach-session -t "=${session}" \; set-option destroy-unattached on
}

_shellrc_tmux_connect() {
  local mode="${SHELLRC_TMUX_MODE:-grouped}"
  local handler="_shellrc_tmux_${mode}"

  if ! type "$handler" >/dev/null 2>&1; then
    echo "shellrc: unknown SHELLRC_TMUX_MODE '${mode}' (use grouped or shared)" >&2
    return 1
  fi

  "$handler"
}

# Bare `tmux` connects the same way auto-attach does; anything else is
# passed straight through.
tmux() {
  if [ $# -gt 0 ]; then
    command tmux "$@"
    return
  fi

  _shellrc_tmux_connect
}
