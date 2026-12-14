# Docker and Compose shortcuts. Keep public names; share execution and export logic.

dk() {
  case "${1:-}" in
    -h|--help) printf 'Usage: dk [sh|ex|fsi|fse|DOCKER_COMMAND] ...\n' ;;
    sh|ex|fsi|fse) local action="$1"; shift; "dk$action" "$@" ;;
    volume)
      case "${2:-}" in
        clone|shell|inspect-files|export|import) shift; _docker_helpers_volume "$@" ;;
        *) docker "$@" ;;
      esac ;;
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

# Select a candidate by its first tab-delimited field. Never guess among
# multiple targets, or silently enter an unrelated project on cancellation.
_shellrc_docker_select() {
  local candidates="$1" selected
  [ -n "$candidates" ] || { printf 'No matching running containers or services\n' >&2; return 1; }
  case "$candidates" in
    *$'\n'*) ;;
    *) printf '%s\n' "${candidates%%$'\t'*}"; return 0 ;;
  esac
  if ! [ -t 2 ]; then
    printf 'Multiple targets; specify one explicitly:\n%s\n' "$candidates" >&2
    return 1
  fi
  if command -v fzf >/dev/null 2>&1; then
    selected="$(printf '%s\n' "$candidates" | fzf +m)" || return 1
  else
    local -a choices
    local candidate
    choices=()
    while IFS= read -r candidate; do choices+=("$candidate"); done <<< "$candidates"
    select selected in "${choices[@]}"; do
      [ -n "$selected" ] && break
    done </dev/tty >&2
  fi
  [ -n "$selected" ] || return 1
  printf '%s\n' "${selected%%$'\t'*}"
}

# Print backend<TAB>target. Explicit container IDs take precedence over
# Compose services, then image matches. No implicit start of containers.
_shellrc_docker_resolve() {
  local requested_backend="$1" target="$2" candidates selected services
  if [ "$requested_backend" = auto ] && [ -n "$target" ] &&
      docker container inspect "$target" >/dev/null 2>&1; then
    printf 'docker\t%s\n' "$target"
    return 0
  fi
  if [ -n "$target" ]; then
    if [ "$requested_backend" = compose ]; then
      printf 'compose\t%s\n' "$target"
      return 0
    fi
    if services="$(docker compose config --services 2>/dev/null)" &&
        printf '%s\n' "$services" | grep -Fxq -- "$target"; then
      printf 'compose\t%s\n' "$target"
      return 0
    fi
    candidates="$(docker ps --filter "ancestor=$target" --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}')" || return
  else
    if services="$(docker compose ps --services --status running 2>/dev/null)"; then
      if [ -n "$services" ] || [ "$requested_backend" = compose ]; then
        selected="$(_shellrc_docker_select "$services")" || return
        printf 'compose\t%s\n' "$selected"
        return 0
      fi
    elif [ "$requested_backend" = compose ]; then
      printf 'No accessible Compose project\n' >&2
      return 1
    fi
    candidates="$(docker ps --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}')" || return
  fi
  selected="$(_shellrc_docker_select "$candidates")" || return
  printf 'docker\t%s\n' "$selected"
}

