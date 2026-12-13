# Navigate to a literal named ancestor, nearest first.
upto() {
  case "${1:-}" in
    -h|--help|'') printf 'Usage: upto PARENT\n'; return 0 ;;
  esac
  local ancestor="$PWD"
  while [ "$ancestor" != / ]; do
    if [ "${ancestor##*/}" = "$1" ]; then
      cd -- "$ancestor"
      return $?
    fi
    ancestor="${ancestor%/*}"
    ancestor="${ancestor:-/}"
  done
  printf 'upto: no ancestor named %s\n' "$1" >&2
  return 1
}

# Move up at most COUNT directories. Clamp at the filesystem root.
up() {
  case "${1:-1}" in
    -h|--help) printf 'Usage: up [COUNT]\n'; return 0 ;;
    *[!0-9]*) printf 'up: expected a nonnegative integer\n' >&2; return 2 ;;
  esac
  local count="${1:-1}" ancestor="$PWD"
  # Strip leading zeroes, then compare only small counts numerically.
  while [ "${count#0}" != "$count" ]; do count="${count#0}"; done
  count="${count:-0}"
  while [ "$ancestor" != / ] && [ "$count" != 0 ]; do
    ancestor="${ancestor%/*}"
    ancestor="${ancestor:-/}"
    # Any count with more than nine digits exceeds feasible path depth.
    if [ "${#count}" -le 9 ]; then count=$((count - 1)); fi
  done
  [ "$ancestor" = "$PWD" ] || cd -- "$ancestor"
}

# Print the nearest ancestor containing a marker (file or directory).
pj() {
  case "${1:-}" in
    -h|--help) printf 'Usage: pj [MARKER] (default .git)\n'; return 0 ;;
  esac
  local marker="${1:-.git}" ancestor="$PWD"
  while :; do
    if [ -e "${ancestor%/}/$marker" ]; then
      printf '%s\n' "$ancestor"
      return 0
    fi
    [ "$ancestor" != / ] || break
    ancestor="${ancestor%/*}"
    ancestor="${ancestor:-/}"
  done
  printf '.\n'
}

cdp() {
  case "${1:-}" in
    -h|--help) printf 'Usage: cdp [MARKER] (default .git)\n'; return 0 ;;
  esac
  local project_directory
  project_directory="$(pj "$@")" || return
  [ "$project_directory" = . ] || cd -- "$project_directory"
}
