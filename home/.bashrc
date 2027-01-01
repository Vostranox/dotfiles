[[ $- != *i* ]] && return

HISTCONTROL=ignoreboth
HISTSIZE=1000000
HISTFILESIZE=1000000

shopt -s histappend
shopt -s cmdhist
shopt -s lithist

PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

alias ls='eza -alg --color=always --group-directories-first'
alias ..='cd ..'
alias n='ned'
alias vi='nvim'
alias j='zellij attach -c dev'

cdn() {
    local dir
    dir=$(ned pwd) || return
    builtin cd -- "$dir"
}

command -v fzf >/dev/null && eval "$(fzf --bash)"
command -v starship >/dev/null && eval "$(starship init bash)"
command -v zoxide >/dev/null && eval "$(zoxide init --cmd cd bash)"
