# Ruby: rbenv + ruby-build
LANGENV_NAME="Ruby"
LANGENV_COMMAND="rbenv"
LANGENV_REPO="https://github.com/rbenv/rbenv.git"
LANGENV_PLUGINS="
  ruby-build=https://github.com/rbenv/ruby-build.git
  rbenv-vars=https://github.com/rbenv/rbenv-vars.git
  rbenv-default-gems=https://github.com/rbenv/rbenv-default-gems.git
  rbenv-update=https://github.com/rkh/rbenv-update.git
"
LANGENV_DEFAULT_PACKAGES="bundler pry byebug"
LANGENV_DEFAULT_PACKAGES_FILE="default-gems"
LANGENV_PACKAGE_GROUPS="build build-ruby"

# 'rbenv install -l' lists the latest release of each series; the last
# plain version number is the newest stable one
langenv_latest() {
  "$1" install -l 2>/dev/null | awk '{ $1 = $1 } /^[0-9]+\.[0-9]+\.[0-9]+$/ { last = $0 } END { print last }'
}
