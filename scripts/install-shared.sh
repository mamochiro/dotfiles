#!/bin/bash
# Shared installation steps for all platforms
# Called by platform-specific install scripts
# Usage: source install-shared.sh [link_only]
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/common.sh"

_MODE="${1:-full}"

# ── Symlinks (always runs) ────────────────────────────────────────
step "Symlinks"

# Zsh
symlink "$DOTFILES_DIR/zsh/.zshrc"      "$HOME/.zshrc"
symlink "$DOTFILES_DIR/zsh/.zprofile"    "$HOME/.zprofile"
symlink "$DOTFILES_DIR/zsh/.p10k.zsh"   "$HOME/.p10k.zsh"
symlink "$DOTFILES_DIR/zsh/aliases.zsh"  "$HOME/.aliases.zsh"

# Git
symlink "$DOTFILES_DIR/git/.gitconfig"          "$HOME/.gitconfig"
symlink "$DOTFILES_DIR/git/.gitconfig-work"     "$HOME/.gitconfig-work"
mkdir -p "$HOME/work"

# SSH
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
symlink "$DOTFILES_DIR/ssh/config" "$HOME/.ssh/config"

# VS Code
VSCODE_DIR="$(vscode_dir)"
symlink "$DOTFILES_DIR/vscode/settings.json"    "$VSCODE_DIR/settings.json"
symlink "$DOTFILES_DIR/vscode/keybindings.json"  "$VSCODE_DIR/keybindings.json"

ok "Symlinks done"

# Stop here if link_only mode
[[ "$_MODE" == "link_only" ]] && exit 0

# ── SSH keys ──────────────────────────────────────────────────────
step "SSH keys"

if [ -f "$HOME/.ssh/id_ed25519_github" ] && [ -f "$HOME/.ssh/id_ed25519_7solutions" ]; then
  ok "SSH keys already exist"
else
  read -p "Generate SSH keys? (y/n) " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    bash "$DOTFILES_DIR/ssh/setup.sh"
  else
    info "Skipped SSH key generation"
  fi
fi

# ── Docker ────────────────────────────────────────────────────────
step "Docker"

mkdir -p "$HOME/.docker"
if [ ! -f "$HOME/.docker/config.json" ]; then
  case "$OS" in
    macos)   echo '{"credsStore":"osxkeychain"}' > "$HOME/.docker/config.json"
             ok "Docker credential helper configured ($OS)" ;;
    linux)   echo '{"credsStore":"secretservice"}' > "$HOME/.docker/config.json"
             ok "Docker credential helper configured ($OS)" ;;
    windows) echo '{"credsStore":"wincred"}' > "$HOME/.docker/config.json"
             ok "Docker credential helper configured ($OS)" ;;
    *)       warn "Unknown OS ($OS) -- skipping Docker credential helper" ;;
  esac
else
  ok "Docker config already exists"
fi

# ── Languages ─────────────────────────────────────────────────────
step "Languages"
bash "$DOTFILES_DIR/setup-languages.sh"

# ── GKE auth plugin ──────────────────────────────────────────────
step "GCP / GKE"

if has gcloud; then
  if gcloud components list --filter="id=gke-gcloud-auth-plugin" --format="value(state.name)" 2>/dev/null | grep -q "Installed"; then
    ok "gke-gcloud-auth-plugin already installed"
  else
    info "Installing gke-gcloud-auth-plugin..."
    gcloud components install gke-gcloud-auth-plugin --quiet 2>/dev/null || warn "Could not install gke-gcloud-auth-plugin"
  fi
else
  warn "gcloud not found -- skipping GKE plugin"
fi

# ── Summary ───────────────────────────────────────────────────────
printf "\n${BOLD}${GREEN}========================================${RESET}\n"
printf "${BOLD}${GREEN}  Dotfiles installation complete!${RESET}\n"
printf "${BOLD}${GREEN}========================================${RESET}\n"
echo ""
info "Full log: $DOTFILES_DIR/.install.log"
warn "Restart your terminal (or run: exec zsh) for all changes to take effect."
