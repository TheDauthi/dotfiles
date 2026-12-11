# Node: nodenv + node-build (installs prebuilt binaries, so no build group)
LANGENV_NAME="Node"
LANGENV_COMMAND="nodenv"
LANGENV_REPO="https://github.com/nodenv/nodenv.git"
LANGENV_PLUGINS="
  node-build=https://github.com/nodenv/node-build.git
  nodenv-update=https://github.com/nodenv/nodenv-update.git
  nodenv-default-packages=https://github.com/nodenv/nodenv-default-packages.git
  nodenv-package-rehash=https://github.com/nodenv/nodenv-package-rehash.git
  nodenv-vars=https://github.com/nodenv/nodenv-vars.git
"
LANGENV_DEFAULT_PACKAGES=""
LANGENV_DEFAULT_PACKAGES_FILE="default-packages"
LANGENV_PACKAGE_GROUPS=""

# Latest stable means LTS here: Node's LTS lines are the even majors
langenv_latest() {
  "$1" install -l 2>/dev/null | awk '{ $1 = $1 } /^[0-9]+\.[0-9]+\.[0-9]+$/' | awk -F. '$1 % 2 == 0' \
    | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1
}
