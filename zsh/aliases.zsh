# --- Git ---
alias g="git"
alias gs="git status -sb"
alias ga="git add"
alias gc="git commit"
alias gp="git push"
alias gl="git pull"
alias gd="git diff"
alias gco="git checkout"
alias gb="git branch"
alias glg="git log --oneline --graph --decorate -20"
alias lg="lazygit"

# --- Kubernetes ---
alias k="kubectl"
alias kx="kubectx"
alias kn="kubens"
alias kgp="kubectl get pods"
alias kgs="kubectl get svc"
alias kgd="kubectl get deploy"
alias kgi="kubectl get ingress"
alias kga="kubectl get all"
alias kgn="kubectl get nodes"
alias kgns="kubectl get namespaces"
alias kge="kubectl get events --sort-by='.lastTimestamp'"
alias kgpw="kubectl get pods -w"
alias kgpa="kubectl get pods --all-namespaces"
alias kgsa="kubectl get secrets"
alias kgcm="kubectl get configmaps"
alias kgpv="kubectl get pv,pvc"
alias kgj="kubectl get jobs"
alias kgcj="kubectl get cronjobs"
alias kl="kubectl logs -f"
alias klp="kubectl logs --previous"
alias kla="kubectl logs --all-containers=true"
alias ke="kubectl exec -it"
alias kd="kubectl describe"
alias kdp="kubectl describe pod"
alias kaf="kubectl apply -f"
alias kdf="kubectl delete -f"
alias kdel="kubectl delete pod"
alias kpf="kubectl port-forward"
alias ktp="kubectl top pods"
alias ktn="kubectl top nodes"
alias kro="kubectl rollout"
alias kros="kubectl rollout status"
alias krou="kubectl rollout undo"
alias krr="kubectl rollout restart"
alias ksc="kubectl scale"
alias kwho="kubectl config current-context"
alias krun="kubectl run debug-tmp --rm -it --image=busybox --restart=Never --"
alias knetdebug="kubectl run netdebug-tmp --rm -it --image=nicolaka/netshoot --restart=Never --"

# --- Helm ---
alias h="helm"
alias hls="helm list --all-namespaces"
alias hi="helm install"
alias hu="helm upgrade"
alias hui="helm upgrade --install"
alias hr="helm rollback"
alias hh="helm history"
alias ht="helm template"
alias hs="helm search repo"

# --- Docker ---
alias d="docker"
alias dc="docker compose"
alias dcu="docker compose up -d"
alias dcd="docker compose down"
alias dcl="docker compose logs -f"
alias dps="docker ps"
alias dimg="docker images"
alias dex="docker exec -it"
alias dlogs="docker logs -f"
alias dbuild="docker build -t"
alias dprune="docker system prune -af"
alias ld="lazydocker"

# --- Go ---
alias got="go test ./..."
alias gotv="go test -v ./..."
alias gor="go run ."
alias gob="go build ."
alias gom="go mod tidy"
alias gol="golangci-lint run"

# --- sops/age ---
alias se="sops --encrypt"
alias sd="sops --decrypt"
alias see="sops --encrypt --in-place"
alias sdd="sops --decrypt --in-place"

# --- gcloud / GKE ---
alias gke="gcloud container clusters"
alias gkel="gcloud container clusters list"
alias gkec="gcloud container clusters get-credentials"
alias gcl="gcloud config list"
alias gcp="gcloud config set project"

# --- Stern (K8s log tailing) ---
alias sl="stern"

# --- General ---
alias ..="cd .."
alias ...="cd ../.."
alias ll="ls -la"
alias mkd="mkdir -p"
alias ports="lsof -iTCP -sTCP:LISTEN -nP"
alias ghub="cd ~/github"

# --- Quick edit ---
alias zshrc="code ~/.zshrc"
alias aliases="code ~/.aliases.zsh"
alias gitcfg="code ~/.gitconfig"

# --- Functions ---

# Decode a K8s secret
ksecret() {
  kubectl get secret "$1" -o json | jq -r '.data | to_entries[] | "\(.key): \(.value | @base64d)"'
}

# Quick pod shell
kshell() {
  local pod="${1:?pod name required}"
  local container="${2:-}"
  if [[ -n "$container" ]]; then
    kubectl exec -it "$pod" -c "$container" -- /bin/sh
  else
    kubectl exec -it "$pod" -- /bin/sh
  fi
}

# Watch a deployment rollout
kwatch() {
  kubectl rollout status deployment/"${1:?deployment name required}" -w
}

# ── High-impact functions ──

