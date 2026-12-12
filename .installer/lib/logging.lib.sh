# Installer messages: use terminal formatting only for a usable terminal.
_log_message() {
  local marker="$1" color="$2" ending="$3"
  shift 3

  if [[ -t 1 && "${TERM:-dumb}" != dumb && -z "${NO_COLOR:-}" ]]; then
    printf '  [ \033[%sm%s\033[0m ] %s' "$color" "$marker" "$*"
  else
    printf '  [ %s ] %s' "$marker" "$*"
  fi

  printf '%s' "$ending"
}

info() {
  _log_message '..' '00;34' $'\n' "$@"
}

# A question: no newline, so the answer is typed on the same line.
user() {
  _log_message '??' '0;33' ' ' "$@"
}

success() {
  _log_message 'OK' '00;32' $'\n' "$@"
}

fail() {
  _log_message 'FAIL' '0;31' $'\n' "$@" >&2
  exit 1
}
