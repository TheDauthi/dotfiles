# Tools fetched by the installer (tools.d) go ahead of system copies, which
# is the point: we only fetch one when the system's is missing or too old.
pathprepend "$HOME/.shellrc/opt/bin"

# Prepend bin immediately
# This allows us to use a local tmux
pathprepend "$HOME/bin"
