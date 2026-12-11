# fasd: jump to frecent files and directories (j, v, and fasd's aliases).
# whjvenyl/fasd is the maintained fork of the archived clvv/fasd. It's pure
# shell, so the tag's source tarball works on every platform.
TOOL_COMMAND=fasd
TOOL_REPO=whjvenyl/fasd
# The v2.0.0 release's script still reports itself as 1.0.4. Debian's
# package is the original 1.0.1, so a fetched copy wins over it.
TOOL_MIN_VERSION=1.0.4
TOOL_KIND=source
TOOL_PATH=fasd

tool_version() {
  "$1" --version
}
