# Local smoke tests

Run `./tests/run` from a checkout on Linux, or `./tests/run --verbose` for full successful command output. Failed commands display their captured diagnostics automatically. Bash is required; Zsh is tested when available. Tests copy the working tree into a temporary HOME and run the minimal installer without a terminal. No root, Docker or hosted CI is required. Startup diagnostics are available in verbose mode; the initial smoke tests assert successful execution and core helper availability, not the absence of every diagnostic. Run in a disposable VM or container for stronger isolation: a temporary HOME is not a filesystem sandbox.

## Startup benchmark

Run `./tests/benchmark [iterations]` (default 30) for average wall-clock startup time with and without shellrc, in a temporary HOME with a minimal installation. Three warmup runs precede each measurement. This includes shell process launch overhead and whatever optional system tools are installed, but excludes oh-my-zsh and automatic tmux attachment. It is a diagnostic, not a pass/fail performance threshold. Compare results on the same machine under similar load.

The smoke suite also installs into a separate HOME containing spaces and checks interactive and login-profile startup, recursive local module loading, and the shellrc bin directory on PATH. Bash login-profile testing sources the managed profile explicitly to avoid system `/etc/profile` scripts that reset HOME.
