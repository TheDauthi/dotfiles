#!/usr/bin/env bash
#
# Optional command-line tools: use the system copy when it's new enough,
# otherwise offer to fetch the latest release into ~/.shellrc/opt.
#
# Nothing here needs root or writes outside ~/.shellrc. Every failure is a
# note, never fatal: the shell config works without any of these tools.
#
# Each tool is described by one file in tools.d/ (see tools.d/README.md).
# This library holds the shared logic; the tool files only hold data and a
# few small hooks.
#
# Needs: logging.lib.sh, and SHELLRC_PATH set by the caller.
# Settings: TOOLS_ASSUME_YES=true answers yes to every prompt.
#           SHELLRC_GITHUB_URL overrides https://github.com (for tests).

TOOLS_OPT="${SHELLRC_PATH}/opt"
TOOLS_BIN="${TOOLS_OPT}/bin"
SHELLRC_GITHUB_URL="${SHELLRC_GITHUB_URL:-https://github.com}"

###
# Platform

# Prints linux, darwin, freebsd, openbsd or cygwin; other systems print
# their uname -s lowercased, which no tool will have a build for.
_tools_os() {
  local os
  os="$(uname -s | tr '[:upper:]' '[:lower:]')"

  case "$os" in
    cygwin*|msys*|mingw*) echo "cygwin" ;;
    *) echo "$os" ;;
  esac
}

# Prints amd64, arm64, armv7, armv6, 386 or the raw uname -m
_tools_arch() {
  local arch
  arch="$(uname -m)"

  case "$arch" in
    x86_64|amd64)  echo "amd64" ;;
    aarch64|arm64) echo "arm64" ;;
    armv7*)        echo "armv7" ;;
    armv6*)        echo "armv6" ;;
    i?86)          echo "386" ;;
    *)             echo "$arch" ;;
  esac
}

###
# Versions

