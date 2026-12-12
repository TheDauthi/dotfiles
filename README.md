# TheDauthi's dotfiles

### Installation
```bash
git clone https://github.com/TheDauthi/dotfiles.git ~/.shellrc/dotfiles && bash ~/.shellrc/dotfiles/install
```

For a core-only installation, run `bash ~/.shellrc/dotfiles/install --minimal`. This skips optional downloads, package offers, and Git configuration changes.

For an integrated installation, use `bash ~/.shellrc/dotfiles/install --integrate`.
This installs shellrc without linking or editing your Bash, Zsh, Vim or tmux
configuration. Add these lines yourself to your interactive shell startup file:

```bash
source "$HOME/.shellrc/init"
shellrc_load
```

Integrated mode also skips automatic TPM management and oh-my-zsh installation
offers. Optional command-line tools remain available; combine with
`--minimal` to skip optional installation. The selected ownership mode is
stored in `~/.shellrc/local.d/settings.sh` and honored by `shellrc update`.
Use `--managed` to return to managed installation. Switching to integrated
mode does not remove existing managed links; replace them yourself if desired.
See [startup.md](startup.md) for split initialization and feature settings.

Explicitly opt into application configurations with `shellrc install bash`,
`shellrc install zsh`, `shellrc install vim` or `shellrc install tmux`.
Tmux includes TPM and its configured plugins; Zsh offers oh-my-zsh.
Use `shellrc install oh-my-zsh` to install that framework independently.
These commands preserve the usual conflict handling (`--yes` backs up
conflicting files). Successfully linked components are recorded in
`SHELLRC_MANAGED_COMPONENTS` and maintained by later updates, even in
integrated mode. Remove a component from that setting to stop managing it
in integrated mode; existing files and links are not removed.

Existing configuration is preserved in unattended installations unless `--yes` is supplied, in which case conflicting files are backed up before replacement. Already-correct links are left alone. Interactive installation asks how to handle conflicts.

My dotfiles should work on OSX, linux, and Cygwin.  They're based on a fairly bare-bones Debian setup, as that's what I spend most of my time inside.  On OSX, I use [brew](http://brew.sh), and as much of the GNU userland as possible.  I use zsh with oh-my-zsh, but this setup also supports bash/bash-completion if zsh is not installed. On OSX, I install the GNU toolset in place of most of the BSD ones. I test with BSD, but the GNU toolchain is more familiar to me.

On macOS, install [Homebrew](https://brew.sh) yourself first; the installer never installs or upgrades it. With brew present, the installer offers the package groups (including `gnu`: coreutils, findutils, sed, grep, awk) and asks once whether the GNU tools should go ahead of the BSD ones (`SHELLRC_GNU_TOOLS` in `~/.shellrc/local.d/settings.sh`). Homebrew's environment is set up for you even if your profile doesn't run `brew shellenv`.

First, we checkout the repository into .shellrc/dotfiles. Then we symlink the directories into the .shellrc directory, which is what is actually included into PATH. Most importantly, this allows another user to load the shellrc without issue, usually useful for shared settings or after a su login. The top level `.shellrc` will also have `local.d` a directory, which contain machine-specific settings.

One thing that a user might want to change is the use of byobu to tmux. I haven't because byobu has given me better cross-platform terminal reconnection.

### Structure
The top-level directory in my home that contains my dotfiles is called `.shellrc`.  This directory contains the git repository itself and all of the necessary directories. The dotfiles themselves are one layer down, in `.shellrc/dotfiles`. Files directly part of an application's startup process are in the files directory under that, while the init directory contains the shell bootstrap process.

### Included

Some features:
- language-env: loads autodetected plenv/pyenv/rbenv/nodenv environments
- pretty-mount: mount with no options is prettified
- HTTPVERBS: GET/POST/PUT/DELETE/TRACE/OPTIONS are callable as "GET http://www.google.com". 

Some additional functions are packaged:
- pathprepend, pathappend: Treats $PATH as a stack and pushes/shifts arguments onto it.
- is_cygwin/is_debian/is_osx: Consistent platform detection
- _cleanup_path: Treats $PATH as an array and de-dupes it. This is most useful on Cygwin, as duplicate $PATH entries may be searched.
- _detect_shell: Detects shell without using $SHELL. During some types of sessions, $SHELL can be the preferred shell instead of the actual.

As well as scripts:
- dirsize: get the real directory size instead of the inode size.
- eachdir: cd into each matching directory, then run a command. Sure, you can do it with find/xargs, or you can save 5 minutes each time you would need to look it up
- pid: Retrieves the pid of executables matching an expression
- run-parts.sh: run-parts is a well-known script, but it doesn't exist everywhere. This is a pure-shell implementation giving 95% of the features.
- serve: the old python http program

### I don't have git!

Well, you're in luck. The install itself can be performed via curl (the tmux plugins need git, so they're skipped).

```bash
mkdir -p ~/.shellrc/dotfiles && curl -L --output - https://github.com/TheDauthi/dotfiles/archive/master.tar.gz | tar -C ~/.shellrc/dotfiles --strip-components 1 -xzf - && bash ~/.shellrc/dotfiles/install
```

### I don't want to install anything!

Cool. There is a greatly stripped down version of this that installs nothing to your machine:

`source <(curl billyconn.com/sh)`

### Optional tools
These are used when present and skipped when not. If one is missing, or the
system copy is too old, the installer offers to fetch the latest release into
`~/.shellrc/opt` (no root needed, nothing written outside `~/.shellrc`).
See `tools.d/README.md`.

fzf: fuzzy finder, used for CTRL-T/CTRL-R/ALT-C, fuzzy completion and the j/v/fo/fbr helpers.

fasd: keeps track of frecency of used paths (j). Like autojump, but pure shell. The maintained fork, whjvenyl/fasd.

PathPicker (fpp): choose paths from the screen buffer (tmux C-f). Needs python3.
