# Use lesspipe only when the caller has not configured a preprocessor.
# An explicitly empty value is also a preference.
if [ -z "${LESSOPEN+x}${LESSCLOSE+x}" ] && [ -x /usr/bin/lesspipe ]; then
  eval "$(SHELL=/bin/sh /usr/bin/lesspipe)"
fi

# Default pager options, without replacing the caller's configuration.
export LESS="${LESS--FSXRc}"
