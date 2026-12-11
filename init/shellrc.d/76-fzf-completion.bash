if [[ ! -e "${HOME}/.shellrc/plugins/fzf" ]]; then
  return
fi

if ! command -v fzf >/dev/null 2>&1; then
  return
fi



# Auto-completion
# ---------------
[[ $- == *i* ]] && source "${HOME}/.shellrc/plugins/fzf/shell/completion.bash" 2> /dev/null

# Key bindings
# ------------
source "${HOME}/.shellrc/plugins/fzf/shell/key-bindings.bash"

complete -F _fzf_dir_completion -o default -o bashdefault tree

# Empty trigger: fzf's completion (registered with complete -F above) runs
# on plain Tab. The \C-g / \C-i binds that used to follow were copied from
# the zsh file; in bash, fzf-completion isn't a readline function and
# $fzf_default_completion doesn't exist, so they only unbound Tab.
export FZF_COMPLETION_TRIGGER=''
