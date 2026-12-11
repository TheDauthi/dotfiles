# Our own bin directories, ahead of everything else. Resulting order:
#   ~/bin, ~/.local/bin, ~/.shellrc/opt/bin, (macOS: GNU tools, Homebrew), system
#
# ~/.shellrc/opt/bin: tools fetched by the installer (tools.d), there because
# the system's copy is missing or too old, so they should win.
pathprepend "$HOME/.shellrc/opt/bin"

# ~/.local/bin: where pipx, pip --user and others install commands
pathprepend "$HOME/.local/bin"

# ~/bin: your own scripts and overrides (e.g. a local tmux) come first
pathprepend "$HOME/bin"
