# Machine settings: create a template once, then load it.
initialize_settings() {
  SETTINGS_FILE="${SHELLRC_PATH}/local.d/settings.sh"
  if [[ ! -e "${SETTINGS_FILE}" ]]; then
    cat > "${SETTINGS_FILE}" <<'SETTINGS' || fail "Cannot create ${SETTINGS_FILE}"
# Machine settings for ~/.shellrc. Loaded before anything else, so every
# part of the config sees them. Uncomment and change what you need.

# SHELLRC_FZF_INTEGRATION=1       fzf key bindings and completion (0: off)
# SHELLRC_HISTORY=1              improve shell history defaults (0: off)
# SHELLRC_HISTORY=1               improved persistent history (0: preserve)
# SHELLRC_PROMPT=auto             prompt selection: auto, force, off
# SHELLRC_UMASK=022               file creation mask (empty: preserve inherited)
# SHELLRC_EMACS_MODE=1            emacs editing for tmux compatibility (0: preserve)
# SHELLRC_SUDO_PRESERVE_ENV=1     carry TMUX and SSH_AUTH_SOCK through sudo (0: off)
# SHELLRC_TMUX_ATTACH=1           attach new interactive shells to tmux (0: off)
# SHELLRC_TMUX_MODE=grouped       tmux sessions: grouped (each terminal its own
#                                 view) or shared (all terminals mirror one)
# SHELLRC_EDITOR=                 force the editor 'edit' uses, e.g. "vim"
# SHELLRC_PACKAGE_GROUPS=         package groups offered by install/update;
#                                 default: the 'default' line of
#                                 install.d/packages.list
# SHELLRC_GNU_TOOLS=1             macOS: GNU tools ahead of BSD ones (0: off)
# ZSH_THEME=                      zsh with oh-my-zsh: use this theme instead of
#                                 shellrc's prompt, e.g. "robbyrussell"
# SHELLRC_OMZ_PLUGINS="git sublime dircycle"
#                                 zsh with oh-my-zsh: plugins to load
# SHELLRC_OFFER_OMZ=1             install: offer oh-my-zsh if it's missing (0: don't)
SETTINGS
    success "Created ${SETTINGS_FILE}"
  fi
  # shellcheck source=/dev/null
  source "${SETTINGS_FILE}"
}
