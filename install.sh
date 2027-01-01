#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <git-name> <git-email>"
    exit 1
fi

cd "$(dirname "$0")"

mkdir -p "$HOME/opt"

./scripts/pacman_setup.sh
./scripts/rust_setup.sh
./scripts/paru_setup.sh
./scripts/fd_setup.sh
./scripts/ned_setup.sh
source ./scripts/install_files.sh
install_dotfiles linux
./scripts/git_setup.sh "$@"

echo "Installation finished!"
