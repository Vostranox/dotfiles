#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <git-name> <git-email>"
    exit 1
fi

cd "$(dirname "$0")"

mkdir -p "$HOME/opt"

if ! command -v brew &> /dev/null && [[ ! -x /opt/homebrew/bin/brew ]]; then
    BREW_INSTALL=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
    /bin/bash -c "$BREW_INSTALL"
fi
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

brew install $(<./resources/pkg/macOS/brew.txt)

./scripts/rust_setup.sh
./scripts/fd_setup.sh
./scripts/ned_setup.sh
source ./scripts/install_files.sh
install_dotfiles macos
./scripts/git_setup.sh "$@"

echo "Installation finished!"
