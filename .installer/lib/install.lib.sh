link_file() {
  local src=$1 
  local dst=$2
  
  _link_file $src $dst

  action="$?"

  # The only case we -actually- skip is "skip"
  if [[ "$action" -eq 1 ]]; then
    success "Skipping $src to $dst"
    return 0;
  fi
  
  if [[ "$action" -eq 2 ]]; then
    mv "$dst" "$dst.$(date --utc +%FT%TZ)"
    success "Backed up $dst"
  elif [[ "$action" -eq 3 ]]; then
    unlink_or_remove "$dst"
    success "removed $dst"
  fi

  ln -s "$src" "$dst"
  return 0;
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
  local currentSrc="$(readlink $dst)"

  local _link=0 _skip=1 _backup=2 _overwrite=3

  if [[ ! -f "$dst" ]] && [[ ! -d "$dst" ]] && [[ ! -L "$dst" ]]; then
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

  user "File already exists: $dst ($(basename "$src")), what do you want to do?\n\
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
    DOTFILE="${SHELLRC_PATH}/dotfiles/${SRC}"
    DOTFILE=$(real_to_abspath "${HOME}" "${DOTFILE}")
    link_file "${DOTFILE}" "${DEST}"
  done
}

remove_legacy_plugin_links() {
  # Bundled plugins (fasd, fzf, PathPicker) moved to tools.d. Remove the
  # links older installs made to them; nothing else in plugins/ is touched.
  for link in "${SHELLRC_PATH}/plugins"/*; do
    [[ -L "$link" ]] || continue
    [[ "$(readlink "$link")" == ../dotfiles/files/plugins/* ]] || continue
    unlink "$link"
    success "Removed old plugin link $(basename "$link")"
  done
}
