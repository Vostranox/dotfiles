#!/usr/bin/env bash
set -euo pipefail

TMUX_DIR="$HOME/.config/tmux"
tpm_dir="$TMUX_DIR/plugins/tpm"

if [[ ! -e "$tpm_dir/.git" ]]; then
    git clone https://github.com/tmux-plugins/tpm "$tpm_dir"
fi

if ! tmux has-session -t dev 2>/dev/null; then
    tmux new-session -d -s dev
fi

tmux source-file "$TMUX_DIR/tmux.conf"
tmux set-environment -g TMUX_PLUGIN_MANAGER_PATH "$TMUX_DIR/plugins/"
"$tpm_dir/bin/install_plugins"
tmux source-file "$TMUX_DIR/tmux.conf"