# Parse only recognized exec options before the target, preserving argv.
# Both sh and ex default to an interactive shell when no command is given.
_shellrc_docker_execute() {
  local requested_backend="$1" invocation="$2" target= resolution backend
  local explicit_tty=0 explicit_stdin=0 detached=0 compose_option=0
  local -a options=() defaults=()
  shift 2
  case "${1:-}" in
    -h|--help)
      printf 'Usage: %s [EXEC_OPTIONS] [TARGET [COMMAND [ARGUMENT ...]]]\n' "$invocation"
      return 0 ;;
  esac
  while [ "$#" -gt 0 ]; do
    case "$1" in
      --) shift; break ;;
      -u|--user|-w|--workdir|-e|--env|--env-file|--index|-i|--interactive|-t|--tty|-T|--no-TTY|-d|--detach|--detach-keys|--privileged)
        case "$1" in
          -i|--interactive) explicit_stdin=1 ;;
          -t|--tty) explicit_tty=1 ;;
          -T|--no-TTY) explicit_tty=1; compose_option=1 ;;
          -d|--detach) detached=1 ;;
        esac
        case "$1" in
          -u|--user|-w|--workdir|-e|--env|--env-file|--index|--detach-keys)
            [ "$#" -ge 2 ] || { printf '%s requires a value\n' "$1" >&2; return 2; }
            [ "$1" != --index ] || compose_option=1
            options+=("$1" "$2"); shift 2; continue ;;
        esac
        options+=("$1"); shift ;;
      -it|-ti) explicit_stdin=1; explicit_tty=1; options+=("$1"); shift ;;
      --user=*|--workdir=*|--env=*|--env-file=*|--detach-keys=*|--privileged=*)
        options+=("$1"); shift ;;
      --index=*) compose_option=1; options+=("$1"); shift ;;
      --tty=*|--no-TTY=*) explicit_tty=1; options+=("$1"); shift ;;
      --interactive=*) explicit_stdin=1; options+=("$1"); shift ;;
      --detach=*) [ "$1" = --detach=false ] || detached=1; options+=("$1"); shift ;;
      -u?*|-w?*|-e?*) options+=("$1"); shift ;;
      -*) printf 'Unsupported exec option: %s\n' "$1" >&2; return 2 ;;
      *) break ;;
    esac
  done
  if [ "$#" -gt 0 ]; then target="$1"; shift; fi
  resolution="$(_shellrc_docker_resolve "$requested_backend" "$target")" || return
  backend="${resolution%%$'\t'*}"
  target="${resolution#*$'\t'}"
  if [ "$#" -eq 0 ]; then
    if [ "$detached" -eq 1 ]; then
      printf 'Detached execution requires an explicit command\n' >&2; return 2
    fi
    set -- sh -c 'if command -v bash >/dev/null 2>&1; then exec bash; fi; exec sh'
  fi
  case "$backend" in
    docker)
      if [ "$compose_option" -eq 1 ]; then printf 'Compose-only option used with a container\n' >&2; return 2; fi
      if [ "$detached" -eq 0 ]; then
        [ "$explicit_stdin" -eq 1 ] || defaults+=(-i)
        if [ "$explicit_tty" -eq 0 ] && [ -t 0 ] && [ -t 1 ]; then defaults+=(-t); fi
      fi
      docker exec "${defaults[@]}" "${options[@]}" "$target" "$@"
      ;;
    compose)
      if [ "$detached" -eq 0 ] && [ "$explicit_tty" -eq 0 ] &&
          { ! [ -t 0 ] || ! [ -t 1 ]; }; then defaults+=(-T); fi
      docker compose exec "${defaults[@]}" "${options[@]}" "$target" "$@"
      ;;
  esac
}

dksh() { _shellrc_docker_execute auto dksh "$@"; }
dkex() { _shellrc_docker_execute auto dkex "$@"; }
dcsh() { _shellrc_docker_execute compose dcsh "$@"; }
dcex() { _shellrc_docker_execute compose dcex "$@"; }

