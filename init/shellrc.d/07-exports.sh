# Make some commands not show up in history
export HISTIGNORE="ls:cd:cd -:pwd:exit:date:* --help";

# Use UTF-8 if it's available. A UTF-8 locale that's already in effect
# (from the system or your ssh client) is left alone; otherwise LANG is set
# to the first of these the machine actually has, so a missing locale
# never causes "cannot change locale" warnings. LC_ALL is never set: it's
# for one-off overrides and would cancel any other LC_* settings.
_locale_effective="${LC_ALL:-${LC_CTYPE:-$LANG}}"
case "$_locale_effective" in
  *[Uu][Tt][Ff]-8*|*[Uu][Tt][Ff]8*) ;;
  *)
    # locale -a spells them e.g. "en_US.utf8"; compare case- and dash-blind
    _locale_available="$(locale -a 2>/dev/null | tr '[:upper:]' '[:lower:]' | tr -d '-')"
    for _locale_candidate in en_US.UTF-8 C.UTF-8; do
      _locale_loose="$(echo "$_locale_candidate" | tr '[:upper:]' '[:lower:]' | tr -d '-')"
      if echo "$_locale_available" | grep -qx "$_locale_loose"; then
        export LANG="$_locale_candidate"
        break
      fi
    done
    ;;
esac
unset _locale_effective _locale_available _locale_candidate _locale_loose

export MANPAGER="less -X";
