#!/usr/bin/env bash
# Install zsh with Kali's config and make it the default shell (Debian/Ubuntu/Kubuntu)
set -euo pipefail

user="${SUDO_USER:-$(id -un)}"                      # real user, even if run with sudo
home="$(getent passwd "$user" | cut -d: -f6)"
url="https://gitlab.com/kalilinux/packages/kali-defaults/-/raw/kali/master/etc/skel/.zshrc"

sudo apt update
sudo apt install -y zsh zsh-autosuggestions zsh-syntax-highlighting command-not-found curl

# download to a temp file first, so a failed download can't wreck your .zshrc
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
curl -fsSL "$url" -o "$tmp"
zsh -n "$tmp"                                       # syntax check (does not run it)

# back up any existing config
if [ -f "$home/.zshrc" ]; then
  cp "$home/.zshrc" "$home/.zshrc.bak.$(date +%s)"
fi

sudo install -m 644 -o "$user" -g "$(id -gn "$user")" "$tmp" "$home/.zshrc"
sudo chsh -s "$(command -v zsh)" "$user"

echo "Done. Log out and back in."