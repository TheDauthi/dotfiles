# Bash completion for shellrc Docker commands.
_shellrc_docker_complete_bash() {
  local command="${COMP_WORDS[0]}" current="${COMP_WORDS[COMP_CWORD]}" index=1 action scope=auto state=running candidates= word
  COMPREPLY=()
  case "$command" in
    dk|dkc)
      [ "$command" != dkc ] || scope=compose
      if [ "$COMP_CWORD" -eq 1 ]; then
        candidates="$(_shellrc_docker_completion_commands "$scope")"
        COMPREPLY=($(compgen -W "$candidates" -- "$current"))
        return 0
      fi
      action="${COMP_WORDS[1]}"
      index=2
      case "$action" in
        sh|ex|fsi|fse) ;;
        volume) [ "$command" = dk ] || return 0 ;;
        *) return 0 ;;
      esac ;;
    dksh|dkex|dkfsi|dkfse) action="${command#dk}" ;;
    dcsh|dcex|dcfsi|dcfse) action="${command#dc}"; scope=compose ;;
    docker-helper) action=volume; index=2
      if [ "$COMP_CWORD" -eq 1 ]; then
        COMPREPLY=($(compgen -W 'volume help' -- "$current")); return 0
      fi ;;
  esac
  if [ "$action" = volume ]; then
    if [ "$COMP_CWORD" -eq "$index" ]; then
      candidates='clone shell inspect-files export import create inspect ls prune rm update'
    elif [ "$COMP_CWORD" -eq "$((index + 1))" ] && [ "${COMP_WORDS[index]}" != import ]; then
      candidates="$(docker volume ls --quiet 2>/dev/null)"
      [ "${COMP_WORDS[index]}" != shell ] || candidates="$candidates --write"
    elif [ "${COMP_WORDS[index]}" = shell ] && [ "${COMP_WORDS[index+1]}" = --write ]; then
      candidates="$(docker volume ls --quiet 2>/dev/null)"
    fi
  else
    case "$action" in fsi|fse) state=all; [ "$scope" = compose ] || scope=docker ;; esac
    while [ "$index" -lt "$COMP_CWORD" ]; do
      word="${COMP_WORDS[index]}"
      case "$word" in
        -u|--user|-w|--workdir|-e|--env|--env-file|--index|--detach-keys|--output) index=$((index + 2)); continue ;;
        -*) ;;
        *) [ "$scope" = compose ] && { [ "$action" = fsi ] || [ "$action" = fse ]; } || return 0 ;;
      esac
      index=$((index + 1))
    done
    if [ "$index" -le "$COMP_CWORD" ]; then
      candidates="$(_shellrc_docker_completion_targets "$scope" "$state" | sort -u)"
      case "$current:$action" in
        -*:sh|-*:ex) candidates='--user --workdir --env --env-file --index --interactive --tty --detach --privileged' ;;
        -*:fse) candidates='--accessible --output' ;;
      esac
    fi
  fi
  COMPREPLY=($(compgen -W "$candidates" -- "$current"))
  return 0
}

for _shellrc_docker_command in dk dkc dksh dkex dkfsi dkfse dcsh dcex dcfsi dcfse docker-helper; do
  complete -p "$_shellrc_docker_command" >/dev/null 2>&1 ||
    complete -F _shellrc_docker_complete_bash "$_shellrc_docker_command"
done
unset _shellrc_docker_command
