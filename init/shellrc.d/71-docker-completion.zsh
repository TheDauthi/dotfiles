# Native Zsh completion for shellrc Docker commands.
_shellrc_docker_complete_zsh() {
  local command="$words[1]" action scope=auto state=running index=2 word candidate_text
  local -a candidates
  case "$command" in
    dk|dkc)
      [[ "$command" != dkc ]] || scope=compose
      if (( CURRENT == 2 )); then
        candidate_text="$(_shellrc_docker_completion_commands "$scope")"
        candidates=("${(@f)candidate_text}")
        compadd -- "${candidates[@]}"
        return
      fi
      action="$words[2]"
      index=3
      case "$action" in
        sh|ex|fsi|fse) ;;
        volume) [[ "$command" == dk ]] || return 0 ;;
        *)
          # Delegate ordinary subcommands to installed native Docker completion.
          if [[ "$scope" == compose ]]; then
            words=(docker compose "${words[@]:1}")
            (( CURRENT++ ))
          else
            words[1]=docker
          fi
          _docker
          return ;;
      esac ;;
    dksh|dkex|dkfsi|dkfse) action="${command#dk}" ;;
    dcsh|dcex|dcfsi|dcfse) action="${command#dc}"; scope=compose ;;
    docker-helper)
      action=volume; index=3
      if (( CURRENT == 2 )); then compadd -- volume help; return; fi ;;
  esac
  if [[ "$action" == volume ]]; then
    if (( CURRENT == index )); then
      compadd -- clone shell inspect-files export import create inspect ls prune rm update
    elif (( CURRENT == index + 1 )) && [[ "$words[index]" != import ]]; then
      candidate_text="$(docker volume ls --quiet 2>/dev/null)" || return
      candidates=("${(@f)candidate_text}")
      [[ "$words[index]" != shell ]] || candidates+=(--write)
      compadd -- "${candidates[@]}"
    elif [[ "$words[index]" == shell && "$words[index+1]" == --write ]]; then
      candidate_text="$(docker volume ls --quiet 2>/dev/null)" || return
      candidates=("${(@f)candidate_text}")
      compadd -- "${candidates[@]}"
    else
      _message 'new destination volume name'
    fi
    return
  fi
  case "$action" in fsi|fse) state=all; [[ "$scope" == compose ]] || scope=docker ;; esac
  while (( index < CURRENT )); do
    word="$words[index]"
    case "$word" in
      -u|--user|-w|--workdir|-e|--env|--env-file|--index|--detach-keys|--output) (( index += 2 )); continue ;;
      -*) ;;
      *) [[ "$scope" == compose && ( "$action" == fsi || "$action" == fse ) ]] || return 0 ;;
    esac
    (( index++ ))
  done
  (( index <= CURRENT )) || return 0
  case "$PREFIX:$action" in
    -*:sh|-*:ex) compadd -- --user --workdir --env --env-file --index --interactive --tty --detach --privileged; return ;;
    -*:fse) compadd -- --accessible --output; return ;;
  esac
  candidate_text="$(_shellrc_docker_completion_targets "$scope" "$state" | sort -u)"
  candidates=("${(@f)candidate_text}")
  compadd -- "${candidates[@]}"
}

(( $+functions[compdef] )) || return 0
for _shellrc_docker_command in dk dkc dksh dkex dkfsi dkfse dcsh dcex dcfsi dcfse docker-helper; do
  (( $+_comps[$_shellrc_docker_command] )) ||
    compdef _shellrc_docker_complete_zsh "$_shellrc_docker_command"
done
unset _shellrc_docker_command
