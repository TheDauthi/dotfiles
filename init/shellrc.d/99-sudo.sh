# Carry tmux and ssh-agent through sudo.
# --preserve-env must come before "$@": sudo stops parsing its own options
# at the first VAR=value, so the old "sudo TMUX=... -u bob cmd" ran "-u".
sudo() {
    command sudo --preserve-env=TMUX,SSH_AUTH_SOCK "$@"
}
