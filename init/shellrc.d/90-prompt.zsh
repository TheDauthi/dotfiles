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

_shellrc_set_zsh_prompt() {
  local prompt_color=1
  setopt prompt_subst
  if [[ -n "${NO_COLOR:-}" || -z "${TERM:-}" || "$TERM" = dumb ]]; then
    PROMPT='%n@%m:%~%(!.#.$)'$'\xc2\xa0'
    prompt_color=0
  else
    PROMPT='%B%(!.%F{red}.%F{green})%n%F{green}@%m%f:%F{blue}%~%f%b%(!.#.$)'$'\xc2\xa0'
  fi

  # Prefer the existing oh-my-zsh Git helpers for colored prompts.
  if (( prompt_color && $+functions[git_prompt_info] && $+functions[git_prompt_status] )); then
    RPROMPT='${return_status}$(git_prompt_info)$(git_prompt_status)%{$reset_color%}'
    return 0
  fi

  autoload -Uz vcs_info
  zstyle ':vcs_info:*' enable git
  if (( prompt_color )); then
    zstyle ':vcs_info:git:*' formats '%F{yellow}%b%f'
    zstyle ':vcs_info:git:*' actionformats '%F{yellow}%b|%a%f'
  else
    zstyle ':vcs_info:git:*' formats '%b'
    zstyle ':vcs_info:git:*' actionformats '%b|%a'
  fi
  typeset -ga precmd_functions
  (( ${precmd_functions[(Ie)vcs_info]} )) || precmd_functions+=(vcs_info)
  RPROMPT='${vcs_info_msg_0_}'
}

if _shellrc_should_set_zsh_prompt; then
  _shellrc_set_zsh_prompt
fi
