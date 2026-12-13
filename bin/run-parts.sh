#!/usr/bin/env bash
# Run every executable regular file in a directory, including *.sh.
# Unlike Debian run-parts, no filename restrictions are imposed.
case "${1:-}" in
  -h|--help) printf 'Usage: run-parts.sh DIRECTORY\n'; exit 0 ;;
esac
if [[ $# -ne 1 || ! -d "$1" ]]; then
  printf 'Usage: run-parts.sh DIRECTORY (must exist)\n' >&2
  exit 1
fi
directory="$1"
case "$directory" in /*) ;; *) directory="./$directory" ;; esac
LC_ALL=C
shopt -s nullglob
failed=0
for executable in "$directory"/*; do
  [[ -f "$executable" && -x "$executable" ]] || continue
  if "$executable"; then
    continue
  else
    status=$?
    printf 'run-parts.sh: %s exited with status %s\n' "$executable" "$status" >&2
    failed=1
  fi
done
exit "$failed"
