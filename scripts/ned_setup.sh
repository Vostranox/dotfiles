#!/usr/bin/env bash
set -euo pipefail

if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi

# Keep vendored grammars in a dedicated checkout.
ned_dir="$HOME/opt/dotfiles/ned"
url=https://github.com/Vostranox/ned.git
if [[ ! -e "$ned_dir" ]]; then
    git clone --depth 1 "$url" "$ned_dir"
elif [[ -L "$ned_dir" || ! -d "$ned_dir/.git" ||
        $(git -C "$ned_dir" config --get remote.origin.url) != "$url" ||
        -n $(git -C "$ned_dir" status --porcelain) ]]; then
    echo "Refusing to update an unrelated or modified checkout at $ned_dir" >&2
    exit 1
else
    # Handle rewritten upstream history without merging.
    git -C "$ned_dir" fetch --depth 1 origin HEAD
    git -C "$ned_dir" checkout --detach --no-overwrite-ignore FETCH_HEAD
fi

cargo install --locked --path "$ned_dir/crates/ned"

if [[ "$(uname -s)" == Linux ]]; then
    source "$(dirname "$0")/install_files.sh"
    dist="$ned_dir/xtask/dist/linux"
    install_home_file "$dist/ned.desktop" .local/share/applications/ned.desktop
    find "$dist/icons/hicolor" -type f -print0 | while IFS= read -r -d '' icon; do
        install_home_file "$icon" ".local/share/${icon#"$dist"/}"
    done
fi
