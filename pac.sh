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
  "neovim"
  "fish"
  "kitty"
)

AUR_PACKAGES=(
  "zen-browser"
  "linecast"
  "calinator-bin"
  "gophertube"
)

# ==========================================
# Reusable Box-Drawing Progress Bar Function
# Usage: draw_progress_bar <current> <total> <label>
# ==========================================
draw_progress_bar() {
  local current=$1
  local total=$2
  local label=$3
  local width=40 # Width of the bar inside the box

  # Calculate percentages and block counts
  local percent=$((current * 100 / total))
  local filled=$((current * width / total))
  local empty=$((width - filled))

  # Build the filled (█) and empty (░) strings
  local bar_filled=""
  local bar_empty=""
  for ((i = 0; i < filled; i++)); do bar_filled+="█"; done
  for ((i = 0; i < empty; i++)); do bar_empty+="░"; done

  # Build the top/bottom box borders (═)
  local border=""
  for ((i = 0; i < width + 2; i++)); do border+="═"; done

  # Clear previous 3 lines if this isn't the first iteration
  if [ "$current" -gt 1 ]; then
    tput cuu 3
  fi

  # Draw the 3-line Unicode box and clear to end of line (\033[K) to prevent ghost text
  printf "╔%s╗\033[K\n" "$border"
  printf "║ %s%s ║ %3d%% (%d/%d)\033[K\n" "$bar_filled" "$bar_empty" "$percent" "$current" "$total"
  printf "╚%s╝ %s\033[K\n" "$border" "$label"
}

# Ask for sudo upfront so the password prompt doesn't break the progress bar UI
echo ">>> Authenticating sudo..."
sudo -v

# ==================================================================
# ==================================================================

# =============================
# [ 1. Install Pacman Packages]
# =============================

echo ">>> Updating system repositories and core system..."
sudo pacman -Syu --noconfirm > /dev/null

echo ">>> Installing official packages..."
TOTAL_PACMAN=${#PACMAN_PACKAGES[@]}
CURRENT=0

for pkg in "${PACMAN_PACKAGES[@]}"; do
  CURRENT=$((CURRENT + 1))
  draw_progress_bar "$CURRENT" "$TOTAL_PACMAN" "Installing: $pkg..."
  
  # Install silently; if it fails, exit cleanly
  if ! sudo pacman -S --needed --noconfirm "$pkg" > /dev/null 2>&1; then
    echo -e "\nError: Failed to install $pkg"
    exit 1
  fi
done
draw_progress_bar "$TOTAL_PACMAN" "$TOTAL_PACMAN" "All pacman packages installed!"

#==[ 2.1 Install yay if it is not already installed]
if ! command -v yay &> /dev/null; then
  echo ">>> Installing yay..."
  TEMP_DIR=$(mktemp -d)
  git clone https://aur.archlinux.org/yay.git "$TEMP_DIR/yay"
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
