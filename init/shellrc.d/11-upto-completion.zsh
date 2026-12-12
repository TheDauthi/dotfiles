####
# upto completion for zsh

_upto_zsh() 
{
    local parents=(${(s:/:)PWD});
    compadd -V 'Parent Dirs' -- "${(Oa)parents[@]}";
}

(( $+functions[compdef] )) || return 0
(( $+_comps[upto] )) || compdef _upto_zsh upto