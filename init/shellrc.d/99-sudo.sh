# Carry tmux and ssh-agent through sudo unless disabled or already customized.
[ "${SHELLRC_SUDO_PRESERVE_ENV:-1}" = 1 ] || return 0
_shellrc_has_command_override sudo && return 0
command -v sudo >/dev/null 2>&1 || return 0

# --preserve-env must come before "$@".
function sudo {
  command sudo --preserve-env=TMUX,SSH_AUTH_SOCK "$@"
}