# True if version $1 >= version $2. Compares up to three numeric parts and
# ignores suffixes ("0.60 (debian)", "3.5a").
_tools_version_ge() {
  local IFS=.
  local -a have want
  read -r -a have <<< "${1%% *}"
  read -r -a want <<< "${2%% *}"

  local i x y
  for i in 0 1 2; do
    x="${have[i]:-0}"; x="${x%%[!0-9]*}"; x="${x:-0}"
    y="${want[i]:-0}"; y="${y%%[!0-9]*}"; y="${y:-0}"
    (( 10#$x > 10#$y )) && return 0
    (( 10#$x < 10#$y )) && return 1
  done
  return 0
}

###
# Network: curl or wget, whichever exists

_tools_have_downloader() {
  command -v curl >/dev/null 2>&1 || command -v wget >/dev/null 2>&1
}

# Download $1 to file $2
_tools_download() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL -o "$2" "$1"
  else
    wget -q -O "$2" "$1"
  fi
}

# Prints the latest release tag of GitHub repo $1 (owner/name), by reading
# where /releases/latest redirects to. Avoids the API and its rate limit.
# Follows every redirect and uses the last one: a renamed or moved repo
# (e.g. facebook/PathPicker -> meta/PathPicker) first redirects to its new
# name, and only then to the release.
_tools_latest_tag() {
  local url="${SHELLRC_GITHUB_URL}/$1/releases/latest"
  local location

  if command -v curl >/dev/null 2>&1; then
    location="$(curl -sIL "$url" | tr -d '\r' | awk 'tolower($1) == "location:" { print $2 }' | tail -1)"
  else
    location="$(wget -S --spider "$url" 2>&1 | tr -d '\r' | awk 'tolower($1) == "location:" { print $2 }' | tail -1)"
  fi

  [[ "$location" == */releases/tag/* ]] || return 1
  echo "${location##*/}"
}

# Verify $2 (a file in the current directory) against checksum file $1
_tools_verify() {
  local line
  line="$(awk -v name="$2" 'substr($0, 67) == name && substr($0, 65, 1) == " " && substr($0, 66, 1) ~ /[ *]/ { print }' "$1")" || return 1
  [[ -n "$line" ]] || return 1

  if command -v sha256sum >/dev/null 2>&1; then
    echo "$line" | sha256sum -c - >/dev/null 2>&1
  elif command -v shasum >/dev/null 2>&1; then
    echo "$line" | shasum -a 256 -c - >/dev/null 2>&1
  else
    info "No sha256sum or shasum; can't verify $2"
    return 1
  fi
}

###
# Fetch kinds. Each kind is a pair of functions, picked by TOOL_KIND:
#   _tools_url_<kind> TAG VERSION OS ARCH   print the download URL
#   _tools_unpack_<kind> FILE DEST          put the files in DEST
#
#   asset-tarball  a release asset .tar.gz (prebuilt binaries)
#   asset-file     a release asset that is the command itself
#   source         the tag's source tarball (scripts)

_tools_url_asset-tarball() {
  local asset
  asset="$(tool_asset_name "$2" "$3" "$4")" || return 1
  echo "${SHELLRC_GITHUB_URL}/${TOOL_REPO}/releases/download/$1/${asset}"
}

_tools_unpack_asset-tarball() {
  tar -xzf "$1" -C "$2"
}

_tools_url_asset-file() {
  _tools_url_asset-tarball "$@"
}

_tools_unpack_asset-file() {
  cp "$1" "$2/${TOOL_PATH}" || return 1
  chmod +x "$2/${TOOL_PATH}"
}

_tools_url_source() {
  echo "${SHELLRC_GITHUB_URL}/${TOOL_REPO}/archive/refs/tags/$1.tar.gz"
}

_tools_unpack_source() {
  tar -xzf "$1" -C "$2" --strip-components 1
}

###
# Locating copies

# PATH without any ~/.shellrc entries, so we find only system copies
_tools_system_path() {
  local entry result=""
  local IFS=:
  for entry in $PATH; do
    [[ "$entry" == "${SHELLRC_PATH}" || "$entry" == "${SHELLRC_PATH}/"* ]] && continue
    result="${result:+$result:}$entry"
  done
  echo "$result"
}

_tools_system_command() {
  local system_path
  system_path="$(_tools_system_path)"
  PATH="$system_path" command -v "${TOOL_COMMAND}"
}

# Version of the local copy, from the name of the directory "current" points to
_tools_local_version() {
  local current="${TOOLS_OPT}/${TOOL_COMMAND}/current"
  local executable="${TOOLS_BIN}/${TOOL_COMMAND}"
  [[ -L "$current" && -f "$current/${TOOL_PATH}" && -x "$current/${TOOL_PATH}" ]] || return 1
  [[ -L "$executable" && -x "$executable" ]] || return 1
  [[ "$(readlink "$executable")" == "../${TOOL_COMMAND}/current/${TOOL_PATH}" ]] || return 1
  local version
  version="$(basename "$(readlink "$current")")" || return 1
  echo "${version%.repair-*}"
}

###
# Prompting: yes by default, and yes without asking under -y or with no TTY

_tools_ask() {
  [[ "${TOOLS_ASSUME_YES}" == "true" ]] && return 0
  [[ -t 0 ]] || return 0

  local answer
  user "$1 [Y/n]"
  read -r answer
  [[ -z "$answer" || "$answer" == [Yy]* ]]
}

###
# Replace a symlink without following a destination that points to a
# directory. GNU mv uses -T; BSD/macOS mv uses -h.
_tools_replace_link() {
  local source="$1" destination="$2"
  if mv -T -- "$source" "$destination" 2>/dev/null; then
    return 0
  fi
  mv -h "$source" "$destination"
}

# Publish a validated installation. The caller owns the staging directory.
# Use a unique directory for same-version repairs, so the active directory
# never needs to be removed before publication.
_tools_publish() {
  local stage="$1" version="$2"
  local directory="$TOOLS_OPT/$TOOL_COMMAND"
  local current="$directory/current"
  local executable="$TOOLS_BIN/$TOOL_COMMAND"
  local expected_link="../$TOOL_COMMAND/current/$TOOL_PATH"
  local destination="$directory/$version" sequence=0
  local created_command=false

  if [[ -e "$current" || -L "$current" ]]; then
    [[ -L "$current" ]] || { info "$TOOL_COMMAND: current is not a symlink"; return 1; }
  fi
  if [[ -e "$executable" || -L "$executable" ]]; then
    [[ -L "$executable" && "$(readlink "$executable")" == "$expected_link" ]] ||
      { info "$TOOL_COMMAND: command path is not managed; leaving it alone"; return 1; }
  fi

  while [[ -e "$destination" || -L "$destination" ]]; do
    sequence=$((sequence + 1))
    destination="$directory/$version.repair-$sequence"
  done

  mv "$stage/payload" "$destination" || return 1
  if ! ln -s "$(basename "$destination")" "$stage/current"; then
    rm -rf "$destination"
    return 1
  fi

  # The stable command link can be installed before switching current.
  # If the switch fails, remove only a command link we just created.
  if [[ ! -L "$executable" ]]; then
    if ! ln -s "$expected_link" "$executable"; then
      rm -rf "$destination"
      return 1
    fi
    created_command=true
  fi

  if ! _tools_replace_link "$stage/current" "$current"; then
    if [[ "$created_command" == true ]]; then
      unlink "$executable" || info "$TOOL_COMMAND: could not remove incomplete command link"
    fi
    rm -rf "$destination" || info "$TOOL_COMMAND: could not remove unpublished version"
    return 1
  fi

  # Publication succeeded. Cleanup failures are nonfatal.
  local old
  for old in "$directory"/*; do
    [[ "$old" == "$destination" || "$old" == "$current" ]] && continue
    rm -rf "$old" || info "$TOOL_COMMAND: could not remove $old"
  done
  return 0
}

# Download and extract in a private staging directory on the same filesystem
# as the final installation. A failed fetch cannot replace a working tool.
_tools_fetch() (
  local os="$1" arch="$2" tag="${3:-}"
  if [[ -z "$tag" ]] && ! tag="$(_tools_latest_tag "$TOOL_REPO")"; then
    info "$TOOL_COMMAND: couldn't find the latest release of $TOOL_REPO"
    return 1
  fi
  local version="${tag#v}"
  if [[ ! "$version" =~ ^[0-9]+([.][0-9]+)*([a-zA-Z0-9._-]*)$ ]]; then
    info "$TOOL_COMMAND: unsupported release tag $tag"
    return 1
  fi

  local url
  if ! url="$("_tools_url_$TOOL_KIND" "$tag" "$version" "$os" "$arch")"; then
    info "$TOOL_COMMAND: no $TOOL_REPO build for $os/$arch"
    return 1
  fi

  local directory="$TOOLS_OPT/$TOOL_COMMAND" stage
  mkdir -p "$directory" "$TOOLS_BIN" || { info "$TOOL_COMMAND: cannot create installation directories"; return 1; }
  stage="$(mktemp -d "$directory/.stage.XXXXXXXX")" || { info "$TOOL_COMMAND: cannot create staging directory"; return 1; }
  trap 'rm -rf -- "$stage"' EXIT
  mkdir "$stage/payload" || return 1
  local file="${url##*/}"

  if ! _tools_download "$url" "$stage/$file"; then
    info "$TOOL_COMMAND: download failed: $url"
    return 1
  fi

  if declare -F tool_checksums_name >/dev/null; then
    local sums
    sums="$(tool_checksums_name "$version")" || return 1
    if ! _tools_download "${url%/*}/$sums" "$stage/$sums" \
        || ! (cd "$stage" && _tools_verify "$sums" "$file"); then
      info "$TOOL_COMMAND: checksum check failed; not installing"
      return 1
    fi
  fi

  if ! "_tools_unpack_$TOOL_KIND" "$stage/$file" "$stage/payload" \
      || [[ ! -f "$stage/payload/$TOOL_PATH" || ! -x "$stage/payload/$TOOL_PATH" ]]; then
    info "$TOOL_COMMAND: unpacking failed"
    return 1
  fi

  if ! _tools_publish "$stage" "$version"; then
    info "$TOOL_COMMAND: publication failed"
    return 1
  fi

  success "$TOOL_COMMAND $version installed into $TOOLS_OPT"
)

###
# Cygwin: we don't download Windows builds; point at Cygwin's own installer.
_tools_cygwin_hint() {
  local installer
  for installer in apt-cyg cyg-apt; do
    command -v "$installer" >/dev/null 2>&1 || continue
    info "${TOOL_COMMAND}: not installed. If Cygwin packages it: ${installer} install ${TOOL_COMMAND}"
    return
  done
  info "${TOOL_COMMAND}: not installed. Install it with Cygwin's setup if you want it."
}

###
# Decide what to do for the tool currently loaded. MODE is install or update.
#
# Prefer a sufficient system copy. Otherwise use a valid managed copy,
# checking for updates only in update mode, or offer to fetch one.

# Retire only the known managed command link and its version directory.
# Do not remove unrelated files occupying the command path.
_tools_retire_local() {
  local executable="${TOOLS_BIN}/${TOOL_COMMAND}"
  local directory="${TOOLS_OPT}/${TOOL_COMMAND}"

  if [[ -L "$executable" && "$(readlink "$executable")" == "../${TOOL_COMMAND}/current/${TOOL_PATH}" ]]; then
    unlink "$executable" || { info "${TOOL_COMMAND}: could not remove managed command link"; return 1; }
  fi

  [[ -e "$directory" || -L "$directory" ]] || return 0
  # The tool directory belongs to the optional-tool installer.
  rm -rf "$directory" || { info "${TOOL_COMMAND}: could not remove managed installation"; return 1; }
  success "${TOOL_COMMAND}: retired redundant managed installation"
}
_tools_process() {
  local mode="$1"
  local os arch
  os="$(_tools_os)"
  arch="$(_tools_arch)"

  local system_command="" system_version=""
  if system_command="$(_tools_system_command)"; then
    system_version="$(tool_version "$system_command")" || system_version=""
    if [[ "$system_version" =~ ^[0-9]+([.][0-9]+)* ]] && _tools_version_ge "$system_version" "${TOOL_MIN_VERSION}"; then
      _tools_retire_local || return 1
      success "${TOOL_COMMAND}: using system ${system_version}"
      return 0
    fi
  fi

  local local_version
  if local_version="$(_tools_local_version)"; then
    [[ "$mode" == "update" ]] || { success "${TOOL_COMMAND}: using local ${local_version}"; return; }

    local tag
    if ! tag="$(_tools_latest_tag "${TOOL_REPO}")"; then
      info "${TOOL_COMMAND}: couldn't check for a newer release"
      return
    fi
    if _tools_version_ge "$local_version" "${tag#v}"; then
      success "${TOOL_COMMAND}: local ${local_version} is the latest"
      return
    fi
    _tools_fetch "$os" "$arch" "$tag"
    return
  fi


  if [[ "$os" == "cygwin" ]]; then
    _tools_cygwin_hint
    return
  fi

  # A tool can say it can't run here (e.g. a missing interpreter)
  local unusable
  if declare -F tool_requirements >/dev/null && ! unusable="$(tool_requirements)"; then
    info "${TOOL_COMMAND}: ${unusable}; skipping"
    return
  fi

  if ! _tools_have_downloader; then
    info "${TOOL_COMMAND}: no curl or wget to fetch it with; skipping"
    return
  fi

  local reason="not installed"
  if [[ -n "$system_command" ]]; then
    reason="system version is insufficient or unknown (need ${TOOL_MIN_VERSION})"
  fi

  if ! _tools_ask "${TOOL_COMMAND}: ${reason}. Fetch the latest into ${TOOLS_OPT}?"; then
    info "${TOOL_COMMAND}: skipped; 'shellrc tools' fetches it later"
    return
  fi

  _tools_fetch "$os" "$arch"
}

# Run MODE (install or update) for every tool in tools.d. Each tool runs in
# a subshell so one tool's variables and hooks can't leak into the next.
process_tools() {
  local mode="$1"
  local tool_file

  for tool_file in "${SHELLRC_PATH}/dotfiles/tools.d/"*.sh; do
    [[ -e "$tool_file" ]] || continue
    ( source "$tool_file" && _tools_process "$mode" )
  done
}
