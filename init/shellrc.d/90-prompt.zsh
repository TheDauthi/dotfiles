# Replace known stock prompts, leaving themes and unfamiliar prompts alone.
_shellrc_should_set_zsh_prompt() {
  case "${SHELLRC_PROMPT:-auto}" in
    force) return 0 ;;
    auto) ;;
    *) return 1 ;;
  esac
  [[ -z "${ZSH_THEME:-}" && -z "${RPROMPT:-}" ]] || return 1
  case "$PROMPT" in
    '%m%# ' | '%n@%m %1~ %# ') return 0 ;;
  esac
  return 1
}

_shellrc_should_set_zsh_prompt || return 0

setopt prompt_subst

# %(!.a.b): a for root, b otherwise. Bytes for the non-breaking space, so
# this works in any locale.
if [[ -n "${NO_COLOR:-}" || -z "${TERM:-}" || "$TERM" = dumb ]]; then
  PROMPT='%n@%m:%~%(!.#.$)'

# Git on the right: oh-my-zsh's full status when it's loaded, else the
# branch (and action, e.g. rebase) from zsh's built-in vcs_info.
if (( _shellrc_prompt_color && $+functions[git_prompt_info] && $+functions[git_prompt_status] )); then
  RPROMPT='${return_status}$(git_prompt_info)$(git_prompt_status)%{$reset_color%}'
  unset _shellrc_prompt_color
  return
fi

autoload -Uz vcs_info
zstyle ':vcs_info:*' enable git
if (( _shellrc_prompt_color )); then
  zstyle ':vcs_info:git:*' formats '%F{yellow}%b%f'
  zstyle ':vcs_info:git:*' actionformats '%F{yellow}%b|%a%f'
else
  zstyle ':vcs_info:git:*' formats '%b'
  zstyle ':vcs_info:git:*' actionformats '%b|%a'
fi
unset _shellrc_prompt_color
(( ${precmd_functions[(Ie)vcs_info]} )) || precmd_functions+=(vcs_info)
RPROMPT='${vcs_info_msg_0_}'
\xc2\xa0'
  _shellrc_prompt_color=0
else
  PROMPT='%B%(!.%F{red}.%F{green})%n%F{green}@%m%f:%F{blue}%~%f%b%(!.#.$)'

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
\xc2\xa0'
  _shellrc_prompt_color=1
fi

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
