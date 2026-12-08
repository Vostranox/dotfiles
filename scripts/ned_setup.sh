#!/usr/bin/env bash
set -euo pipefail

if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi

ned_dir="$HOME/probe/ned"

if [[ ! -e "$ned_dir/.git" ]]; then
    git clone https://github.com/Vostranox/ned.git "$ned_dir"
else
    git -C "$ned_dir" pull --ff-only
fi

cargo install --path "$ned_dir"
