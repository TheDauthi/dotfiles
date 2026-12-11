# Local smoke tests

Run `./tests/run` from a checkout on Linux. Bash is required; Zsh is tested when available. Tests copy the working tree into a temporary HOME and run the minimal installer without a terminal. No root, Docker or hosted CI is required. Startup diagnostics are printed for inspection; the initial smoke tests assert successful execution and core helper availability, not the absence of every diagnostic. Run in a disposable VM or container for stronger isolation: a temporary HOME is not a filesystem sandbox.
