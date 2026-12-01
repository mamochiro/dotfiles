# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

Cross-platform dotfiles for a Go/Next.js/Kubernetes/GCP developer. Supports macOS (primary), Linux (Ubuntu/Fedora/Arch), and Windows (WSL2 + native PowerShell).

## Commands

```bash
# Full fresh install (detects OS automatically)
./install.sh

# Subcommands for incremental changes
./install.sh update       # Update packages + re-link dotfiles
./install.sh link         # Re-link dotfiles only
./install.sh packages     # Install/update packages only
./install.sh ssh          # Generate SSH keys
./install.sh languages    # Setup Go + Node.js
./install.sh macos        # Apply macOS system defaults

# Validation
zsh -n zsh/.zshrc         # Syntax check zshrc
zsh -n zsh/aliases.zsh    # Syntax check aliases
shellcheck -x scripts/*.sh install.sh  # Lint shell scripts
```

## Architecture

### Script Execution Flow

```
install.sh (dispatcher — detects OS, routes to platform script)
    │
    ├── scripts/common.sh (always sourced first)
    │   └── Provides: info/ok/warn/fail logging, OS detection, symlink(), has(), vscode_dir()
    │
    ├── scripts/install-{macos,linux,windows}.sh (platform-specific packages)
    │   ├── macOS: Xcode CLT → Homebrew → Brewfile
    │   ├── Linux: distro detection → apt/dnf/pacman → git-clone zsh plugins → k8s tools
    │   └── WSL: apt → zsh plugins → k8s tools
    │
    └── scripts/install-shared.sh (cross-platform steps)
        └── Symlinks → SSH keys → Docker creds → Languages → GKE plugin
```

Platform scripts accept a mode parameter (`packages_only`, `link_only`) to support subcommands without re-running everything.

### Cross-Platform Pattern

Configs never hardcode a single path. They use multi-path discovery arrays:

```bash
_paths=(/opt/homebrew/share /usr/local/share /usr/share "$HOME/.zsh")
for _p in "${_paths[@]}"; do
  [ -f "$_p/plugin/plugin.zsh" ] && { source "$_p/plugin/plugin.zsh"; break; }
done
```

This pattern is used for: Powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting, fzf, kube-ps1, Google Cloud SDK.

OS-specific behavior uses `Match exec` in SSH config and `case "$(uname -s)"` in shell scripts.

### Git Multi-Account

- **Default (personal):** `Sarawut Nawawisitkul` / `21281510+mamochiro@users.noreply.github.com` / key `id_ed25519_github`
- **~/work/ (7 Solutions GitLab, `git.7.solutions`):** `Sarawut Nawawisitkul` / `sarawut.n@7solutions.co.th` / key `id_ed25519_7solutions`

Implemented via `[includeIf "gitdir:~/work/"]` in `.gitconfig` pointing to `.gitconfig-work`. Each key is used for both SSH auth and commit signing.

### Idempotency

All scripts are safe to re-run. The `symlink()` function checks if the link already points to the correct target and skips. Package managers skip already-installed packages. SSH key generation skips existing keys.

## Key Design Decisions

- **fnm over nvm** for Node.js — faster shell startup
- **SSH-based GPG signing** — simpler than GPG keys, uses existing SSH keys
- **`UseKeychain` via `Match exec`** in SSH config — macOS-only directive that doesn't break Linux
- **Credential helpers** — `!gh auth git-credential` (no hardcoded binary path) for portable git HTTPS auth
- **Docker creds** — platform-aware (`osxkeychain` / `secretservice` / `wincred`)
- **Linux zsh plugins** — installed via `git clone` (not package manager) for consistency with manual install path in `.zshrc`

## Custom Agents

Three agents in `.claude/agents/` with full project context:
- **devlead** — Review, structure, security, cross-platform compatibility
- **swe** — Tools, configs, aliases, shell performance, completions
- **devops** — K8s, Docker, cloud, secrets, infrastructure automation
