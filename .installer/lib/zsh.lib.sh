# Installer helpers; sourced by install.

# zsh works without oh-my-zsh, but it's nicer with it. zshrc finds it in
# ~/.oh-my-zsh. At a terminal (and without -y), offer to clone it; a "no"
# is saved in settings.sh so it isn't asked again. Otherwise just show how.
offer_oh_my_zsh() {
  command -v zsh >/dev/null 2>&1 || return
  [[ -n "${ZSH:-}" && -e "${ZSH}/oh-my-zsh.sh" ]] && return
  [[ -e "${HOME}/.oh-my-zsh/oh-my-zsh.sh" || -e "${SHELLRC_PATH}/oh-my-zsh/oh-my-zsh.sh" ]] && return
  [[ "${SHELLRC_OFFER_OMZ:-1}" == "0" ]] && return

  local url="https://github.com/ohmyzsh/ohmyzsh.git"

  if [[ ! -t 0 || "${TOOLS_ASSUME_YES:-}" == "true" ]] || ! command -v git >/dev/null 2>&1; then
    info "zsh is installed but oh-my-zsh isn't. Everything works without it; to add it:"
    info "  git clone ${url} ~/.oh-my-zsh"
    return
  fi

  local answer
  user "zsh: install oh-my-zsh into ~/.oh-my-zsh? (works without it) [Y/n]"
  read -r answer
  if [[ "${answer}" == [Nn]* ]]; then
    echo "SHELLRC_OFFER_OMZ=0" >> "${SETTINGS_FILE}"
    success "Not asking again (SHELLRC_OFFER_OMZ=0 in ${SETTINGS_FILE})"
    return
  fi

  install_oh_my_zsh
}

install_oh_my_zsh() {
  if [[ -n "${ZSH:-}" && -e "${ZSH}/oh-my-zsh.sh" ]] ||
      [[ -e "${HOME}/.oh-my-zsh/oh-my-zsh.sh" || -e "${SHELLRC_PATH}/oh-my-zsh/oh-my-zsh.sh" ]]; then
    success "oh-my-zsh is already installed"
    return 0
  fi
  command -v zsh >/dev/null 2>&1 || fail "Install zsh before installing oh-my-zsh"
  command -v git >/dev/null 2>&1 || fail "Installing oh-my-zsh requires git"
  if git clone -q --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "${HOME}/.oh-my-zsh"; then
    success "Installed oh-my-zsh; new managed zsh shells will use it"
  else
    info "Couldn't clone oh-my-zsh"
    return 1
  fi
}
