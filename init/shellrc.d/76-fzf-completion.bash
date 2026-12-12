[ "${SHELLRC_FZF_INTEGRATION:-1}" = 1 ] || return 0

# fzf key bindings (CTRL-T, CTRL-R, ALT-C) and fuzzy completion for bash
if ! command -v fzf >/dev/null 2>&1; then
  return
fi

# Empty trigger: fzf's fuzzy completion runs on plain Tab (it's registered
# with complete -F, so readline's own Tab binding stays as it is)
export FZF_COMPLETION_TRIGGER="${FZF_COMPLETION_TRIGGER-}"

# fzf 0.48+ prints its own integration. Older versions need the scripts
# their package ships; the paths are Debian/Ubuntu, Fedora and Arch.
_fzf_integration="$(fzf --bash 2>/dev/null)"
if [ -n "$_fzf_integration" ]; then
  eval "$_fzf_integration"
else
  for _fzf_dir in /usr/share/doc/fzf/examples /usr/share/fzf/shell /usr/share/fzf; do
    [ -f "$_fzf_dir/key-bindings.bash" ] || continue
    source "$_fzf_dir/key-bindings.bash"
    [ -f "$_fzf_dir/completion.bash" ] && source "$_fzf_dir/completion.bash"
    break
  done
fi
unset _fzf_integration _fzf_dir

if declare -F _fzf_dir_completion >/dev/null && ! complete -p tree >/dev/null 2>&1; then
  complete -F _fzf_dir_completion -o default -o bashdefault tree
fi
