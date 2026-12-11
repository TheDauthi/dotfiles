# Installer helpers; sourced by install.

# tmux plugins: clone TPM, then let TPM install the plugins listed in
# tmuxrc/tpm.conf so it manages them from then on. Optional: tmux works
# without them, so a missing tool or a failed clone only prints a note.
install_tmux_plugins() {
  local tpm_dir="${SHELLRC_PATH}/tmux/plugins/tpm"

  if ! command -v tmux >/dev/null 2>&1; then
    info "tmux not found; skipping tmux plugins"
    return
  fi

  # $2+0 turns "3.5a" into 3.5
  if tmux -V | awk '{exit !($2+0 < 3.1)}'; then
    info "$(tmux -V): using the reduced config (3.1+ extras are off)"
  fi

  if ! command -v git >/dev/null 2>&1; then
    info "git not found; skipping tmux plugins"
    return
  fi

  if [[ ! -d "${tpm_dir}" ]]; then
    if ! git clone -q https://github.com/tmux-plugins/tpm "${tpm_dir}"; then
      info "Couldn't clone TPM; skipping tmux plugins"
      return
    fi
  fi

  # A private tmux socket dir, so TPM reads our freshly linked config rather
  # than whatever tmux server the user already has running.
  local socket_dir
  socket_dir="$(mktemp -d)"

  if env -u TMUX TMUX_TMPDIR="${socket_dir}" "${tpm_dir}/bin/install_plugins" >/dev/null; then
    success "tmux plugins installed"
  else
    info "TPM couldn't install every plugin; press prefix + I inside tmux to retry"
  fi

  # Update mode: TPM itself, then every plugin
  if [[ "${install_mode}" == "update" ]]; then
    git -C "${tpm_dir}" pull -q --ff-only || info "Couldn't update TPM"
    if env -u TMUX TMUX_TMPDIR="${socket_dir}" "${tpm_dir}/bin/update_plugins" all >/dev/null; then
      success "tmux plugins updated"
    else
      info "TPM couldn't update every plugin; press prefix + U inside tmux to retry"
    fi
  fi

  rm -rf "${socket_dir}"
}
