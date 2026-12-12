link_file() {
  local src="$1" dst="$2" action=0

  [[ -e "$src" ]] || fail "Missing link source: $src"
  _link_file "$src" "$dst" || action=$?

  case "$action" in
    0) ;;
    1)
      success "Skipping $src to $dst"
      return 0
      ;;
    2)
      backup_file "$dst"
      ;;
    3)
      unlink_or_remove "$dst" || fail "Cannot remove $dst"
      success "Removed $dst"
      ;;
    *) fail "Unknown link action: $action" ;;
  esac

  [[ ! -e "$dst" && ! -L "$dst" ]] || fail "Destination still exists: $dst"
  ln -s "$src" "$dst" || fail "Cannot link $src to $dst"
}

# Keep every backup, including multiple installations in the same second.
backup_file() {
  local destination="$1" timestamp backup_path sequence=0
  timestamp="$(date -u +%Y%m%dT%H%M%SZ)" || fail "Cannot generate backup timestamp"
  backup_path="$destination.$timestamp"

  while [[ -e "$backup_path" || -L "$backup_path" ]]; do
    sequence=$((sequence + 1))
    backup_path="$destination.$timestamp.$sequence"
  done

  mv "$destination" "$backup_path" || fail "Cannot back up $destination"
  success "Backed up $destination to $backup_path"
}

# Some non-GNU systems insist that deleting the contents of
# a directory symlink is correct. That's not POSIX-compliant
unlink_or_remove() {
  local destination=$1
  if [ -L "$destination" ]; then
    unlink "$destination"
  else
    rm -rf "$destination"
  fi  
}

_link_file() {
  local src=$1 dst=$2
  local currentSrc
  currentSrc="$(readlink "$dst" 2>/dev/null)" || currentSrc=""

  local _link=0 _skip=1 _backup=2 _overwrite=3

  if [[ ! -e "$dst" && ! -L "$dst" ]]; then
    return $_link;
  fi

  if [ "$currentSrc" == "$src" ]; then
    return $_skip;
  fi

  if [[ "$overwrite_all" == "true" ]]; then
    return $_overwrite
  fi

  if [[ "$backup_all" == "true" ]]; then
    return $_backup
  fi

  if [[ "$skip_all" == "true" ]]; then
    return $_skip
  fi

  # Without a terminal there's nobody to ask (and under curl | bash, stdin
  # is the script itself, so reading it would eat the installer). Leave
  # existing files alone.
  if [[ ! -t 0 ]]; then
    return $_skip
  fi

  local action=

  user "File already exists: $dst ($(basename "$src")), what do you want to do?

  [s]kip, [S]kip all, [o]verwrite, [O]verwrite all, [b]ackup, [B]ackup all?"

  read -n 1 action
  # A one-key answer doesn't echo a newline; end the prompt line ourselves
  echo

  case "$action" in
    o )
      return $_overwrite
      ;;
    O )
      overwrite_all="true";
      return $_overwrite
      ;;
    b )
      return $_backup
      ;;
    B )
      backup_all="true"
      return $_backup
      ;;
    s )
      return $_skip
      ;;
    S )
      skip_all="true"
      return $_skip
      ;;
    * )
      ;;
  esac
  return $_skip
}

install_shellrc_links() {
  cd "${SHELLRC_PATH}" || fail "Cannot cd to ${SHELLRC_PATH}"

  link_file "dotfiles/bin" "bin"

  declare -a paths=("init" "init.d" "login.d" "platform.d" "shell.conf.d" "shellrc.d" )

  for path in "${paths[@]}"; do
    link_file "dotfiles/init/${path}" "${path}"
  done
}

install_dotfile_links() {
  cd "${HOME}" || fail "Cannot cd to ${HOME}"

  declare -a DOTMAP=(
    ".bashrc=files/bash/bashrc"
    ".bash_profile=files/bash/bash_profile"
    ".zshrc=files/zsh/zshrc"
    ".vimrc=files/vim/vimrc"
    ".tmux.conf=files/tmux/tmux.conf"
    ".tmuxrc=files/tmux/tmuxrc"
  )

  for filemap in "${DOTMAP[@]}"; do
    DEST="${filemap%%=*}"
    SRC="${filemap#*=}"
    link_file ".shellrc/dotfiles/${SRC}" "${DEST}"
  done
}

remove_legacy_plugin_links() {
  # Bundled plugins (fasd, fzf, PathPicker) moved to tools.d. Remove the
  # links older installs made to them; nothing else in plugins/ is touched.
  for link in "${SHELLRC_PATH}/plugins"/*; do
    [[ -L "$link" ]] || continue
    [[ "$(readlink "$link")" == ../dotfiles/files/plugins/* ]] || continue
    unlink "$link" || fail "Cannot remove legacy plugin link $link"
    success "Removed old plugin link $(basename "$link")"
  done
}

show_integration_instructions() {
  [[ "$SHELLRC_INSTALL_MODE" == integrated ]] || return 0
  info "Integrated installation: application configuration was left untouched."
  info "Add these lines to your interactive Bash or Zsh startup file:"
  info '  source "$HOME/.shellrc/init"'
  info '  shellrc_load'
  info "See startup.md in the dotfiles checkout for split initialization."
}
