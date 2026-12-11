# fzf: fuzzy finder, used by the shell key bindings and functions in
# shellrc.d/75-fzf.sh and 76-fzf-completion.*. Prebuilt release binaries.
TOOL_COMMAND=fzf
TOOL_REPO=junegunn/fzf
# 0.48 added the built-in shell integration (fzf --bash / --zsh) and 0.53
# added --tmux, which our functions use in place of the fzf-tmux script.
TOOL_MIN_VERSION=0.53.0
TOOL_KIND=asset-tarball
TOOL_PATH=fzf

tool_version() {
  "$1" --version | awk '{print $1}'
}

# Release assets look like fzf-0.74.5-linux_amd64.tar.gz
tool_asset_name() {
  local version="$1" os="$2" arch="$3"

  case "$os" in
    linux|darwin|freebsd|openbsd) ;;
    *) return 1 ;;
  esac

  case "$arch" in
    amd64|arm64|armv7|armv6|ppc64le|s390x|riscv64|loong64) ;;
    *) return 1 ;;
  esac

  echo "fzf-${version}-${os}_${arch}.tar.gz"
}

tool_checksums_name() {
  echo "fzf_$1_checksums.txt"
}
