# dotfiles

Cross-platform dotfiles for macOS, Linux, and Windows (WSL2).

## Quick Start

```bash
git clone https://github.com/mamochiro/dotfiles.git
cd dotfiles
./install.sh
```

**Windows (native):**
```powershell
powershell -ExecutionPolicy Bypass -File windows\install.ps1
```

## Commands

| Command | What it does |
|---------|--------------|
| `./install.sh` | Full fresh install (packages, configs, SSH, languages) |
| `./install.sh update` | Update packages + re-link dotfiles |
| `./install.sh link` | Re-link dotfiles only |
| `./install.sh packages` | Install/update packages only |
| `./install.sh ssh` | Generate SSH keys |
| `./install.sh languages` | Setup Go + Node.js |
| `./install.sh macos` | Apply macOS system defaults |
| `./install.sh help` | Show all commands |

## What's Included

### Shell (Zsh)

- [Powerlevel10k](https://github.com/romkatv/powerlevel10k) prompt
- [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) + [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
- [fzf](https://github.com/junegunn/fzf) fuzzy finder (Ctrl+R history, Ctrl+T files, Alt+C dirs)
- 80+ aliases and 15+ functions for Git, K8s, Docker, Go, GCP, Helm, sops
- Modern CLI replacements: `bat` (cat), `eza` (ls), `fd` (find), `ripgrep` (grep)
- 50k line shared history with dedup

### Git

- SSH commit signing
- Multi-account: personal (GitHub, default) + work (7 Solutions GitLab, `~/work/`) via `includeIf`
- Useful aliases: `git cleanup`, `git gone`, `git fixup`, `git nuke`, `git undo`
- Auto-stash on rebase, auto-prune on fetch

### Packages (macOS Brewfile)

**CLI:** go, kubectl, helm, k9s, kubectx, stern, lazygit, lazydocker, dive, trivy, grpcurl, sops, age, fzf, bat, fd, ripgrep, eza, jq, yq, httpie

**Desktop:** Docker, VS Code, GoLand, iTerm2, Postman, Lens, Arc, Raycast, Rectangle, Slack, Discord, Notion, Obsidian, TablePlus, Figma, Bitwarden, Stats

**Fonts:** Meslo LG Nerd Font, JetBrains Mono, Fira Code, Hack Nerd Font, Cascadia Code

**VS Code Extensions:** Go, ESLint, Prettier, Tailwind CSS, Kubernetes, Docker, YAML, GitLens, 20+ more

### SSH

- Ed25519 keys for GitHub (personal) + 7 Solutions GitLab (work)
- Hardened defaults: `ForwardAgent no`, `HashKnownHosts yes`, `IdentitiesOnly yes`
- macOS Keychain integration (auto-detected, ignored on Linux)

### macOS Defaults

Fast key repeat, auto-hide Dock, show hidden files, Finder path bar, tap to click, screenshots to `~/Screenshots`, and more.

## Structure

```
dotfiles/
├── install.sh              # Entry point (7 subcommands, auto-detects OS)
├── Brewfile                # macOS packages (CLI, casks, fonts, VS Code extensions)
├── setup-languages.sh      # Go + Node.js (fnm)
├── scripts/
│   ├── common.sh           # Shared: logging, OS detection, symlink
│   ├── install-shared.sh   # Cross-platform: symlinks, SSH, Docker, languages
│   ├── install-macos.sh    # Xcode CLT → Homebrew → Brewfile
│   ├── install-linux.sh    # apt/dnf/pacman → zsh plugins → k8s tools
│   └── install-windows.sh  # WSL2: apt → zsh plugins → k8s tools
├── zsh/
│   ├── .zshrc              # Main config (cross-platform plugin discovery)
│   ├── .zprofile           # Homebrew init (ARM/Intel/Linux)
│   ├── .p10k.zsh           # Powerlevel10k theme
│   └── aliases.zsh         # Aliases + functions
├── git/
│   ├── .gitconfig          # Git config + personal identity + includeIf for work
│   └── .gitconfig-work     # 7 Solutions work identity
├── ssh/
│   ├── config              # SSH hosts + hardened defaults
│   └── setup.sh            # Key generation (platform-aware)
├── vscode/
│   ├── settings.json       # Go, TypeScript, YAML, Docker formatters
│   └── keybindings.json
├── macos/
│   └── defaults.sh         # macOS system preferences
└── windows/
    └── install.ps1         # Native Windows: winget + VS Code + SSH + WSL2
```

## Platform Support

| Platform | Package Manager | Install Method |
|----------|----------------|----------------|
| macOS (ARM) | Homebrew | `./install.sh` |
| macOS (Intel) | Homebrew | `./install.sh` |
| Ubuntu/Debian | apt | `./install.sh` |
| Fedora/RHEL | dnf | `./install.sh` |
| Arch/Manjaro | pacman | `./install.sh` |
| Windows (WSL2) | apt | `bash install.sh` (inside WSL) |
| Windows (native) | winget | `powershell -File windows\install.ps1` |

## Aliases Cheat Sheet

<details>
<summary>Git</summary>

| Alias | Command |
|-------|---------|
| `g` | `git` |
| `gs` | `git status -sb` |
| `ga` | `git add` |
| `gc` | `git commit` |
| `gp` | `git push` |
| `gl` | `git pull` |
| `gd` | `git diff` |
| `gco` | `git checkout` |
| `glg` | `git log --oneline --graph` |
| `lg` | `lazygit` |

</details>

<details>
<summary>Kubernetes</summary>

| Alias | Command |
|-------|---------|
| `k` | `kubectl` |
| `kgp` | `kubectl get pods` |
| `kgs` | `kubectl get svc` |
| `kgd` | `kubectl get deploy` |
| `kl` | `kubectl logs -f` |
| `ke` | `kubectl exec -it` |
| `kd` | `kubectl describe` |
| `kaf` | `kubectl apply -f` |
| `ktp` | `kubectl top pods` |
| `kx` | `kubectx` |
| `kn` | `kubens` |
| `sl` | `stern` |

</details>

<details>
<summary>Docker</summary>

| Alias | Command |
|-------|---------|
| `d` | `docker` |
| `dc` | `docker compose` |
| `dcu` | `docker compose up -d` |
| `dcd` | `docker compose down` |
| `dcl` | `docker compose logs -f` |
| `dps` | `docker ps` |
| `ld` | `lazydocker` |

</details>

<details>
<summary>Go</summary>

| Alias | Command |
|-------|---------|
| `got` | `go test ./...` |
| `gotv` | `go test -v ./...` |
| `gor` | `go run .` |
| `gob` | `go build .` |
| `gom` | `go mod tidy` |
| `gol` | `golangci-lint run` |

</details>

<details>
<summary>Functions</summary>

| Function | What it does |
|----------|--------------|
| `ksecret <name>` | Decode K8s secret |
| `kshell <pod>` | Shell into pod |
| `ktroubled` | Show non-running pods |
| `ktop [ns]` | Pod + node resource usage |
| `kcpsecret <name> <from> <to>` | Copy secret between namespaces |
| `gcpswitch` | Interactive GCP project switcher |
| `gocover [pkg]` | Go test coverage + browser |
| `killport <port>` | Kill process on port |
| `serve [port]` | Quick HTTP server |
| `retry <n> <delay> <cmd>` | Retry command N times |
| `jsonclip` | Pretty-print JSON from clipboard |

</details>
