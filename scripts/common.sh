#!/bin/bash
# Shared functions for all platforms

# ── Colors & logging ─────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[0;33m'
BLUE='\033[0;34m'; BOLD='\033[1m'; RESET='\033[0m'

_log()  { local color="$1"; shift; printf "${color}%s${RESET}\n" "$*"; }
info()  { _log "$BLUE"   "[INFO]  $*"; }
ok()    { _log "$GREEN"  "[OK]    $*"; }
warn()  { _log "$YELLOW" "[WARN]  $*"; }
fail()  { _log "$RED"    "[FAIL]  $*"; }

step() {
  STEP_NUM=$((${STEP_NUM:-0} + 1))
  printf "\n${BOLD}${BLUE}━━━ Step %d: %s ━━━${RESET}\n" "$STEP_NUM" "$1"
}

# ── OS detection ─────────────────────────────────────────────────
detect_os() {
  case "$(uname -s)" in
    Darwin) echo "macos" ;;
    Linux)  echo "linux" ;;
    MINGW*|MSYS*|CYGWIN*) echo "windows" ;;
    *)      echo "unknown" ;;
  esac
}

OS="$(detect_os)"

# ── Symlink function (idempotent) ────────────────────────────────
symlink() {
  local src="$1" dst="$2"
  if [ ! -e "$src" ]; then
    warn "SKIP: $src does not exist"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    ok "Already linked: $dst"
    return
  fi
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    warn "Backing up $dst -> ${dst}.bak"
    mv "$dst" "${dst}.bak"
  fi
  ln -s "$src" "$dst"
  ok "Linked $dst -> $src"
}

# ── VS Code settings path per OS ─────────────────────────────────
vscode_dir() {
  case "$OS" in
    macos)   echo "$HOME/Library/Application Support/Code/User" ;;
    linux)   echo "$HOME/.config/Code/User" ;;
    windows) echo "$APPDATA/Code/User" ;;
  esac
}

# ── Package check ────────────────────────────────────────────────
has() { command -v "$1" &>/dev/null; }
