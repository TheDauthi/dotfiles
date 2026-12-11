# PathPicker (fpp): pick file paths out of command output. Used by the tmux
# C-f binding and the tmux-fpp plugin. Python 3 scripts, so the tag's source
# tarball works everywhere python3 does.
TOOL_COMMAND=fpp
# Moved from facebook/PathPicker; the old name still redirects
TOOL_REPO=meta/PathPicker
# Older versions defaulted to Python 2. (The 0.9.5 release reports 0.9.2.)
TOOL_MIN_VERSION=0.9.2
TOOL_KIND=source
TOOL_PATH=fpp

tool_version() {
  "$1" --version | awk '{print $3}'
}

tool_requirements() {
  command -v python3 >/dev/null 2>&1 || { echo "needs python3"; return 1; }
}
