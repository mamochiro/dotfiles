# Windows native setup (run in PowerShell as Administrator)
# For WSL2 setup, use: bash install.sh from within WSL

Write-Host "=== Dotfiles Windows Setup ===" -ForegroundColor Cyan

# ── Winget packages ──────────────────────────────────────────────
Write-Host "`n--- Installing packages via winget ---" -ForegroundColor Blue

$packages = @(
    # Dev tools
    "Microsoft.VisualStudioCode"
    "JetBrains.GoLand"
    "Docker.DockerDesktop"
    "Postman.Postman"
    "Git.Git"
    "GitHub.cli"
    "GoLang.Go"
    "CoreyButler.NVMforWindows"
    # K8s
    "Kubernetes.kubectl"
    "Helm.Helm"
    "derailed.k9s"
    # Terminal
    "Microsoft.WindowsTerminal"
    # Productivity
    "Notion.Notion"
    "SlackTechnologies.Slack"
    "Discord.Discord"
    "Bitwarden.Bitwarden"
    "Figma.Figma"
    "Obsidian.Obsidian"
    # Utilities
    "jqlang.jq"
    "sharkdp.fd"
    "BurntSushi.ripgrep.MSVC"
    "junegunn.fzf"
    "sharkdp.bat"
    "FiloSottile.age"
    "Mozilla.gcloud.GCloudCLI"
)

foreach ($pkg in $packages) {
    Write-Host "Installing $pkg..." -ForegroundColor Yellow
    winget install --id $pkg --accept-package-agreements --accept-source-agreements --silent 2>$null
}

# ── VS Code settings ─────────────────────────────────────────────
Write-Host "`n--- Linking VS Code settings ---" -ForegroundColor Blue

$dotfilesDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$vscodeDir = "$env:APPDATA\Code\User"

if (Test-Path $vscodeDir) {
    Copy-Item "$dotfilesDir\vscode\settings.json" "$vscodeDir\settings.json" -Force
    Copy-Item "$dotfilesDir\vscode\keybindings.json" "$vscodeDir\keybindings.json" -Force
    Write-Host "[OK] VS Code settings copied" -ForegroundColor Green
} else {
    Write-Host "[WARN] VS Code dir not found: $vscodeDir" -ForegroundColor Yellow
}

# ── Git config ────────────────────────────────────────────────────
Write-Host "`n--- Linking Git config ---" -ForegroundColor Blue

$gitconfigSrc = "$dotfilesDir\git\.gitconfig"
$gitconfigDst = "$env:USERPROFILE\.gitconfig"
$gitconfigPersonalSrc = "$dotfilesDir\git\.gitconfig-personal"
$gitconfigPersonalDst = "$env:USERPROFILE\.gitconfig-personal"

Copy-Item $gitconfigSrc $gitconfigDst -Force
Copy-Item $gitconfigPersonalSrc $gitconfigPersonalDst -Force
Write-Host "[OK] Git config copied" -ForegroundColor Green

# ── SSH key generation ────────────────────────────────────────────
Write-Host "`n--- SSH keys ---" -ForegroundColor Blue

$sshDir = "$env:USERPROFILE\.ssh"
if (!(Test-Path $sshDir)) { New-Item -ItemType Directory -Path $sshDir | Out-Null }

$githubKey = "$sshDir\id_ed25519_github"
if (!(Test-Path $githubKey)) {
    $response = Read-Host "Generate SSH keys? (y/n)"
    if ($response -eq 'y') {
        Write-Host "Generating GitHub key..."
        ssh-keygen -t ed25519 -C "21281510+mamochiro@users.noreply.github.com" -f $githubKey
        Write-Host "Generating RoboDev key..."
        ssh-keygen -t ed25519 -C "sarawut@robowealth.co.th" -f "$sshDir\id_ed25519_robodev"

        # Copy SSH config
        Copy-Item "$dotfilesDir\ssh\config" "$sshDir\config" -Force

        Write-Host "`nPublic keys:" -ForegroundColor Cyan
        Write-Host "GitHub:  " -NoNewline; Get-Content "$githubKey.pub"
        Write-Host "RoboDev: " -NoNewline; Get-Content "$sshDir\id_ed25519_robodev.pub"
        Write-Host "`nAdd them at:"
        Write-Host "  GitHub:  https://github.com/settings/ssh/new"
        Write-Host "  RoboDev: https://git.robodev.co/-/user_settings/ssh_keys"
    }
} else {
    Write-Host "[OK] SSH keys already exist" -ForegroundColor Green
}

# ── WSL2 ──────────────────────────────────────────────────────────
Write-Host "`n--- WSL2 ---" -ForegroundColor Blue

$wslInstalled = Get-Command wsl -ErrorAction SilentlyContinue
if (!$wslInstalled) {
    $response = Read-Host "Install WSL2 with Ubuntu? (y/n)"
    if ($response -eq 'y') {
        wsl --install -d Ubuntu
        Write-Host "[OK] WSL2 Ubuntu installed. After reboot, run inside WSL:" -ForegroundColor Green
        Write-Host "  cd /mnt/c/path/to/dotfiles && bash install.sh" -ForegroundColor Yellow
    }
} else {
    Write-Host "[OK] WSL2 already installed" -ForegroundColor Green
    Write-Host "  Run inside WSL: cd /mnt/c/path/to/dotfiles && bash install.sh" -ForegroundColor Yellow
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  Windows setup complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host "For full zsh/terminal setup, use WSL2." -ForegroundColor Yellow
