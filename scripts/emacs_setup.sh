#!/usr/bin/env bash
set -euo pipefail

if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi

emacs_dir="$HOME/.emacs.d"

if [[ ! -e "$emacs_dir/.git" ]]; then
    git clone https://github.com/Vostranox/adhoc-emacs.git "$emacs_dir"
else
    git -C "$emacs_dir" pull --ff-only
fi

"$emacs_dir/install.sh"
