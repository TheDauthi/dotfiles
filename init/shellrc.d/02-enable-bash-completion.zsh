# Completion system. oh-my-zsh (or a distro zshrc) may have set it up
# already; running compinit twice only slows startup.
if (( ! $+functions[compdef] )); then
  # Load complist before compinit so the menu-select widget is available.
  zmodload zsh/complist
  # More specific context styles take precedence over this broad default.
  if ! zstyle -a ':completion:*' menu _shellrc_menu_style; then
    zstyle ':completion:*' menu select
  fi
  unset _shellrc_menu_style
  autoload -Uz compinit && compinit
fi

# bash completion scripts work in zsh through bashcompinit
(( $+functions[complete] )) || { autoload -Uz bashcompinit && bashcompinit; }
