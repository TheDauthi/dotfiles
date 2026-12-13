# Extract one awk field, preserving all option argument boundaries.
fawk() {
  case "${1:-}" in
    -h|--help) printf 'Usage: fawk [AWK_OPTIONS] FIELD\n'; return 0 ;;
    '') printf 'Usage: fawk [AWK_OPTIONS] FIELD\n' >&2; return 2 ;;
  esac
  local field argument remaining=$#
  # Rotate the options to the end, leaving the final field first.
  while [ "$remaining" -gt 1 ]; do
    argument="$1"
    shift
    set -- "$@" "$argument"
    remaining=$((remaining - 1))
  done
  field="$1"
  shift
  case "$field" in
    ''|*[!0-9]*) printf 'fawk: field must be a nonnegative integer\n' >&2; return 2 ;;
  esac
  awk "$@" -v "shellrc_field=$field" '{ print $shellrc_field }'
}
