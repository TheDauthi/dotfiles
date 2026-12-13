# Docker and Compose shortcuts. Keep public names; share execution and export logic.

dk() {
  case "${1:-}" in
    -h|--help) printf 'Usage: dk [sh|ex|fsi|fse|DOCKER_COMMAND] ...\n' ;;
    sh|ex|fsi|fse) local action="$1"; shift; "dk$action" "$@" ;;
    *) docker "$@" ;;
  esac
}

dkc() {
  case "${1:-}" in
    -h|--help) printf 'Usage: dkc [sh|ex|fsi|fse|COMPOSE_COMMAND] ...\n' ;;
    sh|ex|fsi|fse) local action="$1"; shift; "dc$action" "$@" ;;
    *) docker compose "$@" ;;
  esac
}

# Docker exec needs -i to keep stdin open. Allocate a TTY only when usable.
# Compose allocates a TTY by default; disable it in noninteractive sessions.
_shellrc_docker_exec() {
  local backend="$1"
  shift
  case "$backend" in
    docker)
      if [ -t 0 ] && [ -t 1 ]; then
        docker exec -it "$@"
      else
        docker exec -i "$@"
      fi
      ;;
    compose)
      if [ -t 0 ] && [ -t 1 ]; then
        docker compose exec "$@"
      else
        docker compose exec -T "$@"
      fi
      ;;
  esac
}

_shellrc_docker_target_backend() {
  if docker container inspect "$1" >/dev/null 2>&1; then
    printf 'docker\n'
  else
    printf 'compose\n'
  fi
}

# Select the shell inside the container. Never retry a shell after it exits.
_shellrc_docker_shell() {
  local backend="$1"
  shift
  _shellrc_docker_exec "$backend" "$@" sh -c '
    if command -v bash >/dev/null 2>&1; then exec bash; fi
    exec sh
  '
}

dksh() {
  case "${1:-}" in -h|--help|'') printf 'Usage: dksh CONTAINER_OR_SERVICE\n'; return 0 ;; esac
  [ "$#" -eq 1 ] || return 2
  local backend
  backend="$(_shellrc_docker_target_backend "$1")" || return
  _shellrc_docker_shell "$backend" "$1"
}

dkex() {
  case "${1:-}" in -h|--help|'') printf 'Usage: dkex CONTAINER_OR_SERVICE COMMAND [ARGUMENT ...]\n'; return 0 ;; esac
  [ "$#" -ge 2 ] || return 2
  local backend
  backend="$(_shellrc_docker_target_backend "$1")" || return
  _shellrc_docker_exec "$backend" "$@"
}

dcsh() {
  case "${1:-}" in -h|--help|'') printf 'Usage: dcsh [EXEC_OPTIONS] SERVICE\n'; return 0 ;; esac
  _shellrc_docker_shell compose "$@"
}

dcex() {
  case "${1:-}" in -h|--help|'') printf 'Usage: dcex [EXEC_OPTIONS] SERVICE COMMAND [ARGUMENT ...]\n'; return 0 ;; esac
  _shellrc_docker_exec compose "$@"
}

_shellrc_default_alias dkl 'docker ps -lq'
_shellrc_default_alias dcu 'docker compose up'

# Filesystem exports exclude mounted volume contents (Docker export semantics).
_shellrc_docker_last_container() {
  local container_id
  container_id="$(docker ps -lq)" || return
  if [ -z "$container_id" ]; then
    printf 'No containers found\n' >&2
    return 1
  fi
  printf '%s\n' "$container_id"
}

_shellrc_docker_inspect_filesystem() (
  set -o pipefail
  docker export "$1" | tar -tf -
)

_shellrc_docker_export_filesystem() (
  set -o pipefail
  local container_id="$1" destination="$2"
  # Only accept a single safe path component as an extraction destination.
  case "$destination" in
    ''|.|..|*[!a-zA-Z0-9_.-]*)
      printf 'Unsafe export directory name: %s\n' "$destination" >&2
      return 2 ;;
  esac
  # mkdir without -p refuses existing directories, files and symlinks.
  if ! mkdir -- "./$destination"; then
    printf 'Export requires a new directory: %s\n' "$destination" >&2
    return 1
  fi
  if ! docker export "$container_id" | tar -xf - --no-same-owner --no-same-permissions -C "./$destination"; then
    printf 'Export failed; partial contents retained in %s\n' "$destination" >&2
    return 1
  fi
  printf 'Exported %s into %s\n' "$container_id" "$destination"
)

dkfsi() {
  case "${1:-}" in -h|--help) printf 'Usage: dkfsi [CONTAINER]\n'; return 0 ;; esac
  [ "$#" -le 1 ] || return 2
  local container_id="${1:-}"
  if [ -z "$container_id" ]; then container_id="$(_shellrc_docker_last_container)" || return; fi
  _shellrc_docker_inspect_filesystem "$container_id"
}

dkfse() {
  case "${1:-}" in -h|--help) printf 'Usage: dkfse [CONTAINER [NEW_DIRECTORY]]\n'; return 0 ;; esac
  [ "$#" -le 2 ] || return 2
  local container_id="${1:-}"
  if [ -z "$container_id" ]; then container_id="$(_shellrc_docker_last_container)" || return; fi
  _shellrc_docker_export_filesystem "$container_id" "${2:-$container_id}"
}

