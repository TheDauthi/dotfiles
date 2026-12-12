shellrc startup order

Each interactive shell (.bashrc / .zshrc) runs these in order:

1. `init/init` — bootstrap: machine settings (`local.d/settings.sh`),
   platform detection, PATH helpers, then
   an optional `shell.conf.d/init.<shell>` hook and `init.d/`. Must be sourced from your
   shell's startup file.
2. `shellrc.d/` — the main config, loaded for every shell.
3. `platform.d/$OSTYPE/` — platform overrides.
4. `local.d/` — machine-specific settings; not part of the repo.
5. `login.d/` — things that take over the terminal (tmux auto-attach).

## init/init

init/init is the first script run by shellrc. It must be added manually to
your shell's startup script (.zshrc, .bashrc).

## init/shell.conf.d

Optional shell-specific bootstrap hooks (`init.bash`, `init.zsh`), sourced
once before `init.d/` if present. No hooks are required by the current
configuration; module extension selection is handled by the shared loader.

## init/init.d

Run during init/init, before other major startup processes
(e.g. oh-my-zsh).

## init/shellrc.d

Loaded for each shell instance, recursively in sorted full-path order. Each shell loads the files
whose extension it understands: .sh and .bash for bash, .sh and .zsh for zsh.

## platform.d

Overrides for specific platforms, loaded after shellrc.d. Most useful on
Cygwin for replacing slow functions with faster ones.

## local.d

Machine-specific config, loaded after platform.d so it wins.

`local.d/settings.sh` is special: it holds the `SHELLRC_*` switches
(tmux attach and mode, editor, package groups, GNU tools on macOS) and is
also loaded first of all by init/init, so even the earliest steps see them.
The installer creates a commented template and reads it too.

## login.d

Loaded last, so it sees everything above, including local.d. Meant for
things that take over the terminal: if a script there attaches to tmux, the
outer shell waits until you detach, and the shells inside tmux load the full
config themselves.
