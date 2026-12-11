# Completion system. oh-my-zsh (or a distro zshrc) may have set it up
# already; running compinit twice only slows startup.
(( $+functions[compdef] )) || { autoload -Uz compinit && compinit; }

# bash completion scripts work in zsh through bashcompinit
(( $+functions[complete] )) || { autoload -Uz bashcompinit && bashcompinit; }
