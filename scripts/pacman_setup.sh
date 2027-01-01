#!/usr/bin/env bash
set -euo pipefail

pacman_conf=/etc/pacman.conf
repos=$(pacman-conf --config "$pacman_conf" --repo-list)

sudo cp -pn "$pacman_conf" "$pacman_conf.before-dotfiles"
sudo sed -i \
    -e 's/^#\?ParallelDownloads = .*/ParallelDownloads = 10/' \
    -e 's/^#Color/Color/' \
    -e 's/^#VerbosePkgLists/VerbosePkgLists/' \
    -e 's/^#DisableDownloadTimeout/DisableDownloadTimeout/' \
    "$pacman_conf"

if grep -q "#ILoveCandy" "$pacman_conf"; then
    sudo sed -i 's/^#ILoveCandy/ILoveCandy/' "$pacman_conf"
elif ! grep -q "^ILoveCandy" "$pacman_conf"; then
    sudo sed -i '/^Color/a ILoveCandy' "$pacman_conf"
fi

# pacman-conf includes repositories defined in other files.
if ! grep -Fxq multilib <<< "$repos"; then
    printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' | sudo tee -a "$pacman_conf" >/dev/null
fi

sudo pacman -Sy --noconfirm archlinux-keyring
sudo pacman -Syu --noconfirm
sudo pacman -S --noconfirm --needed base-devel git
