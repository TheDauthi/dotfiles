# fzf comes from the system or from ~/.shellrc/opt (see tools.d/fzf.sh)
if ! command -v fzf >/dev/null 2>&1; then
  return
fi

# FZF_TMUX makes fzf's own key bindings open in tmux through the fzf-tmux
# script. Release binaries don't ship that script (packages usually do), so
# only ask for it when it exists.
if [ -z "${FZF_TMUX+x}" ] && command -v fzf-tmux >/dev/null 2>&1; then
  export FZF_TMUX=1
fi

# Our functions show fzf in a tmux popup when they can: that needs fzf 0.53+
# (--tmux) and tmux 3.3+. Otherwise they run fzf normally.
_fzf_popup_opts=""
if [ -n "$TMUX" ] \
    && "$HOME/.shellrc/dotfiles/libexec/tmux-version-at-least" 3 3 \
    && fzf --help 2>&1 | grep -q -- '--tmux'; then
  _fzf_popup_opts="--tmux"
fi

_fzf_popup() {
  # Deliberately unquoted: expands to --tmux or to nothing
  fzf $_fzf_popup_opts "$@"
}

_shellrc_default_alias ft _fzf_popup

# CTRL-T preview: bat if present (Debian's batcat is linked as bat by the
# installer), then highlight, then plain cat; directories fall through to tree.
if [ -z "${FZF_CTRL_T_OPTS+x}" ]; then
  export FZF_CTRL_T_OPTS="--preview '(bat --color=always --style=plain --line-range=:200 {} 2> /dev/null || highlight -O ansi -l {} 2> /dev/null || cat {} || tree -C {}) 2> /dev/null | head -200'"
fi


# Open a selected file with the desktop's default application.
_shellrc_open_file() {
  if is_osx; then
    open "$1"
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$1"
  elif command -v wslview >/dev/null 2>&1; then
    wslview "$1"
  else
    printf 'fo: no desktop file opener available\n' >&2
    return 1
  fi
}

# Enter/Ctrl-E opens in EDITOR; Ctrl-O uses the desktop opener.
fo() {
  local selection key file
  selection="$(_fzf_popup +m --query="${1:-}" --exit-0 --expect=ctrl-o,ctrl-e)" || return
  case "$selection" in *$'\n'*) ;; *) return 1 ;; esac
  key="${selection%%$'\n'*}"
  file="${selection#*$'\n'}"
  [ -n "$file" ] || return 1
  case "$key" in
    ctrl-o) _shellrc_open_file "$file" ;;
    *) eval "${EDITOR:-vi} \"\$file\"" ;;
  esac
}

# Search with ripgrep (preferred) or ag. Keep the historical Vim line-jump
# behavior. Parse filename:line:text, including spaces in filenames.
_shellrc_vag_search() {
  if command -v rg >/dev/null 2>&1; then
    rg --color=never --no-heading --with-filename --line-number "$@"
  elif command -v ag >/dev/null 2>&1; then
    ag --nocolor --nobreak --noheading --filename --numbers "$@"
  else
    printf 'vag: install ripgrep or the_silver_searcher\n' >&2
    return 127
  fi
}

vag() {
  [ "$#" -gt 0 ] || { printf 'Usage: vag PATTERN [PATH ...]\n' >&2; return 2; }
  local selection file remainder line
  selection="$(_shellrc_vag_search "$@" | _fzf_popup +m -0 -1 \
    --delimiter=: --preview 'bat --color=always --style=numbers --highlight-line {2} -- {1} 2>/dev/null || cat -- {1}' \
    --preview-window 'right,60%,+{2}/2')" || return
  [ -n "$selection" ] || return 1
  file="${selection%%:*}"
  remainder="${selection#*:}"
  line="${remainder%%:*}"
  case "$line" in ''|*[!0-9]*) printf 'vag: cannot identify matching line\n' >&2; return 1 ;; esac
  [ -f "$file" ] || { printf 'vag: cannot identify matching file\n' >&2; return 1; }
  vim "+$line" -- "$file"
}

