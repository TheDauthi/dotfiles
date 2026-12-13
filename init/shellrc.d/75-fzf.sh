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


# Modified version where you can press
#   - CTRL-O to open with `open` command,
#   - CTRL-E or Enter key to open with the $EDITOR
fo() {
  local out file key
  IFS=$'\n' out=($(_fzf_popup --query="$1" --exit-0 --expect=ctrl-o,ctrl-e))
  key=$(head -1 <<< "$out")
  file=$(head -2 <<< "$out" | tail -1)
  if [ -n "$file" ]; then
    [ "$key" = ctrl-o ] && open "$file" || ${EDITOR:-vim} "$file"
  fi
}

# fuzzy grep open via ag
vag() {
  local file

  file="$(ag --nobreak --noheading $@ | fzf -0 -1 | awk -F: '{print $1 " +" $2}')"

  if [[ -n $file ]]
  then
     vim $file
  fi
}

# cdf - cd into the directory of the selected file
cdf() {
   local file
   local dir
   file=$(fzf +m -q "$1") && dir=$(dirname "$file") && cd "$dir"
}

# fh - repeat history
fh() {
  eval $( ([ -n "$ZSH_NAME" ] && fc -l 1 || history) | fzf +s --tac | sed 's/ *[0-9]* *//')
}

# fbr - checkout git branch (including remote branches), sorted by most recent commit, limit 30 last branches
fbr() {
  local branches branch
  branches=$(git for-each-ref --count=30 --sort=-committerdate refs/heads/ --format="%(refname:short)") &&
  branch=$(echo "$branches" | _fzf_popup +m) &&
  git checkout $(echo "$branch" | sed "s/.* //" | sed "s#remotes/[^/]*/##")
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
