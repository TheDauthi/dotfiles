# Move items into a private, recoverable per-user temporary directory.
tmpit() (
  case "${1:-}" in
    -h|--help|'') printf 'Usage: tmpit FILE_OR_DIRECTORY ...\n'; exit 0 ;;
  esac
  local username user_id trash_root destination ownership source_path source_name failed=0
  username="$(id -un)" || exit 1
  user_id="$(id -u)" || exit 1
  trash_root="/tmp/shellrc-trash.$username"
  umask 077
  mkdir -m 700 -- "$trash_root" 2>/dev/null || :
  if [ -L "$trash_root" ] || [ ! -d "$trash_root" ]; then
    printf 'tmpit: unsafe trash directory: %s\n' "$trash_root" >&2
    exit 1
  fi
  ownership="$(stat -c '%u:%a' -- "$trash_root" 2>/dev/null)" ||
    ownership="$(stat -f '%u:%Lp' "$trash_root" 2>/dev/null)" || exit 1
  if [ "$ownership" != "$user_id:700" ]; then
    printf 'tmpit: expected a directory owned by you with mode 700: %s\n' "$trash_root" >&2
    exit 1
  fi
  destination="$(mktemp -d "$trash_root/$(date +%Y%m%d_%H%M%S).XXXXXXXX")" || exit 1
  for source_path in "$@"; do
    source_name="${source_path%/}"
    source_name="${source_name##*/}"
    if [ -z "$source_name" ] || [ -e "$destination/$source_name" ] || [ -L "$destination/$source_name" ]; then
      printf 'tmpit: refusing conflicting or invalid name: %s\n' "$source_path" >&2
      failed=1
      continue
    fi
    mv -- "$source_path" "$destination/" || failed=1
  done
  # Remove empty recovery directories, but never delete recovered contents.
  if ! rmdir -- "$destination" 2>/dev/null; then
    printf 'Recovery directory: %s\n' "$destination"
  fi
  exit "$failed"
)
