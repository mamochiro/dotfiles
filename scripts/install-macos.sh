#!/bin/bash
# macOS-specific installation
# Usage: source install-macos.sh [packages_only]
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/common.sh"

_MODE="${1:-full}"

# ── Preflight ─────────────────────────────────────────────────────
step "Preflight checks (macOS)"

if ! xcode-select -p &>/dev/null; then
  info "Installing Xcode Command Line Tools..."
  xcode-select --install
  echo "Press Enter after Xcode CLT installation finishes."
  read -r
fi
ok "Xcode CLT present"

# ── Homebrew ──────────────────────────────────────────────────────
step "Homebrew"

if ! has brew; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [ -d "/opt/homebrew" ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  else
    eval "$(/usr/local/bin/brew shellenv)"
  fi
  ok "Homebrew installed"
else
  ok "Homebrew already installed ($(brew --version | head -1))"
fi

info "Updating Homebrew and installing packages from Brewfile..."
brew update --quiet
if brew bundle --file="$DOTFILES_DIR/Brewfile" 2>&1; then
  ok "Brewfile packages installed/updated"
else
  warn "Some Brewfile items failed -- check output above. Continuing."
fi

# Stop here if packages_only mode
[[ "$_MODE" == "packages_only" ]] && exit 0

# ── Shared steps ──────────────────────────────────────────────────
source "$DOTFILES_DIR/scripts/install-shared.sh"

# ── macOS defaults ────────────────────────────────────────────────
step "macOS defaults"

read -p "Apply macOS defaults? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  bash "$DOTFILES_DIR/macos/defaults.sh"
  ok "macOS defaults applied"
else
  info "Skipped macOS defaults"
fi
