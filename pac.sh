#!/bin/bash

trap 'printf "\033[0m"' EXIT

set_hex() {
    # Strip leading '#' if present
    local hex="${1#\#}"
    
    # Convert 2-character hex pairs to decimal RGB
    local r=$((16#${hex:0:2}))
    local g=$((16#${hex:2:2}))
    local b=$((16#${hex:4:2}))
    
    printf "\033[38;2;%d;%d;%dm" "$r" "$g" "$b"
}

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
  "zen-browser-bin"
  "linecast"
  "calinator-bin"
  "gophertube"
)

# Format: "owner/repo" (Repositories must contain a PKGBUILD in their root)
GITHUB_PACKAGES=(
  "Patch-Stitches/ash"
)

# ==========================================
# Reusable Box-Drawing Progress Bar Function
# Usage: draw_progress_bar <current> <total> <label> [redraw: 1=yes, 0=no]
# ==========================================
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
  for ((i = 0; i < width + 2; i++)); do border+="═"; done

  # Prevent line wrapping on the bottom line (box width is 44 chars + 1 space = 45)
  local cols=$(tput cols 2>/dev/null || echo 80)
  local max_label=$((cols - width - 6))
  if [ "$max_label" -gt 3 ] && [ "${#label}" -gt "$max_label" ]; then
    label="${label:0:$((max_label - 3))}..."
  fi

  if [ "$redraw" -eq 1 ]; then
    tput cuu 3
  fi

  printf "╔%s╗\033[K\n" "$border"
  printf "║ %s%s ║ %3d%% (%d/%d)\033[K\n" "$bar_filled" "$bar_empty" "$percent" "$current" "$total"
  printf "╚%s╝ %s\033[K\n" "$border" "$label"
}

# =============================
# [Clone Repo for ascii art]
# =============================
ASCII_REPO="https://github.com/Patch-Stitches/Patch-Arch"
ASCII_DIR="$HOME/Downloads/temp"

# Automatically delete ~/Downloads/temp when the script finishes or crashes
trap 'rm -rf "$ASCII_DIR"' EXIT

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

# Example usage: displays $ASCII_DIR/ascii/pacman.txt if present


# Ask for sudo upfront and keep it alive in the background
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

# =============================
# [ 1. Install Pacman Packages]
# =============================
set_hex "#f5b642"

show_ascii "pacman.txt"

draw_progress_bar 0 "${#PACMAN_PACKAGES[@]}" "Updating system repositories..." 0
sudo pacman -Syu --noconfirm > /dev/null 2>&1

TOTAL_PACMAN=${#PACMAN_PACKAGES[@]}
CURRENT=0

for pkg in "${PACMAN_PACKAGES[@]}"; do
  CURRENT=$((CURRENT + 1))
  draw_progress_bar "$CURRENT" "$TOTAL_PACMAN" "Pacman: Installing $pkg..." 1
  
  if ! sudo pacman -S --needed --noconfirm "$pkg" > /dev/null 2>&1; then
    echo -e "\nError: Failed to install $pkg"
    exit 1
  fi
done
draw_progress_bar "$TOTAL_PACMAN" "$TOTAL_PACMAN" "All pacman packages installed!" 1

# =============================
# [ 2.1 Install yay]
# =============================
set_hex "#e0994c"

show_ascii "yay.txt"

if ! command -v yay &> /dev/null; then
  draw_progress_bar 0 3 "Preparing to install yay..." 0
  
  TEMP_DIR=$(mktemp -d)
  
  draw_progress_bar 1 3 "Cloning yay repository..." 1
  git clone --quiet https://aur.archlinux.org/yay.git "$TEMP_DIR/yay"
  
  draw_progress_bar 2 3 "Building and installing yay..." 1
  cd "$TEMP_DIR/yay"
  makepkg -si --noconfirm > /dev/null 2>&1
  cd - > /dev/null
  
  rm -rf "$TEMP_DIR"
  draw_progress_bar 3 3 "yay installed successfully!" 1
else
  draw_progress_bar 1 1 "yay is already installed - skipped" 0
fi

# =============================
# [ 2.2 Install yay packages]
# =============================
set_hex "#cf824e"

show_ascii "box.txt"

TOTAL_AUR=${#AUR_PACKAGES[@]}
CURRENT=0

draw_progress_bar 0 "$TOTAL_AUR" "Starting AUR package installation..." 0

for pkg in "${AUR_PACKAGES[@]}"; do
  CURRENT=$((CURRENT + 1))
  draw_progress_bar "$CURRENT" "$TOTAL_AUR" "AUR: Installing $pkg..." 1
  
  if ! yay -S --needed --noconfirm --answerclean None --answerdiff None "$pkg" > /dev/null 2>&1; then
    echo -e "\nError: Failed to install AUR package: $pkg"
    exit 1
  fi
done
draw_progress_bar "$TOTAL_AUR" "$TOTAL_AUR" "All AUR packages installed!" 1

# ===================================
# [ 3. Build & Install GitHub Repos]
# ===================================
set_hex "#cf664e"
show_ascii "git.txt"

TOTAL_GITHUB=${#GITHUB_PACKAGES[@]}

if [ "$TOTAL_GITHUB" -gt 0 ]; then
  CURRENT=0
  draw_progress_bar 0 "$TOTAL_GITHUB" "Starting GitHub source builds..." 0

  for repo in "${GITHUB_PACKAGES[@]}"; do
    CURRENT=$((CURRENT + 1))
    repo_name=$(basename "$repo")
    draw_progress_bar "$CURRENT" "$TOTAL_GITHUB" "GitHub: Building $repo..." 1

    TEMP_DIR=$(mktemp -d)
    REPO_URL="https://github.com/$repo.git"
    BUILD_LOG="/tmp/build_${repo_name}.log"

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
      # Record existing executables before building so we can isolate new build outputs
      BEFORE_EXECS=$(find . -type f -executable ! -path "./.git/*" | sort)

      # Run 'make' (or 'make build' if default make fails)
      if ! make >> "$BUILD_LOG" 2>&1; then
        if ! make build >> "$BUILD_LOG" 2>&1; then
          cd - > /dev/null
          rm -rf "$TEMP_DIR"
          echo -e "\nError: make failed for $repo (check $BUILD_LOG)"
          exit 1
        fi
      fi

      # 1. Try standard 'make install' first
      if sudo make install >> "$BUILD_LOG" 2>&1; then
        true
      # 2. Check if a binary matching the repo name exists anywhere in the repo
      elif BIN_MATCH=$(find . -type f -executable -name "$repo_name" ! -path "./.git/*" | head -n 1) && [ -n "$BIN_MATCH" ]; then
        sudo install -Dm755 "$BIN_MATCH" "/usr/local/bin/$repo_name"
      # 3. Compare before/after executables to find any newly compiled binary in any subfolder
      else
        AFTER_EXECS=$(find . -type f -executable ! -path "./.git/*" | sort)
        NEW_BIN=$(comm -13 <(echo "$BEFORE_EXECS") <(echo "$AFTER_EXECS") | grep -vE '\.(sh|py|pl|rb)$' | head -n 1)

        if [ -n "$NEW_BIN" ]; then
          sudo install -Dm755 "$NEW_BIN" "/usr/local/bin/$(basename "$NEW_BIN")"
        else
          cd - > /dev/null
          rm -rf "$TEMP_DIR"
          echo -e "\nError: Build succeeded, but no compiled binary was found to move to /usr/local/bin/ (check $BUILD_LOG)"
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

  draw_progress_bar "$TOTAL_GITHUB" "$TOTAL_GITHUB" "All GitHub packages built and installed!" 1
fi

set_hex "#cf4e4e"
printf "\n"
printf "  ┌─────────────────┐   ┌───────────────────────────────────────┐   ┌───┐\n"
printf "  │ Setup complete! │   │ Enjoy a lively system for dead people │   │  │\n"
printf "  └─────────────────┘   └───────────────────────────────────────┘   └───┘\n"
printf "\n"
