#!/bin/bash
# Windows (WSL2) installation
# Usage: source install-windows.sh [packages_only]
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/common.sh"

_MODE="${1:-full}"

step "Preflight checks (Windows WSL)"

if ! grep -qi microsoft /proc/version 2>/dev/null; then
  fail "This script must run inside WSL2."
  fail "For native Windows, use: powershell -File windows/install.ps1"
  exit 1
fi
ok "Running in WSL2"

# ── System packages ──────────────────────────────────────────────
step "System packages (apt)"

info "Updating package list..."
sudo apt-get update -qq

sudo apt-get install -y \
  git curl wget zsh jq fzf bat fd-find ripgrep \
  htop watch unzip \
  golang-go \
  age

# Fix bat/fd binary names on Debian/Ubuntu
[ -f /usr/bin/batcat ] && ! [ -f /usr/local/bin/bat ] && sudo ln -sf /usr/bin/batcat /usr/local/bin/bat
[ -f /usr/bin/fdfind ] && ! [ -f /usr/local/bin/fd ] && sudo ln -sf /usr/bin/fdfind /usr/local/bin/fd

ok "System packages installed"

# ── Zsh plugins ──────────────────────────────────────────────────
step "Zsh plugins"

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.zsh}"
mkdir -p "$ZSH_CUSTOM"

for repo in \
  "romkatv/powerlevel10k" \
  "zsh-users/zsh-autosuggestions" \
  "zsh-users/zsh-syntax-highlighting"; do
  name="$(basename "$repo")"
  if [ ! -d "$ZSH_CUSTOM/$name" ]; then
    info "Installing $name..."
    git clone --depth=1 "https://github.com/$repo.git" "$ZSH_CUSTOM/$name"
  else
    if [[ "$_MODE" == "packages_only" ]]; then
      info "Updating $name..."
      git -C "$ZSH_CUSTOM/$name" pull --quiet 2>/dev/null || true
    fi
    ok "$name already installed"
  fi
done

# ── K8s & cloud tools ────────────────────────────────────────────
step "K8s & cloud tools"

if ! has kubectl; then
  info "Installing kubectl..."
  curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
  sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
  rm kubectl
  ok "kubectl installed"
fi

if ! has helm; then
  info "Installing helm..."
  curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
  ok "helm installed"
fi

for tool in k9s stern lazygit; do
  if ! has "$tool"; then
    info "Installing $tool..."
    curl -sS "https://webi.sh/$tool" | sh 2>/dev/null || warn "Could not install $tool"
  fi
done

if ! has fnm; then
  curl -fsSL https://fnm.vercel.app/install | bash
fi

# Stop here if packages_only mode
[[ "$_MODE" == "packages_only" ]] && exit 0

# ── Link VS Code from Windows host ──────────────────────────────
step "VS Code (Windows host)"

WIN_VSCODE="/mnt/c/Users/$(cmd.exe /C "echo %USERNAME%" 2>/dev/null | tr -d '\r')/AppData/Roaming/Code/User" 2>/dev/null || true
if [ -d "$WIN_VSCODE" ]; then
  symlink "$DOTFILES_DIR/vscode/settings.json"    "$WIN_VSCODE/settings.json"
  symlink "$DOTFILES_DIR/vscode/keybindings.json"  "$WIN_VSCODE/keybindings.json"
  ok "VS Code settings linked to Windows host"
else
  warn "Windows VS Code dir not found -- skipping"
fi

# ── Default shell ────────────────────────────────────────────────
step "Default shell"

if [ "$SHELL" != "$(which zsh)" ]; then
  chsh -s "$(which zsh)"
  ok "Default shell set to zsh"
else
  ok "zsh is already default shell"
fi

# ── Shared steps ──────────────────────────────────────────────────
source "$DOTFILES_DIR/scripts/install-shared.sh"
