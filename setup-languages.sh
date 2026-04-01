#!/bin/bash
# Install default language versions after Homebrew is set up
set -e

echo "Setting up languages..."

# --- Go (installed via Brewfile) ---
if command -v go &>/dev/null; then
  echo "Go: $(go version)"
else
  echo "WARNING: Go not found. Run 'brew bundle' first."
fi

# --- Node.js (via fnm) ---
if command -v fnm &>/dev/null; then
  echo "Installing Node.js LTS..."
  fnm install --lts
  fnm default lts-latest
  echo "Node: $(node --version)"
else
  echo "fnm not found, skipping Node.js"
fi

echo "Languages ready!"
