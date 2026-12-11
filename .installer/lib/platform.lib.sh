# Installer helpers; sourced by install.

# macOS: ask once whether Homebrew's GNU tools should go ahead of the BSD
# ones, and record the answer in settings.sh. No terminal (curl | bash):
# don't ask; the default (yes) applies.
ask_gnu_tools() {
  [[ "$(uname -s)" == "Darwin" ]] || return
  grep -q '^[[:space:]]*SHELLRC_GNU_TOOLS=' "${SETTINGS_FILE}" && return
  [[ -t 0 ]] || return

  local answer value=1
  user "macOS: put Homebrew's GNU tools (ls, find, sed, grep, awk...) ahead of the BSD ones? [Y/n]"
  read -r answer
  [[ "${answer}" == [Nn]* ]] && value=0

  echo "SHELLRC_GNU_TOOLS=${value}" >> "${SETTINGS_FILE}"
  success "Saved SHELLRC_GNU_TOOLS=${value} in ${SETTINGS_FILE}"
}

# macOS still ships bash 3.2 (2007) as /bin/bash. If that's the login
# shell, suggest zsh, the macOS default and this config's main shell. We
# don't change shells for you.
note_old_bash() {
  [[ "$(uname -s)" == "Darwin" ]] || return

  local login_shell
  login_shell="$(dscl . -read "/Users/${USER}" UserShell 2>/dev/null | awk '{ print $2 }')"
  login_shell="${login_shell:-${SHELL}}"
  [[ "${login_shell##*/}" == "bash" ]] || return

  local major
  major="$("${login_shell}" -c 'echo "${BASH_VERSINFO[0]}"' 2>/dev/null)"
  [[ "${major:-0}" -lt 4 ]] || return

  info "Your login shell is ${login_shell}, bash ${major}.x from 2007. zsh is the macOS default"
  info "and this config's main shell; to switch: chsh -s /bin/zsh"
}
