####
# zsh prompt: user@host:path$ in the Debian style, git status on the right.
#
# Plain zsh only (no oh-my-zsh needed). If an oh-my-zsh theme is chosen
# (ZSH_THEME, e.g. in local.d/settings.sh), that theme's prompt is left alone.
#
# The prompt ends in "$" (or "#" for root) plus a non-breaking space; tmux's
# C-o (copy-last.conf) searches for "$" plus that space to find where the
# previous command started. The bash prompt ends the same way.
[[ -n "$ZSH_THEME" ]] && return

setopt prompt_subst

# %(!.a.b): a for root, b otherwise. Bytes for the non-breaking space, so
# this works in any locale.
PROMPT='%B%(!.%F{red}.%F{green})%n%F{green}@%m%f:%F{blue}%~%f%b%(!.#.$)'$'\xc2\xa0'

# Git on the right: oh-my-zsh's full status when it's loaded, else the
# branch (and action, e.g. rebase) from zsh's built-in vcs_info.
if (( $+functions[git_prompt_info] && $+functions[git_prompt_status] )); then
  RPROMPT='${return_status}$(git_prompt_info)$(git_prompt_status)%{$reset_color%}'
  return
fi

autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' formats '%F{yellow}%b%f'
zstyle ':vcs_info:git:*' actionformats '%F{yellow}%b|%a%f'
(( ${precmd_functions[(Ie)vcs_info]} )) || precmd_functions+=(vcs_info)
RPROMPT='${vcs_info_msg_0_}'
