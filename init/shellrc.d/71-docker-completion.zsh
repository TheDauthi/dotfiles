# Native Zsh completion for docker-helper; do not replace user completion.
_shellrc_docker_helper_zsh() {
  local -a volumes
  local volume_names
  case "$CURRENT" in
    2) compadd -- volume help ;;
    3)
      [[ "$words[2]" == volume ]] || return 0
      compadd -- clone help
      ;;
    4)
      [[ "$words[2]" == volume && "$words[3]" == clone ]] || return 0
      volume_names="$(docker volume ls --quiet)" || return
      volumes=("${(@f)volume_names}")
      compadd -- "${volumes[@]}"
      ;;
    5)
      [[ "$words[2]" == volume && "$words[3]" == clone ]] || return 0
      _message 'new destination volume name'
      ;;
  esac
}

(( $+functions[compdef] )) || return 0
(( $+_comps[docker-helper] )) || compdef _shellrc_docker_helper_zsh docker-helper
