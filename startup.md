# Shellrc startup order

## Integrating with your own Bash or Zsh configuration

Source the bootstrap, then load the features and login modules:

```sh
source "$HOME/.shellrc/init"
shellrc_load
```

For more control, place your own plugin setup after the bootstrap, then
load features and apply final overrides before login:

```sh
source "$HOME/.shellrc/init"
# Your plugin or framework initialization here.
shellrc_load_features
# Your final overrides here.
shellrc_login
```

`shellrc_login` also loads features if needed. `shellrc_load` loads both
phases in one discovery pass when neither has run. Each phase runs at most
once per shell, including recursive calls. These functions are intended for
interactive shell startup. Automatic tmux attachment remains enabled by
default; set `SHELLRC_TMUX_ATTACH=0` in machine settings or a local override,
or use `LC_SHELLRC_TMUX_ATTACH=0` for a connection. Login may block until
attachment ends, so keep it last.

The managed startup files use the same API. They still configure optional
oh-my-zsh themselves. Individual module defaults (including prompt ownership)
are being reviewed separately.

## Load order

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
loaded once by init/init, so even the earliest steps see them. The normal
local.d module pass skips this file. Settings assigned by your own startup
file after bootstrap take precedence over machine settings; other local.d
modules still run later and can override them. The installer creates a
commented template and reads it separately.

## Shell defaults

`SHELLRC_UMASK` defaults to `022`; set it to another mask or to an empty
string to preserve the inherited mask. `SHELLRC_EMACS_MODE` defaults to `1`
for compatibility with the historical tmux bindings. Set it to `0` to leave
the existing editing mode alone, independently of automatic tmux attachment.
Set these in machine settings or after bootstrap and before feature loading.

## History

`SHELLRC_HISTORY=1` (default) improves persistent history in Bash and Zsh.
Recognized stock limits are increased to 32768; other configured sizes
are retained where possible. Explicitly disabled history is left alone.
Bash appends history after existing prompt hooks, preserving their
representation. Zsh saves incrementally unless sharing or timed incremental
saving is already configured. Set `SHELLRC_HISTORY=0` before feature loading
to leave native history configuration untouched. Stock-value detection
is heuristic; an intentionally selected stock value cannot be distinguished
from the original default.

## Prompt selection

`SHELLRC_PROMPT=auto` (default) replaces recognized bare Bash and Zsh
defaults, including macOS defaults, while preserving distribution-configured
Bash prompts, unfamiliar prompts, Bash PROMPT_COMMAND, Zsh right prompts,
and configured oh-my-zsh themes. `off` leaves prompts and terminal titles
alone. `force` assigns the shellrc prompt even when another prompt is set;
it does not remove third-party hooks that may subsequently overwrite it.
Set the option before feature loading.

Shellrc-owned prompts use a non-breaking space delimiter for tmux copy-last.
Preserved prompts may not support that binding. NO_COLOR and TERM=dumb
disable shellrc prompt colors. Minishell should explicitly select its own
prompt when implemented.

## Command colors and listing aliases

Shellrc preserves existing LS_COLORS, CLICOLOR, aliases and functions when
installing color and listing defaults. A nonempty NO_COLOR prevents shellrc
from adding color options; it does not erase existing preferences. Listing
aliases share the detected GNU or BSD ls color option, or use no color
option if neither is supported.

## Command replacements and wrappers

Prefer Perl rename (`prename`) when available, unless a caller already has
a rename alias or function. Shellrc no longer maps ack to ag. Bash mount
formatting requires column and leaves existing aliases/functions alone.
`SHELLRC_SUDO_PRESERVE_ENV=1` (default) adds TMUX and SSH_AUTH_SOCK to sudo's
preserve-env list, subject to sudo policy; set it to `0` to disable the
wrapper. Existing sudo aliases and functions are preserved.

## History

`SHELLRC_HISTORY=1` (default) improves stock history limits to 32768,
enables duplicate/space suppression defaults and incremental persistence.
Custom limits, history paths and Bash exclusion settings are retained.
Bash appends its history writer after existing prompt hooks, including
indexed-array hooks. Zsh retains existing share_history and
inc_append_history_time settings rather than enabling conflicting options.
Set `SHELLRC_HISTORY=0` before feature loading to leave all history
configuration alone. Stock numeric values cannot be distinguished from
intentional choices of the same values; use the opt-out in that case.

## Completion defaults

Bash loads system bash-completion before shellrc completion definitions.
Git and SSH prefer existing or system definitions, falling back to bundled
scripts when unavailable. The shellrc upto command also preserves an
existing completion registration. Standalone Zsh defaults to native interactive menu selection when initializing
its own completion system, without replacing an existing menu style. Existing
completion frameworks retain ownership. Zsh retains native completion initialization
and bashcompinit for compatibility pending a consumer audit.

## Fzf defaults

Set `SHELLRC_FZF_INTEGRATION=0` before feature loading to skip shellrc's
fzf keyboard and completion integration while retaining its callable helpers.


When fzf is available, shellrc supplies default values for FZF_TMUX (when
fzf-tmux exists), FZF_COMPLETION_TRIGGER, FZF_CTRL_T_OPTS, and the Zsh
FZF_CTRL_R_OPTS. Existing values, including empty strings, are preserved.
The defaults are assigned before the integration scripts are loaded.
The ft alias and Bash tree completion also preserve existing definitions.
Zsh retains its native Tab completion widget (including menu selection
when configured). Fzf supplies Ctrl-R and Ctrl-T; shellrc no longer
assigns an additional Ctrl-G completion binding.

## Fasd shortcuts

Fasd provides basic j and v shortcuts when available. With fzf installed,
shellrc-owned shortcuts also support interactive selection. Existing user
aliases and functions are preserved. Multi-token searches are passed to
fasd as separate arguments, retaining its ranking and matching behavior.

## login.d

Loaded last, so it sees everything above, including local.d. Meant for
things that take over the terminal: if a script there attaches to tmux, the
outer shell waits until you detach, and the shells inside tmux load the full
config themselves.
