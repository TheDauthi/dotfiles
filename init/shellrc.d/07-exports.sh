# Prefer an installed UTF-8 locale if the effective locale isn't UTF-8.
# Never replace LC_ALL or LC_CTYPE; they take precedence over LANG.
_shellrc_default_locale() {
  local effective_locale="${LC_ALL:-${LC_CTYPE:-${LANG:-}}}"
  case "$effective_locale" in
    *[Uu][Tt][Ff]-8*|*[Uu][Tt][Ff]8*) return 0 ;;
  esac
  [ -z "${LC_ALL:-}${LC_CTYPE:-}" ] || return 0

  local installed_locale preferred_locale="" fallback_locale=""
  while IFS= read -r installed_locale; do
    case "$installed_locale" in
      [Ee][Nn]_[Uu][Ss].[Uu][Tt][Ff]-8|[Ee][Nn]_[Uu][Ss].[Uu][Tt][Ff]8)
        preferred_locale="$installed_locale" ;;
      [Cc].[Uu][Tt][Ff]-8|[Cc].[Uu][Tt][Ff]8)
        fallback_locale="$installed_locale" ;;
    esac
  done < <(command locale -a 2>/dev/null)

  if [ -n "$preferred_locale" ]; then
    export LANG="$preferred_locale"
  elif [ -n "$fallback_locale" ]; then
    export LANG="$fallback_locale"
  fi
}

_shellrc_default_locale
export MANPAGER="${MANPAGER-less -X}"
