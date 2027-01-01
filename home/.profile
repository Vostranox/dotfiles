path_prepend() {
    case ":$PATH:" in
        *":$1:"*) ;;
        *) PATH="$1${PATH:+:$PATH}" ;;
    esac
}

path_prepend "$HOME/bin"
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/.cargo/bin"

export PATH
unset -f path_prepend

export EDITOR="ned --wait"
export VISUAL="$EDITOR"
export GIT_EDITOR="$EDITOR"

export TERMINAL="ghostty"

export FZF_CTRL_T_COMMAND="$HOME/.cargo/bin/fd --sort-by-depth --full-path --hidden --no-ignore --color=never --exclude .git"
export FZF_DEFAULT_OPTS="--layout=reverse --info=inline-right --border=rounded --margin=1 --padding=0,1 -i --pointer=▌ --marker=┃ --highlight-line --color=base16,bg:-1,fg:-1,bg+:black,fg+:white,hl:cyan,hl+:cyan,query:-1,prompt:cyan,pointer:cyan,marker:yellow,info:-1,spinner:cyan,header:-1,border:-1:dim,gutter:-1,scrollbar:-1:dim"

export EZA_CONFIG_DIR="$HOME/.config/eza"

export XMODIFIERS=@im=fcitx
export QT_QPA_PLATFORMTHEME=qt6ct
