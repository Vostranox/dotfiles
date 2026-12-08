#!/usr/bin/env bash
set -euo pipefail

if ! command -v paru &> /dev/null; then
    paru_dir="$HOME/opt/paru"
    [[ -e "$paru_dir/.git" ]] || git clone https://aur.archlinux.org/paru.git "$paru_dir"
    pushd "$paru_dir" >/dev/null
    makepkg -si --noconfirm
    popd >/dev/null
fi

/usr/bin/paru -S --needed --noconfirm $(<"$(dirname "$0")/../resources/pkg/arch/paru.txt")

sudo systemctl start plocate-updatedb.service
sudo systemctl enable --now plocate-updatedb.timer