# Process all running replicas independently. Preserve the historical service
# directory name for single replicas; use service-ID for multiple replicas.
_shellrc_compose_filesystems() {
  local action="$1" service_names service_name container_ids container_id destination failed=0
  shift
  if [ "$#" -eq 0 ]; then
    service_names="$(docker compose config --services)" || return
  else
    service_names="$(printf '%s\n' "$@")"
  fi
  if [ -z "$service_names" ]; then
    printf 'No Compose services found\n' >&2
    return 1
  fi
  local processed=0
  while IFS= read -r service_name; do
    [ -n "$service_name" ] || continue
    if ! container_ids="$(docker compose ps -q "$service_name")"; then
      failed=1
      continue
    fi
    [ -n "$container_ids" ] || continue
    while IFS= read -r container_id; do
      [ -n "$container_id" ] || continue
      processed=1
      if [ "$action" = inspect ]; then
        printf '\n=== %s (%s) ===\n' "$service_name" "$container_id"
        _shellrc_docker_inspect_filesystem "$container_id" || failed=1
        continue
      fi
      destination="$service_name"
      case "$container_ids" in
        *$'\n'*) destination="$service_name-$container_id" ;;
      esac
      _shellrc_docker_export_filesystem "$container_id" "$destination" || failed=1
    done <<< "$container_ids"
  done <<< "$service_names"
  if [ "$processed" -eq 0 ]; then
    printf 'No running Compose containers found\n' >&2
    return 1
  fi
  return "$failed"
}

dcfsi() {
  case "${1:-}" in -h|--help) printf 'Usage: dcfsi [SERVICE ...]\n'; return 0 ;; esac
  _shellrc_compose_filesystems inspect "$@"
}

dcfse() {
  case "${1:-}" in -h|--help) printf 'Usage: dcfse [SERVICE ...]\n'; return 0 ;; esac
  _shellrc_compose_filesystems export "$@"
}

docker-helper() {
  case "${1:-}" in
    ''|-h|--help|help) printf 'Usage: docker-helper volume clone SOURCE DESTINATION\n'; return 0 ;;
    volume) shift; _docker_helpers_volume "$@" ;;
    *) printf 'Unknown docker-helper command: %s\n' "$1" >&2; return 2 ;;
  esac
}

_docker_helpers_volume() {
  case "${1:-}" in
    ''|-h|--help|help) printf 'Usage: docker-helper volume clone SOURCE DESTINATION\n'; return 0 ;;
    clone) shift; _docker_helpers_volume_clone "$@" ;;
    *) printf 'Unknown volume command: %s\n' "$1" >&2; return 2 ;;
  esac
}

_docker_helpers_volume_clone() {
  case "${1:-}" in
    -h|--help) printf 'Usage: docker-helper volume clone SOURCE DESTINATION\nStop writers first; this is a filesystem copy, not a consistent snapshot.\n'; return 0 ;;
  esac
  if [ "$#" -ne 2 ]; then
    printf 'Usage: docker-helper volume clone SOURCE DESTINATION\n' >&2
    return 2
  fi
  local source_volume="$1" destination_volume="$2" volumes
  local volume_name
  for volume_name in "$source_volume" "$destination_volume"; do
    case "$volume_name" in
      ''|[!a-zA-Z0-9]*|*[!a-zA-Z0-9_.-]*) printf 'Invalid volume name: %s\n' "$volume_name" >&2; return 2 ;;
    esac
  done
  docker volume inspect "$source_volume" >/dev/null || return
  volumes="$(docker volume ls --quiet)" || return
  if printf '%s\n' "$volumes" | grep -Fxq -- "$destination_volume"; then
    printf 'Destination volume already exists: %s\n' "$destination_volume" >&2
    return 1
  fi
  printf 'Stop writers before cloning: this is a filesystem copy, not a snapshot.\n' >&2
  docker volume create "$destination_volume" >/dev/null || return
  # Do not remove a failed destination automatically: another process may
  # have started using it. Mount the source read-only and disable copy-up.
  if ! docker run --rm \
      --mount "type=volume,src=$source_volume,dst=/from,readonly,volume-nocopy" \
      --mount "type=volume,src=$destination_volume,dst=/to,volume-nocopy" \
      "${SHELLRC_DOCKER_CLONE_IMAGE:-alpine}" sh -c 'cp -a /from/. /to/'; then
    printf 'Clone failed; destination may contain partial data: %s\n' "$destination_volume" >&2
    return 1
  fi
  printf 'Cloned %s into %s\n' "$source_volume" "$destination_volume"
}

# Bash completion; keep any completion already configured by the user.
_docker-helper() {
  local current="${COMP_WORDS[COMP_CWORD]}" volumes
  COMPREPLY=()
  case "$COMP_CWORD" in
    1) COMPREPLY=($(compgen -W 'volume help' -- "$current")) ;;
    2) [ "${COMP_WORDS[1]}" != volume ] || COMPREPLY=($(compgen -W 'clone help' -- "$current")) ;;
    3)
      [ "${COMP_WORDS[1]}" = volume ] && [ "${COMP_WORDS[2]}" = clone ] || return 0
      volumes="$(docker volume ls --quiet)" || return
      COMPREPLY=($(compgen -W "$volumes" -- "$current"))
      ;;
  esac
  return 0
}

if [ -n "${BASH_VERSION:-}" ] && command -v complete >/dev/null 2>&1; then
  complete -p docker-helper >/dev/null 2>&1 || complete -F _docker-helper docker-helper
fi
