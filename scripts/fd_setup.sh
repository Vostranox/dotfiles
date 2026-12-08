#!/usr/bin/env bash
set -euo pipefail

if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi

fd_dir="$HOME/opt/fd"

if [[ ! -e "$fd_dir/.git" ]]; then
    git clone -b simple_sort_by_depth https://github.com/Vostranox/fd.git "$fd_dir"
else
    git -C "$fd_dir" pull --ff-only
fi

cargo install --path "$fd_dir" --force
