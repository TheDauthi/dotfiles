####
# zsh history. Plain zsh keeps none (no HISTFILE, SAVEHIST=0); oh-my-zsh and
# the zsh-newuser-install ~/.zshrc set these. Only fill what's missing.
[[ -n "$HISTFILE" ]] || HISTFILE="$HOME/.zsh_history"
(( SAVEHIST > 0 )) || SAVEHIST=10000
(( HISTSIZE >= SAVEHIST )) || HISTSIZE=$SAVEHIST

# Like bash's ignoreboth: skip space-prefixed commands and repeats
setopt hist_ignore_space hist_ignore_dups
