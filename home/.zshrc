HISTFILE=~/.zsh_history
HISTSIZE=1000000
SAVEHIST=1000000

setopt hist_ignore_space
setopt hist_ignore_dups
setopt share_history

autoload -Uz compinit && compinit

alias ls='eza -alg --color=always --group-directories-first'
alias ..='cd ..'
alias n='ned'
alias e='emacsclient -n'
alias tx='tmux new -As dev'
alias vi='nvim'
if ! command -v hx >/dev/null 2>&1 && command -v helix >/dev/null 2>&1; then
    alias hx='helix'
fi

bindkey -e

command -v fzf >/dev/null && source <(fzf --zsh)
command -v starship >/dev/null && eval "$(starship init zsh)"
command -v zoxide >/dev/null && eval "$(zoxide init --cmd cd zsh)"
