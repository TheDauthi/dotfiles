# Create a private timestamped archive; use cached sudo only for reading.
buf() (
  case "${1:-}" in
    -h|--help) printf 'Usage: buf [SOURCE] [OUTPUT_DIRECTORY]\n'; exit 0 ;;
  esac
  [ "$#" -le 2 ] || exit 2
  local source_path output_directory source_parent source_name timestamp archive staging
  source_path="$(realpath -- "${1:-.}")" || exit 1
  [ -e "$source_path" ] || exit 1
  output_directory="$(cd -- "${2:-.}" && pwd -P)" || exit 1
  source_parent="${source_path%/*}"
  source_parent="${source_parent:-/}"
  source_name="${source_path##*/}"
  if [ "$source_path" = / ]; then
    printf 'buf: refusing to archive the entire filesystem\n' >&2
    exit 1
  fi
  timestamp="$(date +%Y%m%d_%H%M%S)" || exit 1
  umask 077
  staging="$(mktemp "$output_directory/.${source_name}_${timestamp}.XXXXXXXX")" || exit 1
  trap 'rm -f -- "$staging"' EXIT
  trap 'exit 1' HUP INT TERM
  # Exclude the staging file if the output directory is inside the source.
  local relative_staging="${staging#"$source_parent"/}"
  if [ "$source_parent" = / ]; then relative_staging="${staging#/}"; fi
  # tar's exclude syntax is a glob; escape literal glob characters.
  relative_staging="$(printf '%s' "$relative_staging" | sed 's/[][\\*?]/\\&/g')" || exit 1
  if command -v sudo >/dev/null 2>&1 && sudo -nv >/dev/null 2>&1; then
    sudo -n tar --exclude="$relative_staging" -czf - -C "$source_parent" -- "$source_name" > "$staging" || exit 1
  else
    tar --exclude="$relative_staging" -czf - -C "$source_parent" -- "$source_name" > "$staging" || exit 1
  fi
  # Publish via a hard link: never replace an existing archive.
  local suffix=0
  archive="$output_directory/${source_name}_${timestamp}.tgz"
  while :; do
    if [ ! -e "$archive" ] && [ ! -L "$archive" ]; then
      # GNU ln -T prevents treating a directory as the destination.
      if ln -T -- "$staging" "$archive" 2>/dev/null; then break; fi
      if [ "$(uname -s)" = Darwin ] || [ "$(uname -s)" = FreeBSD ]; then
        if ln -h -- "$staging" "$archive" 2>/dev/null; then break; fi
      fi
    fi
    if [ ! -e "$archive" ] && [ ! -L "$archive" ]; then
      printf 'buf: cannot publish archive %s\n' "$archive" >&2
      exit 1
    fi
    [ ! -d "$archive" ] || exit 1
    suffix=$((suffix + 1))
    archive="$output_directory/${source_name}_${timestamp}_${suffix}.tgz"
  done
  printf '%s\n' "$archive"
)
