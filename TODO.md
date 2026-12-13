# Deferred modernization work

## Tmux and clipboard

- SSH-aware splitting: dedicated Prefix+S binding; never change ordinary split behavior. Basic connection duplication confirmed on Hades. Before broadening supported options, audit effective SSH configuration (remote commands, forwarding, Match exec) and original process working directory for relative paths. Linux foreground detection only for now.

- Revisit PathPicker initial cursor position: on Hades, Prefix+Ctrl-F opens at the top instead of the historical bottom. Neither restoring piped input nor `fpp --execute-keys END` fixed it. Check installed version, key execution behavior, and tmux-fpp plugin overlap. Ctrl-F9 printscreen is confirmed working after restoring EDITOR precedence.

- Retain Alt-C copy mode and tmux-pain-control pending further binding review. Consider whether Alt-PageUp is redundant. Preserve pain-control's divider-oriented split conventions and custom pane maximization; review Prefix+l collision later.

- Audit clipboard integration, including `init/shellrc.d/06-clip.sh`, tmux copy-mode bindings, and copy-last behavior. The implementation dates back to tmux 1.6 workarounds. Check native clipboard support, OSC 52, SSH clients, and local clipboard providers before replacing anything; retain compatibility with the supported tmux version floor.
- Identify which tmux bindings actually require shell emacs editing mode today. Keep the default enabled and make it configurable; revisit the requirement after auditing the bindings.
- Preserve grouped sessions and existing keybindings unless a change is explicitly agreed.

- Automatic tmux attachment can intercept an explicitly launched nested shell outside tmux (e.g. bash from zsh) and open the login shell instead. Confirmed on Hades; LC_SHELLRC_TMUX_ATTACH=0 bypasses it. Consider same-terminal versus new-terminal detection, including exec, sudo/su, SSH and graphical launchers; do not change default attachment until the cases are tested.

## Installer

- Consider an extras-oriented installation profile composed from existing component, package and optional-tool installers. Define its scope before enabling additional setup or language builds.

- Consider locking concurrent installer invocations and, separately, parallel dependency installation. Both are deferred.

## Bootstrap settings

- Consider moving `local.d/settings.sh` to a dedicated bootstrap settings path. Preserve existing installations and define migration/precedence before changing the location.

## Startup performance

- Profile individual Zsh startup modules, especially completion caches, fzf and optional oh-my-zsh. Measure prompt rendering separately from startup. Aim for warm startup below 20 ms where practical without sacrificing functionality.

## Fasd and fzf

- Evaluate alternatives to fasd only if they retain or improve multi-token partial path matching (`j tr co`), ranked directory jumps, interactive directory selection, and the file-opening `v` workflow. Keep fasd until a replacement is validated.
- Native Zsh Tab completion is intentional (expand-or-complete and menu selection on Hades). Retain this behavior and Ctrl-R/Ctrl-T when reviewing completion integration. Validate older fzf versions separately.

- Watch for recurrence of the transient missing fasd/j after upgrading Hades. Reinstall restored functionality; cause unknown, possibly an intermediate upgrade state. If it recurs, capture executable discovery, managed symlinks and versions before reinstalling.
