#!/bin/bash

clear

trap 'printf "\033[0m"' EXIT

# Exit immediately if a command exits with a non-zero status
set -e

# Prevent running the entire script as root (makepkg forbids root)
if [ "$EUID" -eq 0 ]; then
  echo "Please run this script as a normal user, not with sudo."
  exit 1
fi

# Ask for sudo upfront and keep it alive in the background
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# Hide the cursor for clean progress bar animations
tput civis 2>/dev/null || true

# ===================================================
# [Define your package lists] [Pacman] [Yay] [Source]
# ===================================================
PACMAN_PACKAGES=(
  "base-devel"
  "git"
  "curl"
  "fish"
  "python-pip"
  "unzip"
  "fontconfig"
# [Utilities]
  "kitty"
  "neovim"
  "systemctl-tui"
  "fluidsynth"
  "yazi"
  "7zip"
  "treemd"
)

AUR_PACKAGES=(
  "zen-browser-bin"
  "linecast"
  "calinator-bin"
  "gophertube"
  "durdraw"
)

PIP_PACKAGES=(
   "asciimol"
   "upiano"
   
)

# Format: "owner/repo" (Repositories must contain a PKGBUILD in their root)
GITHUB_PACKAGES=(
  "Patch-Stitches/ash"
)

# ==============================================
# [Formula to set hex values as the print color]
# ==============================================
set_hex() {
    local hex="${1#\#}"
    
    local r=$((16#${hex:0:2}))
    local g=$((16#${hex:2:2}))
    local b=$((16#${hex:4:2}))
    
    printf "\033[38;2;%d;%d;%dm" "$r" "$g" "$b"
}

# ========================================================================
# Reusable Box-Drawing Progress Bar Function
# Usage: draw_progress_bar <current> <total> <label> [redraw: 1=yes, 0=no]
# ========================================================================
draw_progress_bar() {
  local current=$1
  local total=$2
  local label=$3
  local redraw=${4:-1}
  local width=40

  local percent=$((current * 100 / total))
  local filled=$((current * width / total))
  local empty=$((width - filled))

  local bar_filled=""
  local bar_empty=""
  for ((i = 0; i < filled; i++)); do bar_filled+="█"; done
  for ((i = 0; i < empty; i++)); do bar_empty+="░"; done

  local border=""
  for ((i = 0; i < width + 2; i++)); do border+="━"; done

  # Prevent line wrapping on the bottom line (box width is 44 chars + 1 space = 45)
local cols=$(tput cols 2>/dev/null || echo 80)
  local max_label=$((cols - width - 9))
  if [ "$max_label" -gt 3 ] && [ "${#label}" -gt "$max_label" ]; then
    label="${label:0:$((max_label - 3))}..."
  fi

  if [ "$redraw" -eq 1 ]; then
    tput cuu 3
  fi

  printf "\n  ┏%s┓\033[K\n" "$border"
  printf "  ┃ %s%s ┃ %3d%% (%d/%d)\033[K\n" "$bar_filled" "$bar_empty" "$percent" "$current" "$total"
  printf "  ┗%s┛ %s\033[K" "$border" "$label"
}

# =============================
# [Clone Repo for ascii art]
# =============================
ASCII_REPO="https://github.com/Patch-Stitches/Patch-Arch"
ASCII_DIR="$HOME/Downloads/temp"

cleanup() {
  rm -rf "$ASCII_DIR"
  tput cnorm 2>/dev/null || true
  printf "\033[0m"
}
trap cleanup EXIT

# Start with a clean directory and clone silently
rm -rf "$ASCII_DIR"
mkdir -p "$HOME/Downloads"
git clone --quiet --depth 1 "$ASCII_REPO" "$ASCII_DIR" > /dev/null 2>&1

# Helper function to safely display ascii art files from $ASCII_DIR/ascii/
show_ascii() {
  local file_path="$ASCII_DIR/ascii/$1"
  if [ -f "$file_path" ]; then
    echo ""
    cat "$file_path"
    echo ""
  fi
}

# ========================================================================
# 0. Confirmation Prompt (Enter to confirm, Q or Ctrl+C to quit)
# ========================================================================

# Print cancellation box
print_cancel_box() {
  printf "  ┏━━━━━━━━━━━━━━━━━━━━━━┯━━━┓\n"
  printf "  ┃ Instalation Canceled │  ┃\n"
  printf "  ┗━━━━━━━━━━━━━━━━━━━━━━┷━━━┛\n"
}

set_hex "#cf664e"

show_ascii "patch.txt"

printf "\n"
printf "  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
printf "  ┃ █▀█ ▄▀█ ▀█▀ █▀▀ █ █ █▀▀ █▀▄   ▄▀█ █▀█ █▀▀ █ █ ┃\n"
printf "  ┃ █▀▀ █▀█  █  █▄▄ █▀█ ██▄ █▄▀   █▀█ █▀▄ █▄▄ █▀█ ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛\n"

printf "  ┏━━━━━━━━━━━━━━━━━━┯━━━┓ ┏━━━━━━━━━━━━━━━━━━━━━━┯━━━┓\n"
printf "  ┃ Enter to confirm │ ↵ ┃ ┃ Q / CTRL + C to quit │  ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━┷━━━┛ ┗━━━━━━━━━━━━━━━━━━━━━━┷━━━┛\n"

while true; do
  IFS= read -rsn1 key </dev/tty
  if [[ -z "$key" ]]; then
    break
  elif [[ "$key" == "q" || "$key" == "Q" ]]; then
    print_cancel_box
    exit 0
  fi
done

# =============================
# [ 1. Install Pacman Packages]
# =============================
set_hex "#f5b642"

show_ascii "pacman.txt"

printf "  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
printf "  ┃ █▀█ ▄▀█ █▀▀ █▀▄▀█ ▄▀█ █▄ █ ┃\n"
printf "  ┃ █▀▀ █▀█ █▄▄ █ ▀ █ █▀█ █ ▀█ ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛\n"

touch /tmp/patchlog/pacman_install.log
PACMAN_LOG="/tmp/patchlog/pacman_install.log"

draw_progress_bar 0 "${#PACMAN_PACKAGES[@]}" "󰚰 [Pacman]: Updating pkgs..." 0
if ! sudo pacman -Syu --noconfirm > "$PACMAN_LOG" 2>&1; then
  echo -e "\n\n [Pacman]\n[Error]: Failed to update system packages. Check $PACMAN_LOG for details:"
  tail -n 15 "$PACMAN_LOG"
  exit 1
fi

TOTAL_PACMAN=${#PACMAN_PACKAGES[@]}
CURRENT=0

for pkg in "${PACMAN_PACKAGES[@]}"; do
  CURRENT=$((CURRENT + 1))
  draw_progress_bar "$CURRENT" "$TOTAL_PACMAN" "󰏔 [Pacman]: Installing $pkg..." 1
  
  if ! sudo pacman -S --needed --noconfirm "$pkg" >> "$PACMAN_LOG" 2>&1; then
    echo -e "\n\n [Pacman]\n[Error]: Failed to install $pkg. Check $PACMAN_LOG for details:"
    tail -n 15 "$PACMAN_LOG"
    exit 1
  fi
done
draw_progress_bar "$TOTAL_PACMAN" "$TOTAL_PACMAN" "󰮯 [Pacman]: Pkgs installed!" 1

# ==================
# [ 2.1 Install yay]
# ==================
set_hex "#e0994c"
show_ascii "yay.txt"

printf "  ┏━━━━━━━━━━━━━┓\n"
printf "  ┃ █▄█ ▄▀█ █▄█ ┃\n"
printf "  ┃  █  █▀█  █  ┃\n"
printf "  ┗━━━━━━━━━━━━━┛\n"

touch /tmp/patchlog/yay_install.log
YAY_INSTALL_LOG="/tmp/patchlog/yay_install.log"

if ! command -v yay &> /dev/null; then
  draw_progress_bar 0 3 "󱝏 [yay]: Preparing to install..." 0
  
  TEMP_DIR=$(mktemp -d)
  
  draw_progress_bar 1 3 "󱝩 [yay]: Cloning..." 1
  if ! git clone --quiet https://aur.archlinux.org/yay.git "$TEMP_DIR/yay" > "$YAY_INSTALL_LOG" 2>&1; then
    rm -rf "$TEMP_DIR"
    echo -e "\n\n [yay]\n[Error]: Failed to clone yay repository. Check $YAY_INSTALL_LOG for details:"
    tail -n 15 "$YAY_INSTALL_LOG"
    exit 1
  fi
  
  draw_progress_bar 2 3 "󱝣 [yay]: installing..." 1
  cd "$TEMP_DIR/yay"
  if ! makepkg -si --noconfirm >> "$YAY_INSTALL_LOG" 2>&1; then
    cd - > /dev/null
    rm -rf "$TEMP_DIR"
    echo -e "\n\n [yay]\n[Error]: Failed to build/install yay. Check $YAY_INSTALL_LOG for details:"
    tail -n 15 "$YAY_INSTALL_LOG"
    exit 1
  fi
  cd - > /dev/null
  
  rm -rf "$TEMP_DIR"
  draw_progress_bar 3 3 "󱝍 [yay]: installed!" 1
else
  draw_progress_bar 1 1 "󱓽 [yay]: Skipped - already installed" 0
fi

# =============================
# [ 2.2 Install yay packages]
# =============================
set_hex "#cf824e"
show_ascii "box.txt"

printf "  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
printf "  ┃ █▄█ ▄▀█ █▄█   █▀█ █▄▀ █▀▀ ┃\n"
printf "  ┃  █  █▀█  █    █▀▀ █ █ █▄█ ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━┛\n"

touch /tmp/patchlog/aur_install.log
AUR_LOG="/tmp/patchlog/aur_install.log"
: > "$AUR_LOG"

TOTAL_AUR=${#AUR_PACKAGES[@]}
CURRENT=0

draw_progress_bar 0 "$TOTAL_AUR" "󱝩 [yay pkgs]: Connecting to AUR..." 0

for pkg in "${AUR_PACKAGES[@]}"; do
  CURRENT=$((CURRENT + 1))
  draw_progress_bar "$CURRENT" "$TOTAL_AUR" "󱝣 [yay pkgs]: Installing $pkg..." 1
  
  if ! yay -S --needed --noconfirm --answerclean None --answerdiff None "$pkg" >> "$AUR_LOG" 2>&1; then
    echo -e "\n\n [yay]\n[Error]: Failed to install AUR package: $pkg. Check $AUR_LOG for details:"
    tail -n 15 "$AUR_LOG"
    exit 1
  fi
done
draw_progress_bar "$TOTAL_AUR" "$TOTAL_AUR" "󱝍 [yay pkgs]: All AUR pkgs installed!" 1

# ============================
# [ 3. Install Pip Packages]
# ============================
set_hex "#cf664e"
show_ascii "pip.txt"

printf "  ┏━━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
printf "  ┃ █▀█ █ █▀█   █▀█ █▄▀ █▀▀ ┃\n"
printf "  ┃ █▀▀ █ █▀▀   █▀▀ █ █ █▄█ ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━┛\n"

TOTAL_PIP=${#PIP_PACKAGES[@]}

if [ "$TOTAL_PIP" -gt 0 ]; then
  touch /tmp/patchlog/pip_install.log
  PIP_LOG="/tmp/patchlog/pip_install.log"
  : > "$PIP_LOG"

  CURRENT=0
  draw_progress_bar 0 "$TOTAL_PIP" " [pip]: Starting installation..." 0

  for pkg in "${PIP_PACKAGES[@]}"; do
    CURRENT=$((CURRENT + 1))
    draw_progress_bar "$CURRENT" "$TOTAL_PIP" " [pip]: Installing $pkg..." 1

    if ! pip install --user --break-system-packages "$pkg" >> "$PIP_LOG" 2>&1; then
      echo -e "\n\n [pip]\n[Error]: Failed to install pip package: $pkg. Check $PIP_LOG for details:"
      tail -n 15 "$PIP_LOG"
      exit 1
    fi
  done

  draw_progress_bar "$TOTAL_PIP" "$TOTAL_PIP" " [pip]: All pip packages installed!" 1
fi

# ==================================
# [ 4. Build & Install GitHub Repos]
# ==================================
set_hex "#cf5b4e"
show_ascii "git.txt"

printf "  ┏━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
printf "  ┃ █▀▀ █ ▀█▀ █ █ █ █ █▀█▄ ┃\n"
printf "  ┃ █▄█ █  █  █▀█ █▄█ █▄▄█ ┃\n"
printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━┛\n"

TOTAL_GITHUB=${#GITHUB_PACKAGES[@]}

if [ "$TOTAL_GITHUB" -gt 0 ]; then
  CURRENT=0
  draw_progress_bar 0 "$TOTAL_GITHUB" " [Github]: Starting source builds..." 0

  for repo in "${GITHUB_PACKAGES[@]}"; do
    CURRENT=$((CURRENT + 1))
    repo_name=$(basename "$repo")
    draw_progress_bar "$CURRENT" "$TOTAL_GITHUB" "󰳏 [Github]: Building $repo from source..." 1

    TEMP_DIR=$(mktemp -d)
    REPO_URL="https://github.com/$repo.git"
    touch "/tmp/patchlog/build_${repo_name}.log"
    BUILD_LOG="/tmp/patchlog/build_${repo_name}.log"

    if ! git clone --quiet "$REPO_URL" "$TEMP_DIR/$repo_name" > "$BUILD_LOG" 2>&1; then
      rm -rf "$TEMP_DIR"
      echo -e "\nError: Failed to clone $REPO_URL (see $BUILD_LOG)"
      exit 1
    fi

    cd "$TEMP_DIR/$repo_name"

    if [ -f "PKGBUILD" ]; then
      if ! makepkg -si --needed --noconfirm >> "$BUILD_LOG" 2>&1; then
        cd - > /dev/null
        rm -rf "$TEMP_DIR"
        echo -e "\nError: makepkg failed for $repo (check $BUILD_LOG)"
        exit 1
      fi

    elif [ -f "Makefile" ] || [ -f "makefile" ]; then
      # Record all files before building so we can isolate new build outputs
      BEFORE_FILES=$(find . -type f ! -path "./.git/*" | sort)

      # Run 'make build' first, falling back to 'make'
      if ! make build >> "$BUILD_LOG" 2>&1; then
        if ! make >> "$BUILD_LOG" 2>&1; then
          cd - > /dev/null
          rm -rf "$TEMP_DIR"
          echo -e "\nError: make build failed for $repo (check $BUILD_LOG)"
          exit 1
        fi
      fi

      # 1. Try standard 'make install' first
      sudo make install >> "$BUILD_LOG" 2>&1 || true

      # 2. Verify it actually landed in /usr/local/bin; if not, find and install it manually
      if [ ! -f "/usr/local/bin/$repo_name" ]; then
        # Look for any file named after the repo (with or without +x permission)
        BIN_MATCH=$(find . -type f -name "$repo_name" ! -path "./.git/*" | head -n 1)

        # Fallback: find any newly created file from 'make build'
        if [ -z "$BIN_MATCH" ]; then
          AFTER_FILES=$(find . -type f ! -path "./.git/*" | sort)
          BIN_MATCH=$(comm -13 <(echo "$BEFORE_FILES") <(echo "$AFTER_FILES") | grep -vE '\.(o|a|so|d|sh|py|md|txt)$' | head -n 1)
        fi

        if [ -n "$BIN_MATCH" ]; then
          sudo install -Dm755 "$BIN_MATCH" "/usr/local/bin/$repo_name"
        else
          cd - > /dev/null
          rm -rf "$TEMP_DIR"
          echo -e "\nError: make build succeeded, but no binary was found to move to /usr/local/bin/ (check $BUILD_LOG)"
          exit 1
        fi
      fi

    elif [ -f "Cargo.toml" ]; then
      # Installs to ~/.cargo/bin; symlink or copy to /usr/local/bin so it is always on PATH
      if ! cargo install --path . --root /usr/local >> "$BUILD_LOG" 2>&1; then
        cd - > /dev/null
        rm -rf "$TEMP_DIR"
        echo -e "\nError: cargo install failed for $repo (check $BUILD_LOG)"
        exit 1
      fi

        elif [ -f "install.sh" ]; then
      chmod +x install.sh
      if ! ./install.sh >> "$BUILD_LOG" 2>&1; then
        cd - > /dev/null
        rm -rf "$TEMP_DIR"
        echo -e "\nError: install.sh failed for $repo (check $BUILD_LOG)"
        exit 1
      fi

      # Verify the command is now available; if not, locate the binary and move it to /usr/local/bin
      if ! command -v "$repo_name" &> /dev/null; then
        BIN_MATCH=$(find . -type f -name "$repo_name" ! -path "./.git/*" | head -n 1)
        if [ -n "$BIN_MATCH" ]; then
          sudo install -Dm755 "$BIN_MATCH" "/usr/local/bin/$repo_name"
        else
          cd - > /dev/null
          rm -rf "$TEMP_DIR"
          echo -e "\nError: install.sh finished, but '$repo_name' was not found in PATH or repo (check $BUILD_LOG)"
          exit 1
        fi
      fi

    else
      cd - > /dev/null
      rm -rf "$TEMP_DIR"
      echo -e "\nError: No supported build file found in $repo"
      exit 1
    fi

    cd - > /dev/null
    rm -rf "$TEMP_DIR"
  done

  draw_progress_bar "$TOTAL_GITHUB" "$TOTAL_GITHUB" " [Github]: All packages built!" 1
fi

# =======================================
# [Setup Fish] [Using Deadfish installer]
# =======================================
curl -fsSL 'https://raw.githubusercontent.com/Patch-Stitches/deadfish/main/install.sh' -o /tmp/install.sh && chmod +x /tmp/install.sh && /tmp/install.sh

# ===============
# [End of script]
# ===============

set_hex "#cf4e4e"
printf "  ┌─────────────────┐ ┌───┐\n"
printf "  │ Setup complete! │ │  │\n"
printf "  └─────────────────┘ └───┘\n"
printf "\n"