# Port killer -- find and kill process on a port
killport() {
  local port="${1:?port number required}"
  local pid
  pid=$(lsof -ti ":$port" 2>/dev/null)
  if [[ -z "$pid" ]]; then
    echo "No process found on port $port"
    return 1
  fi
  echo "Killing PID $pid on port $port..."
  kill "$pid" 2>/dev/null && sleep 1
  kill -0 "$pid" 2>/dev/null && kill -9 "$pid"
  echo "Done."
}

# Quick HTTP server in current directory
serve() {
  local port="${1:-8000}"
  echo "Serving on http://localhost:$port"
  if command -v python3 &>/dev/null; then
    python3 -m http.server "$port"
  else
    npx serve -l "$port"
  fi
}

# Docker: shell into a running container
dsh() {
  local container="${1:?container name/id required}"
  docker exec -it "$container" sh -c 'if [ -x /bin/bash ]; then exec /bin/bash; else exec /bin/sh; fi'
}

# Go: run tests with coverage and open in browser
gocover() {
  local pkg="${1:-./...}"
  local out
  out=$(mktemp /tmp/go-coverage.XXXXXX.out)
  go test -coverprofile="$out" "$pkg" && go tool cover -html="$out"
  rm -f "$out"
}

# Go: benchmark with comparison (run twice, compare)
gobench() {
  local pkg="${1:-./...}"
  go test -bench=. -benchmem -count=5 "$pkg"
}

# K8s: restart all pods in a deployment (quicker than typing the full thing)
krestart() {
  kubectl rollout restart deployment/"${1:?deployment name required}"
}

# K8s: Get all pods not in Running/Completed state (troubled pods)
ktroubled() {
  kubectl get pods --all-namespaces --field-selector='status.phase!=Running,status.phase!=Succeeded' 2>/dev/null || \
    kubectl get pods --all-namespaces | awk 'NR==1 || !/Running|Completed/'
}

# K8s: Quick resource usage summary for a namespace
ktop() {
  local ns="${1:-default}"
  echo "=== Pods ==="
  kubectl top pods -n "$ns" 2>/dev/null || echo "(metrics-server not available)"
  echo ""
  echo "=== Nodes ==="
  kubectl top nodes 2>/dev/null || echo "(metrics-server not available)"
}

# K8s: Copy a secret from one namespace to another
kcpsecret() {
  local secret="${1:?secret name required}"
  local src_ns="${2:?source namespace required}"
  local dst_ns="${3:?destination namespace required}"
  kubectl get secret "$secret" -n "$src_ns" -o json \
    | jq 'del(.metadata.namespace,.metadata.resourceVersion,.metadata.uid,.metadata.creationTimestamp)' \
    | kubectl apply -n "$dst_ns" -f -
}

# GCP: switch project interactively using fzf (if available)
gcpswitch() {
  if command -v fzf &>/dev/null; then
    local project
    project=$(gcloud projects list --format="value(projectId)" | fzf --prompt="GCP Project> ")
    [[ -n "$project" ]] && gcloud config set project "$project" && echo "Switched to: $project"
  else
    gcloud projects list
    echo ""
    read -r "project?Enter project ID: "
    gcloud config set project "$project"
  fi
}

# Git: create branch from latest main with naming convention
gcb() {
  local branch="${1:?branch name required (e.g. feat/add-auth)}"
  git fetch origin main && git checkout -b "$branch" origin/main
}

# Retry a command N times with delay (useful for flaky network calls)
retry() {
  local max="${1:?max retries required}" delay="${2:-2}"
  shift 2
  local attempt=1
  until "$@"; do
    if (( attempt >= max )); then
      echo "Failed after $max attempts" >&2
      return 1
    fi
    echo "Attempt $attempt/$max failed. Retrying in ${delay}s..." >&2
    sleep "$delay"
    ((attempt++))
  done
}

# JSON pretty print from clipboard (cross-platform)
jsonclip() {
  if command -v pbpaste &>/dev/null; then
    pbpaste | jq '.'
  elif command -v xclip &>/dev/null; then
    xclip -selection clipboard -o | jq '.'
  elif command -v xsel &>/dev/null; then
    xsel --clipboard --output | jq '.'
  elif command -v powershell.exe &>/dev/null; then
    powershell.exe -Command "Get-Clipboard" | jq '.'
  else
    echo "No clipboard tool found" >&2
    return 1
  fi
}

# Tail k8s events for a namespace (very useful for debugging)
kevents() {
  local ns="${1:-default}"
  kubectl get events -n "$ns" --sort-by='.lastTimestamp' -w
}

# Docker compose rebuild & restart a single service
dcrestart() {
  local service="${1:?service name required}"
  docker compose up -d --build --force-recreate "$service"
}
