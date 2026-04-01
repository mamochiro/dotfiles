#!/bin/bash
# Linux-specific installation
# Usage: source install-linux.sh [packages_only]
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$DOTFILES_DIR/scripts/common.sh"

_MODE="${1:-full}"

# ── Detect distro ────────────────────────────────────────────────
step "Preflight checks (Linux)"

if [ -f /etc/os-release ]; then
  . /etc/os-release
  DISTRO="$ID"
  ok "Detected distro: $NAME"
else
  DISTRO="unknown"
  warn "Could not detect distro"
fi

# ── Package manager ──────────────────────────────────────────────
step "System packages"

install_apt() {
  sudo apt-get update -qq
  sudo apt-get install -y \
    git curl wget zsh jq yq fzf bat fd-find ripgrep eza \
    htop httpie watch mkcert \
    kubectl helm docker.io docker-compose \
    golang-go delve \
    age sops
}

install_dnf() {
  sudo dnf install -y \
    git curl wget zsh jq yq fzf bat fd-find ripgrep eza \
    htop httpie watch mkcert \
    kubectl helm docker docker-compose \
    golang delve \
    age sops
}

install_pacman() {
  sudo pacman -Syu --noconfirm \
    git curl wget zsh jq yq fzf bat fd ripgrep eza \
    htop httpie watch mkcert \
    kubectl helm docker docker-compose \
    go delve \
    age sops
}

case "$DISTRO" in
  ubuntu|debian|pop|linuxmint)
    info "Installing packages via apt..."
    install_apt
    ;;
  fedora|rhel|centos|rocky|alma)
    info "Installing packages via dnf..."
    install_dnf
    ;;
  arch|manjaro|endeavouros)
    info "Installing packages via pacman..."
    install_pacman
    ;;
  *)
    warn "Unknown distro '$DISTRO' -- trying Homebrew on Linux"
    if ! has brew; then
      info "Installing Homebrew for Linux..."
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
      eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
    fi
    brew bundle --file="$DOTFILES_DIR/Brewfile" 2>&1 || warn "Some Brewfile items failed"
    ;;
esac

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
    ok "$name installed"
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

# kubectx/kubens
if ! has kubectx; then
  info "Installing kubectx..."
  sudo git clone https://github.com/ahmetb/kubectx /opt/kubectx 2>/dev/null || true
  sudo ln -sf /opt/kubectx/kubectx /usr/local/bin/kubectx
  sudo ln -sf /opt/kubectx/kubens /usr/local/bin/kubens
  ok "kubectx installed"
fi

for tool in k9s stern lazygit; do
  if ! has "$tool"; then
    info "Installing $tool..."
    curl -sS "https://webi.sh/$tool" | sh 2>/dev/null || warn "Could not install $tool"
  fi
done

# fnm
if ! has fnm; then
  info "Installing fnm..."
  curl -fsSL https://fnm.vercel.app/install | bash
  ok "fnm installed"
fi

# Google Cloud SDK
if ! has gcloud; then
  read -p "Install Google Cloud SDK? (y/n) " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    curl https://sdk.cloud.google.com | bash
    ok "Google Cloud SDK installed"
  fi
fi

# Stop here if packages_only mode
[[ "$_MODE" == "packages_only" ]] && exit 0

# ── Set zsh as default shell ─────────────────────────────────────
step "Default shell"

if [ "$SHELL" != "$(which zsh)" ]; then
  info "Setting zsh as default shell..."
  chsh -s "$(which zsh)"
  ok "Default shell set to zsh"
else
  ok "zsh is already default shell"
fi

# ── Shared steps ──────────────────────────────────────────────────
source "$DOTFILES_DIR/scripts/install-shared.sh"