# Change into the directory of a selected file.
cdf() {
  local file directory
  file="$(_fzf_popup +m --query="${1:-}")" || return
  [ -n "$file" ] || return 1
  if [ -d "$file" ]; then
    cd -- "$file"
    return
  fi
  directory="$(dirname -- "$file")" || return
  cd -- "$directory"
}

# Select a history entry, then let the shell recover its original command.
# fc -ln preserves quoting and multiline commands instead of parsing text.
fh() {
  local selection history_number history_command
  if [ -n "${ZSH_VERSION:-}" ]; then
    selection="$(fc -l 1 | _fzf_popup +m --no-sort --tac)" || return
  else
    selection="$(history | _fzf_popup +m --no-sort --tac)" || return
  fi
  history_number="$(printf '%s\n' "$selection" | awk 'NR == 1 {print $1}')" || return
  case "$history_number" in ''|*[!0-9]*) return 1 ;; esac
  history_command="$(fc -ln "$history_number" "$history_number")" || return
  [ -n "$history_command" ] || return 1
  eval "$history_command"
}

# Include local and remote branches, excluding symbolic remote HEAD refs.
fbr() {
  local branches branch local_branch
  branches="$(git for-each-ref --sort=-committerdate --format='%(refname)%09%(symref)' refs/heads/ refs/remotes/)" || return
  branches="$(printf '%s\n' "$branches" | awk -F '\t' '$1 != "" && $2 == "" {print $1}' | head -30)"
  [ -n "$branches" ] || return 1
  branch="$(printf '%s\n' "$branches" | _fzf_popup +m)" || return
  case "$branch" in
    refs/heads/*) git checkout "${branch#refs/heads/}" ;;
    refs/remotes/*)
      local_branch="${branch#refs/remotes/}"
      local_branch="${local_branch#*/}"
      if git show-ref --verify --quiet "refs/heads/$local_branch"; then
        if [ "$(git for-each-ref --format='%(upstream)' "refs/heads/$local_branch")" = "$branch" ]; then
          git checkout "$local_branch"
        else
          printf 'fbr: local branch %s already exists with a different upstream\n' "$local_branch" >&2
          return 1
        fi
      else
        git checkout -b "$local_branch" --track "$branch"
      fi ;;
    *) return 1 ;;
  esac
}

# Enhance only the shortcuts that shellrc initialized, never caller aliases.
# fasd's multi-token ranking is unchanged; pass search arguments separately.
if command -v fasd >/dev/null 2>&1; then
  if [ "${_shellrc_fasd_v_owned:-0}" = 1 ] &&
      [ "$(alias v 2>/dev/null)" = "${_shellrc_fasd_v_alias:-}" ]; then
    unalias v 2>/dev/null || :
    function v {
      if [ "$#" -gt 0 ]; then
        fasd -f -e "${EDITOR:-vi}" "$@" && return 0
      fi
      local selected_file
      selected_file="$(fasd -Rfl "$@" | fzf -1 -0 --no-sort +m)" || return 1
      [ -n "$selected_file" ] || return 1
      vi "$selected_file"
    }
  fi
  if [ "${_shellrc_fasd_j_owned:-0}" = 1 ] &&
      [ "$(alias j 2>/dev/null)" = "${_shellrc_fasd_j_alias:-}" ] &&
      typeset -f fasd_cd >/dev/null 2>&1; then
    unalias j 2>/dev/null || :
    function j {
      if [ "$#" -gt 0 ]; then
        fasd_cd -d "$@" && return 0
      fi
      local selected_directory
      selected_directory="$(fasd -Rdl "$@" | fzf -1 -0 --no-sort +m)" || return 1
      [ -n "$selected_directory" ] || return 1
      cd -- "$selected_directory"
    }
  fi
fi
