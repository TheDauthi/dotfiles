# Machine settings: create a template once, then load it.
initialize_settings() {
  SETTINGS_FILE="${SHELLRC_PATH}/local.d/settings.sh"
  if [[ ! -e "${SETTINGS_FILE}" ]]; then
    cat > "${SETTINGS_FILE}" <<'SETTINGS' || fail "Cannot create ${SETTINGS_FILE}"
# Machine settings for ~/.shellrc. Loaded before anything else, so every
# part of the config sees them. Uncomment and change what you need.

# SHELLRC_INSTALL_MODE=managed    configuration ownership: managed or integrated
# SHELLRC_MANAGED_COMPONENTS=""   explicit application ownership (bash zsh vim tmux)
# SHELLRC_FZF_INTEGRATION=1       fzf key bindings and completion (0: off)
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

# Explicit command-line selection overrides the stored setting.
resolve_install_mode() {
  _shellrc_previous_install_mode="${SHELLRC_INSTALL_MODE:-managed}"
  SHELLRC_INSTALL_MODE="${1:-$_shellrc_previous_install_mode}"
  case "$SHELLRC_INSTALL_MODE" in
    managed|integrated) ;;
    *) fail "Invalid SHELLRC_INSTALL_MODE: $SHELLRC_INSTALL_MODE (expected managed or integrated)" ;;
  esac
}

# Append only on an explicit mode change, keeping user settings intact.
persist_install_mode() {
  [[ -n "$1" && "$SHELLRC_INSTALL_MODE" != "$_shellrc_previous_install_mode" ]] || return 0
  printf '\n# Installation configuration ownership\nSHELLRC_INSTALL_MODE=%s\n' "$SHELLRC_INSTALL_MODE" >> "$SETTINGS_FILE" ||
    fail "Cannot save installation mode in $SETTINGS_FILE"
}

# Record explicit ownership even in managed mode, so a later switch to
# integrated mode retains independently requested components.
persist_managed_component() {
  local component="$1"
  case " ${SHELLRC_MANAGED_COMPONENTS:-} " in
    *" $component "*) return 0 ;;
  esac
  local previous_component
  for previous_component in ${SHELLRC_MANAGED_COMPONENTS:-}; do
    case "$previous_component" in bash|zsh|vim|tmux) ;; *) fail "Invalid managed component: $previous_component" ;; esac
  done
  SHELLRC_MANAGED_COMPONENTS="${SHELLRC_MANAGED_COMPONENTS:+$SHELLRC_MANAGED_COMPONENTS }$component"
  printf '\n# Explicitly managed application components\nSHELLRC_MANAGED_COMPONENTS="%s"\n' "$SHELLRC_MANAGED_COMPONENTS" >> "$SETTINGS_FILE" ||
    fail "Cannot save managed components in $SETTINGS_FILE"
}
