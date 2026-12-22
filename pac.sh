#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

# Prevent running the entire script as root (makepkg forbids root)
if [ "$EUID" -eq 0 ]; then
  echo "Please run this script as a normal user, not with sudo."
  exit 1
fi

#==[Define your package lists]
PACMAN_PACKAGES=(
  "base-devel"
  "git"
  "curl"
  "vim"
  "htop"
  "fish"
  "kitty"
)

AUR_PACKAGES=(
  "visual-studio-code-bin"
  "google-chrome"
  "spotify"
  "zen-browser"
  "linecast"
  "calinator-bin"
  "gophertube"
  ""
)

#==================================================================
#==================================================================

#==[ 1. Install Pacman Packages]

echo ">>> Updating system and installing official packages..."
sudo pacman -Syu --needed --noconfirm "${PACMAN_PACKAGES[@]}"

#==[ 2.1 Install yay if it is not already installed]
if ! command -v yay &> /dev/null; then
  echo ">>> Installing yay..."
  TEMP_DIR=$(mktemp -d)
  git clone https://archlinux.org "$TEMP_DIR/yay"
  cd "$TEMP_DIR/yay"
  makepkg -si --noconfirm
  cd - > /dev/null
  rm -rf "$TEMP_DIR"
else
  echo ">>> yay is already installed, skipping..."
fi

#==[ 2.2 Install yay packages]

echo ">>> Installing AUR packages..."
yay -S --needed --noconfirm "${AUR_PACKAGES[@]}"

echo ">>> All packages installed successfully!"
