#!/usr/bin/env bash
set -euo pipefail

cargo_env="$HOME/.cargo/env"

if [[ -f "$cargo_env" ]]; then
    source "$cargo_env"
fi

if ! command -v rustup &> /dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
    if [[ -f "$cargo_env" ]]; then
        source "$cargo_env"
    fi
else
    rustup self update
    rustup update
fi

if ! rustup component list --installed 2>/dev/null | grep -q '^rust-analyzer'; then
    rustup component add rust-analyzer
fi
