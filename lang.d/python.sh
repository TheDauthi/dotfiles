# Python: pyenv (python-build is built in)
LANGENV_NAME="Python"
LANGENV_COMMAND="pyenv"
LANGENV_REPO="https://github.com/pyenv/pyenv.git"
LANGENV_PLUGINS="
  pyenv-update=https://github.com/pyenv/pyenv-update.git
  pyenv-default-packages=https://github.com/jawshooah/pyenv-default-packages.git
"
LANGENV_DEFAULT_PACKAGES="pip"
LANGENV_DEFAULT_PACKAGES_FILE="default-packages"
LANGENV_PACKAGE_GROUPS="build build-python"

# Newest plain X.Y.Z (skips dev, rc and free-threaded "t" builds)
langenv_latest() {
  "$1" install -l 2>/dev/null | awk '{ $1 = $1 } /^[0-9]+\.[0-9]+\.[0-9]+$/' | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1
}
