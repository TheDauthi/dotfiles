[ "${SHELLRC_FZF_INTEGRATION:-1}" = 1 ] || return 0

# fzf key bindings (CTRL-T, CTRL-R, ALT-C) and fuzzy completion for zsh
if ! command -v fzf >/dev/null 2>&1; then
  return
fi

export FZF_COMPLETION_TRIGGER="${FZF_COMPLETION_TRIGGER-}"
if [ -z "${FZF_CTRL_R_OPTS+x}" ]; then
  export FZF_CTRL_R_OPTS="--preview 'echo {}' --preview-window down:3:hidden:wrap --bind '?:toggle-preview'"
fi

# fzf 0.48+ prints its own integration. Older versions need the scripts
# their package ships; the paths are Debian/Ubuntu, Fedora and Arch.
_fzf_integration="$(fzf --zsh 2>/dev/null)"
if [ -n "$_fzf_integration" ]; then
  eval "$_fzf_integration"
else
  for _fzf_dir in /usr/share/doc/fzf/examples /usr/share/fzf/shell /usr/share/fzf; do
    [ -f "$_fzf_dir/key-bindings.zsh" ] || continue
    source "$_fzf_dir/key-bindings.zsh"
    [ -f "$_fzf_dir/completion.zsh" ] && source "$_fzf_dir/completion.zsh"
    break
  done
fi
unset _fzf_integration _fzf_dir

# Keep native Zsh completion on Tab, including menu selection.
# fzf still provides its file and history widgets on Ctrl-T and Ctrl-R.
if (( $+widgets[fzf-completion] )) && [[ -n "${fzf_default_completion:-}" ]]; then
  bindkey '^I' "$fzf_default_completion"
fi
