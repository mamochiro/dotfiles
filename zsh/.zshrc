# Powerlevel10k instant prompt (keep at the top)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ── OS detection ─────────────────────────────────────────────────
case "$(uname -s)" in
  Darwin) _OS="macos" ;;
  Linux)  _OS="linux" ;;
  *)      _OS="other" ;;
esac

# ── Powerlevel10k theme ──────────────────────────────────────────
_p10k_paths=(
  /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme  # macOS ARM
  /usr/local/share/powerlevel10k/powerlevel10k.zsh-theme     # macOS Intel / Linux brew
  /usr/share/powerlevel10k/powerlevel10k.zsh-theme           # Linux system
  "$HOME/.zsh/powerlevel10k/powerlevel10k.zsh-theme"         # Manual install
)
for _p in "${_p10k_paths[@]}"; do
  [ -f "$_p" ] && { source "$_p"; break; }
done
unset _p10k_paths _p
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ── Completion system ────────────────────────────────────────────
autoload -Uz compinit
if [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

# ── PATH setup ───────────────────────────────────────────────────
# ASDF shims
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:${ASDF_DATA_DIR:-$HOME/.asdf}/bin:$PATH"

# Remove Docker's kubectl (macOS Docker.app conflict)
[[ "$_OS" == "macos" ]] && path=("${(@)path:#/Applications/Docker.app/Contents/Resources/bin}")

# Google Cloud SDK
if [[ "$_OS" == "macos" ]]; then
  GCLOUD_DIR="/opt/homebrew/Caskroom/google-cloud-sdk/latest/google-cloud-sdk"
else
  GCLOUD_DIR="${HOME}/.local/share/google-cloud-sdk"
  [ ! -d "$GCLOUD_DIR" ] && GCLOUD_DIR="/usr/lib/google-cloud-sdk"
  [ ! -d "$GCLOUD_DIR" ] && GCLOUD_DIR="/snap/google-cloud-cli/current"
fi
if [ -d "$GCLOUD_DIR/bin" ]; then
  export PATH="$GCLOUD_DIR/bin:$PATH"
fi
[ -f "$GCLOUD_DIR/completion.zsh.inc" ] && source "$GCLOUD_DIR/completion.zsh.inc"
unset GCLOUD_DIR
export USE_GKE_GCLOUD_AUTH_PLUGIN=True

# kube-ps1
_kps1_paths=(/opt/homebrew/share/kube-ps1.sh /usr/share/kube-ps1/kube-ps1.sh)
for _p in "${_kps1_paths[@]}"; do [ -f "$_p" ] && { source "$_p"; break; }; done
unset _kps1_paths _p

# sops age key
export SOPS_AGE_KEY_FILE="${HOME}/.config/sops/age/keys.txt"

# Golang
export PATH="$PATH:${GOPATH:-$HOME/go}/bin"

# bun
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Antigravity
[ -d "$HOME/.antigravity/antigravity/bin" ] && export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# OpenClaw Completion
[ -f "$HOME/.openclaw/completions/openclaw.zsh" ] && source "$HOME/.openclaw/completions/openclaw.zsh"

# ── History ──────────────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt SHARE_HISTORY
setopt HIST_IGNORE_SPACE
setopt INC_APPEND_HISTORY

# ── Directory navigation ─────────────────────────────────────────
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
DIRSTACKSIZE=20

# ── fzf ──────────────────────────────────────────────────────────
if command -v fzf &>/dev/null; then
  if [[ $(fzf --version 2>/dev/null | awk '{print $1}') > "0.48" ]]; then
    eval "$(fzf --zsh 2>/dev/null)"
  else
    for _p in /opt/homebrew/opt/fzf/shell /usr/share/fzf; do
      [ -f "$_p/completion.zsh" ] && source "$_p/completion.zsh"
      [ -f "$_p/key-bindings.zsh" ] && source "$_p/key-bindings.zsh"
    done
    unset _p
  fi
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
fi

# ── Aliases ──────────────────────────────────────────────────────
[ -f ~/.aliases.zsh ] && source ~/.aliases.zsh

# ── Tool completions ─────────────────────────────────────────────
command -v kubectl &>/dev/null && source <(kubectl completion zsh)
command -v helm &>/dev/null && source <(helm completion zsh)
command -v docker &>/dev/null && source <(docker completion zsh)
command -v stern &>/dev/null && source <(stern --completion zsh)

# Alias completions
compdef g=git
compdef k=kubectl
compdef d=docker
compdef h=helm

# fnm
if command -v fnm &>/dev/null; then
  eval "$(fnm env --use-on-cd)"
  eval "$(fnm completions --shell zsh)"
fi

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
export PATH="$HOME/bin:$PATH"

# ── Modern CLI replacements ──────────────────────────────────────
command -v bat &>/dev/null && alias cat="bat --paging=never"
command -v eza &>/dev/null && alias ls="eza" && alias ll="eza -la --git" && alias tree="eza --tree --level=3"

# Deduplicate PATH
typeset -U PATH path

# ── Zsh plugins (cross-platform paths) ───────────────────────────
_plugin_paths=(
  /opt/homebrew/share    # macOS Homebrew
  /usr/local/share       # Intel Homebrew / system
  /usr/share             # Linux system
  "$HOME/.zsh"           # Manual git clone
)

# Autosuggestions
for _p in "${_plugin_paths[@]}"; do
  [ -f "$_p/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && { source "$_p/zsh-autosuggestions/zsh-autosuggestions.zsh"; break; }
done

# Syntax highlighting (must be LAST source in .zshrc)
for _p in "${_plugin_paths[@]}"; do
  [ -f "$_p/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && { source "$_p/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"; break; }
done
unset _plugin_paths _p
