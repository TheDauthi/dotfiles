# Perl: plenv + perl-build
LANGENV_NAME="Perl"
LANGENV_COMMAND="plenv"
LANGENV_REPO="https://github.com/tokuhirom/plenv.git"
LANGENV_PLUGINS="
  perl-build=https://github.com/tokuhirom/Perl-Build.git
  plenv-update=https://github.com/hfm/plenv-update.git
"
LANGENV_DEFAULT_PACKAGES=""
LANGENV_DEFAULT_PACKAGES_FILE="default-packages"
LANGENV_PACKAGE_GROUPS="build"

# Stable Perl releases have an even minor version (5.40.x, not 5.41.x)
langenv_latest() {
  "$1" install -l 2>/dev/null | awk '{ $1 = $1 } /^5\.[0-9]+\.[0-9]+$/' | awk -F. '$2 % 2 == 0' \
    | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1
}
