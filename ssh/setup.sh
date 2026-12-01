#!/bin/bash
# Generate SSH keys for a fresh machine (macOS / Linux / WSL)
set -e

SSH_DIR="$HOME/.ssh"
mkdir -p "$SSH_DIR"
chmod 700 "$SSH_DIR"

generate_key() {
  local name="$1" email="$2" comment="$3"
  local key_path="$SSH_DIR/$name"

  if [ -f "$key_path" ]; then
    echo "SKIP: $key_path already exists"
    return
  fi

  echo "Generating $name ($comment)..."
  ssh-keygen -t ed25519 -C "$email" -f "$key_path"

  # Add to agent (platform-aware)
  case "$(uname -s)" in
    Darwin) ssh-add --apple-use-keychain "$key_path" ;;
    *)      ssh-add "$key_path" ;;
  esac

  echo "Public key ($name):"
  echo "---"
  cat "${key_path}.pub"
  echo "---"
  echo ""
}

# GitHub (personal)
generate_key "id_ed25519_github" "21281510+mamochiro@users.noreply.github.com" "GitHub"

# 7 Solutions GitLab (work)
generate_key "id_ed25519_7solutions" "sarawut.n@7solutions.co.th" "7 Solutions GitLab"

echo ""
echo "Next steps:"
echo "  1. Copy the GitHub public key above and add it at:"
echo "     https://github.com/settings/ssh/new"
echo ""
echo "  2. Copy the 7 Solutions public key above and add it at:"
echo "     https://git.7.solutions/-/user_settings/ssh_keys"
echo ""
echo "  3. Test connections:"
echo "     ssh -T git@github.com"
echo "     ssh -T git@git.7.solutions"
