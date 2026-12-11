case "$TERM" in
xterm-color) color_prompt=yes ;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt

force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
        # We have color support; assume it's compliant with Ecma-48
        # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
        # a case would tend to support setf rather than setaf.)
        color_prompt=yes
    else
        color_prompt=
    fi
fi

# The prompt ends in "$" plus a non-breaking space (UTF-8 bytes, so bash 3.2
# can write it), like the zsh prompt. tmux's C-o (copy-last.conf) searches
# for that pair to find where the previous command started.
__prompt_end='\$'$'\xc2\xa0'
if [ "$color_prompt" = yes ]; then
    PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]'"$__prompt_end"
else
    PS1='\u@\h:\w'"$__prompt_end"
fi
unset __prompt_end
unset color_prompt force_color_prompt
