# ack is retired in favour of ag, whose options are close enough for
# everyday use. 'command ack' still reaches a real ack if one is installed.
if command -v ag >/dev/null 2>&1; then
  alias ack='ag'
fi
