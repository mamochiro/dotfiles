#!/bin/bash
# Dotfiles installer -- idempotent, safe to re-run
# Usage:
#   ./install.sh              Full fresh install (all steps)
#   ./install.sh update       Update packages only
#   ./install.sh link         Re-link dotfiles only
#   ./install.sh packages     Install/update packages only
#   ./install.sh ssh          Generate SSH keys
#   ./install.sh languages    Setup Go + Node.js
#   ./install.sh macos        Apply macOS defaults
#   ./install.sh help         Show this help
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$DOTFILES_DIR/scripts/common.sh"

LOG_FILE="$DOTFILES_DIR/.install.log"
COMMAND="${1:-setup}"

# ── Help ─────────────────────────────────────────────────────────
show_help() {
  printf "${BOLD}Dotfiles Installer${RESET} (OS: $OS)\n\n"
  printf "${BOLD}Usage:${RESET}\n"
  printf "  ./install.sh              Full fresh install (all steps)\n"
  printf "  ./install.sh update       Update packages + re-link dotfiles\n"
  printf "  ./install.sh link         Re-link dotfiles only\n"
  printf "  ./install.sh packages     Install/update packages only\n"
  printf "  ./install.sh ssh          Generate SSH keys\n"
  printf "  ./install.sh languages    Setup Go + Node.js\n"
  printf "  ./install.sh macos        Apply macOS defaults\n"
  printf "  ./install.sh help         Show this help\n"
  echo ""
  printf "${BOLD}Examples:${RESET}\n"
  printf "  ./install.sh              # Fresh machine setup\n"
  printf "  ./install.sh update       # Added new tool to Brewfile\n"
  printf "  ./install.sh link         # Changed a config, re-link it\n"
}

# ── Subcommands ──────────────────────────────────────────────────
cmd_link() {
  step "Symlinks"
  source "$DOTFILES_DIR/scripts/install-shared.sh" link_only
}

cmd_packages() {
  step "Packages"
  case "$OS" in
    macos)
      source "$DOTFILES_DIR/scripts/install-macos.sh" packages_only
      ;;
    linux)
      source "$DOTFILES_DIR/scripts/install-linux.sh" packages_only
      ;;
    windows)
      source "$DOTFILES_DIR/scripts/install-windows.sh" packages_only
      ;;
  esac
}

cmd_update() {
  info "Updating packages + re-linking dotfiles..."
  cmd_packages
  cmd_link
  printf "\n${BOLD}${GREEN}Update complete!${RESET}\n"
}

cmd_ssh() {
  step "SSH keys"
  bash "$DOTFILES_DIR/ssh/setup.sh"
}

cmd_languages() {
  step "Languages"
  bash "$DOTFILES_DIR/setup-languages.sh"
}

cmd_macos_defaults() {
  if [[ "$OS" != "macos" ]]; then
    fail "macOS defaults can only be applied on macOS"
    exit 1
  fi
  bash "$DOTFILES_DIR/macos/defaults.sh"
}

cmd_setup() {
  info "Full install starting..."
  case "$OS" in
    macos)   source "$DOTFILES_DIR/scripts/install-macos.sh" ;;
    linux)   source "$DOTFILES_DIR/scripts/install-linux.sh" ;;
    windows) source "$DOTFILES_DIR/scripts/install-windows.sh" ;;
    *)       fail "Unsupported OS: $(uname -s)"; exit 1 ;;
  esac
}

# ── Main ─────────────────────────────────────────────────────────
exec > >(tee -a "$LOG_FILE") 2>&1
info "Dotfiles [$COMMAND] started at $(date '+%Y-%m-%d %H:%M:%S')"
info "Detected OS: $OS"

case "$COMMAND" in
  setup|"")    cmd_setup ;;
  update)      cmd_update ;;
  link)        cmd_link ;;
  packages)    cmd_packages ;;
  ssh)         cmd_ssh ;;
  languages)   cmd_languages ;;
  macos)       cmd_macos_defaults ;;
  help|--help|-h) show_help ;;
  *)
    fail "Unknown command: $COMMAND"
    echo ""
    show_help
    exit 1
    ;;
esac