_shellrc_default_alias dkl 'docker ps -lq'
_shellrc_default_alias dcu 'docker compose up'
_shellrc_default_alias dcd 'docker compose down'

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
  local container_id="$1" destination="$2" mode="${3:-preserve}"
  local -a tar_options=(--no-same-owner -p)
  [ -n "$destination" ] || return 2
  # mkdir without -p refuses existing directories, files and symlinks.
  if ! mkdir -m 700 -- "$destination"; then
    printf 'Export requires a new directory: %s\n' "$destination" >&2
    return 1
  fi
  # Preserve original modes and timestamps, without restoring foreign UIDs.
  if ! docker export "$container_id" | tar -xf - "${tar_options[@]}" -C "$destination"; then
    printf 'Export failed; partial contents retained in %s\n' "$destination" >&2
    return 1
  fi
  if [ "$mode" = accessible ]; then
    # chmod -R u+rwX grants traversal to directories and preserves existing
    # executable bits. Do not dereference symlinks in the extracted tree.
    chmod -R u+rwX -- "$destination" || return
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
  local mode=preserve
  case "${1:-}" in -h|--help) printf 'Usage: dkfse [--accessible] [CONTAINER [NEW_DIRECTORY]]\n'; return 0 ;; esac
  if [ "${1:-}" = --accessible ]; then mode=accessible; shift; fi
  if [ "${1:-}" = -- ]; then shift; fi
  [ "$#" -le 2 ] || return 2
  local container_id="${1:-}"
  if [ -z "$container_id" ]; then container_id="$(_shellrc_docker_last_container)" || return; fi
  # The default name must be a single safe component; explicit output paths
  # may be absolute or relative, including spaces.
  if [ "$#" -lt 2 ]; then
    case "$container_id" in ''|.|..|*/*) printf 'Specify an output directory\n' >&2; return 2 ;; esac
  fi
  _shellrc_docker_export_filesystem "$container_id" "${2:-$container_id}" "$mode"
}

# Process all running replicas independently. Preserve the historical service
# directory name for single replicas; use service-ID for multiple replicas.
_shellrc_compose_filesystems() {
  local action="$1" service_names service_name container_ids container_id destination failed=0
  local output_directory=. mode=preserve
  shift
  while [ "$action" = export ] && [ "$#" -gt 0 ]; do
    case "$1" in
      --accessible) mode=accessible; shift ;;
      --output) [ "$#" -ge 2 ] || return 2; output_directory="$2"; shift 2 ;;
      --) shift; break ;;
      *) break ;;
    esac
  done
  [ -d "$output_directory" ] || { printf 'Output directory must exist: %s\n' "$output_directory" >&2; return 1; }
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
      _shellrc_docker_export_filesystem "$container_id" "$output_directory/$destination" "$mode" || failed=1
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
  case "${1:-}" in -h|--help) printf 'Usage: dcfse [--accessible] [--output DIRECTORY] [SERVICE ...]\n'; return 0 ;; esac
  _shellrc_compose_filesystems export "$@"
}

docker-helper() {
  case "${1:-}" in
    ''|-h|--help|help) printf 'Usage: docker-helper volume {clone|shell|inspect-files|export|import} ...\n'; return 0 ;;
    volume) shift; _docker_helpers_volume "$@" ;;
    *) printf 'Unknown docker-helper command: %s\n' "$1" >&2; return 2 ;;
  esac
}

_docker_helpers_volume() {
  case "${1:-}" in
    ''|-h|--help|help) printf 'Usage: docker-helper volume clone SOURCE DESTINATION\n'; return 0 ;;
    clone) shift; _docker_helpers_volume_clone "$@" ;;
    shell|inspect-files|export|import) local action="$1"; shift; _shellrc_docker_volume_operation "$action" "$@" ;;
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

# Volume inspection is read-only by default. Archive output goes to stdout.
# Import requires a new volume, and deliberately retains partial data on failure.
_shellrc_docker_volume_operation() {
  local action="$1" volume image="${SHELLRC_DOCKER_CLONE_IMAGE:-alpine}" mount_mode=readonly
  local -a terminal_options=()
  shift
  if [ "$action" = shell ] && [ "${1:-}" = --write ]; then
    mount_mode=
    shift
  fi
  if [ "$#" -ne 1 ]; then
    printf 'Usage: dk volume %s [--write (shell only)] VOLUME\n' "$action" >&2
    return 2
  fi
  volume="$1"
  case "$volume" in
    ''|[!a-zA-Z0-9]*|*[!a-zA-Z0-9_.-]*) printf 'Invalid volume name: %s\n' "$volume" >&2; return 2 ;;
  esac
  local mount="type=volume,src=$volume,dst=/volume,volume-nocopy"
  if [ "$action" = import ]; then
    local volumes
    volumes="$(docker volume ls --quiet)" || return
    if printf '%s\n' "$volumes" | grep -Fxq -- "$volume"; then
      printf 'Destination volume already exists: %s\n' "$volume" >&2
      return 1
    fi
    docker volume create "$volume" >/dev/null || return
    if ! docker run --rm -i --network none --mount "$mount" "$image" tar -xpf - -C /volume; then
      printf 'Import failed; destination may contain partial data: %s\n' "$volume" >&2
      return 1
    fi
    return 0
  fi
  docker volume inspect "$volume" >/dev/null || return
  [ -z "$mount_mode" ] || mount="$mount,$mount_mode"
  case "$action" in
    shell)
      terminal_options=(-i)
      if [ -t 0 ] && [ -t 1 ]; then terminal_options+=(-t); fi
      docker run --rm "${terminal_options[@]}" --network none --mount "$mount" -w /volume "$image" sh ;;
    inspect-files)
      (set -o pipefail; docker run --rm --network none --mount "$mount" "$image" tar -cf - -C /volume . | tar -tf -) ;;
    export)
      docker run --rm --network none --mount "$mount" "$image" tar -cf - -C /volume . ;;
  esac
}

# Shared lazy completion data. No Docker calls at startup.
_shellrc_docker_completion_targets() {
  local scope="$1" state="$2" containers project_containers
  if [ "$scope" = compose ]; then
    docker compose config --services 2>/dev/null
    return 0
  fi
  if [ "$state" = all ]; then
    docker ps -a --format '{{.Names}}' 2>/dev/null
    return 0
  fi
  if [ "$scope" = docker ]; then
    docker ps --format '{{.Names}}' 2>/dev/null
    return 0
  fi

  # Match by container ID, not by naming conventions. Keep the service
  # name for a single replica, and individual names for scaled services.
  containers="$(docker ps --no-trunc --format '{{.ID}}\t{{.Names}}' 2>/dev/null)" || return 0
  project_containers="$(docker compose ps --status running --format '{{.ID}}\t{{.Service}}' --no-trunc 2>/dev/null)" || project_containers=
  printf '%s\n' "$project_containers" | awk -F '\t' 'NF == 2 && $2 != "" {print $2}'
  printf '%s\n' "$containers" | awk -F '\t' -v project="$project_containers" '
    BEGIN {
      split(project, rows, "\n")
      for (row in rows) {
        if (split(rows[row], fields, "\t") != 2) continue
        service[fields[1]] = fields[2]
        replicas[fields[2]]++
      }
    }
    NF == 2 && $2 != "" && (!($1 in service) || replicas[service[$1]] > 1) {print $2}
  '
  return 0
}

_shellrc_docker_completion_commands() {
  local scope="$1"
  printf '%s\n' sh ex fsi fse
  if [ "$scope" = compose ]; then
    docker compose --help 2>/dev/null
  else
    docker --help 2>/dev/null
  fi | awk '/^  [a-z][a-z0-9-]*  / {print $1}'
}
