# Sourced by the installers.
backup_dir=

install_home_file() {
    local src=$1 rel=$2 dst="$HOME/$2" mode=644
    [[ -x $src ]] && mode=755

    if [[ -e $dst || -L $dst ]]; then
        if [[ -d $dst || ( ! -f $dst && ! -L $dst ) ]]; then
            echo "Cannot replace non-file $dst" >&2
            return 1
        fi
        if [[ ! -L $dst ]] && cmp -s "$src" "$dst" &&
            [[ ( $mode == 755 && -x $dst ) || ( $mode == 644 && ! -x $dst ) ]]; then
            return 0
        fi
        if [[ -z $backup_dir ]]; then
            mkdir -p "$HOME/.local/state/dotfiles"
            backup_dir=$(mktemp -d "$HOME/.local/state/dotfiles/backup.XXXXXXXX")
            echo "Backing up replaced files to $backup_dir"
        fi
        mkdir -p "$(dirname "$backup_dir/$rel")"
        cp -pP "$dst" "$backup_dir/$rel"
    fi

    mkdir -p "$(dirname "$dst")"
    # Replace symlinks without touching their targets.
    local tmp
    tmp=$(mktemp "$dst.XXXXXXXX")
    if ! install -m "$mode" "$src" "$tmp" || ! mv -f "$tmp" "$dst"; then
        rm -f "$tmp"
        return 1
    fi
}

install_dotfiles() {
    local platform=$1 src
    # Older builds silently ignore some settings.
    if ! zellij setup --dump-config | grep -F show_setup_screen >/dev/null; then
        echo "Warning: use Zellij 0.46.1 or newer for the full config. Check which zellij is on PATH." >&2
    fi

    local paths=(home/{.bashrc,.bash_profile,.profile,.zprofile,.zshrc})
    if [[ $platform == macos ]]; then
        paths+=(home/.local/bin)
        for src in home/.config/*; do
            case ${src##*/} in
                environment.d|fcitx5|fontconfig|hypr|qt6ct|quickshell) continue ;;
            esac
            paths+=("$src")
        done
    else
        paths+=(home/.config home/.local)
    fi
    find "${paths[@]}" -type f -print0 | while IFS= read -r -d '' src; do
        install_home_file "$src" "${src#home/}"
    done
}
