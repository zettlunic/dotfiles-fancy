#!/usr/bin/env bash
set -euo pipefail

# ──────────────────────────────────────────────────────────────
# dotfiles-work installer
# Usage: ./install.sh
# Safe to re-run — all operations are idempotent.
# ──────────────────────────────────────────────────────────────

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

info()  { printf "\033[1;34m▸ %s\033[0m\n" "$1"; }
ok()    { printf "\033[1;32m✓ %s\033[0m\n" "$1"; }
warn()  { printf "\033[1;33m⚠ %s\033[0m\n" "$1"; }

symlink() {
  local src="$1" dst="$2"
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    mv "$dst" "${dst}.backup"
    warn "Backed up existing $dst → ${dst}.backup"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  ok "Linked $dst → $src"
}

# ─── 1. Homebrew ──────────────────────────────────────────────
info "Checking Homebrew..."
if ! command -v brew &>/dev/null; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Add Homebrew to PATH for the rest of this script
  if [ -f /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi
else
  ok "Homebrew already installed"
fi

# ─── 2. Brew Bundle ───────────────────────────────────────────
info "Installing Homebrew packages..."
brew bundle --file="$DOTFILES_DIR/Brewfile" --no-lock
ok "Homebrew packages installed"

# ─── 3. Oh My Zsh ────────────────────────────────────────────
info "Checking Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing Oh My Zsh..."
  RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
  ok "Oh My Zsh already installed"
fi

# ─── 4. Oh My Zsh Plugins ────────────────────────────────────
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

declare -A plugins=(
  [zsh-autosuggestions]="https://github.com/zsh-users/zsh-autosuggestions"
  [zsh-syntax-highlighting]="https://github.com/zsh-users/zsh-syntax-highlighting"
  [fzf-tab]="https://github.com/Aloxaf/fzf-tab"
)

for name in "${!plugins[@]}"; do
  plugin_dir="$ZSH_CUSTOM/plugins/$name"
  if [ ! -d "$plugin_dir" ]; then
    info "Cloning $name..."
    git clone --depth=1 "${plugins[$name]}" "$plugin_dir"
    ok "$name installed"
  else
    ok "$name already installed"
  fi
done

# ─── 5. Symlinks ─────────────────────────────────────────────
info "Creating symlinks..."
symlink "$DOTFILES_DIR/zsh/.zshrc"              "$HOME/.zshrc"
symlink "$DOTFILES_DIR/ghostty/config"          "$HOME/.config/ghostty/config"
symlink "$DOTFILES_DIR/starship/starship.toml"  "$HOME/.config/starship.toml"
symlink "$DOTFILES_DIR/git/.gitconfig"          "$HOME/.gitconfig"
symlink "$DOTFILES_DIR/git/.gitignore_global"   "$HOME/.gitignore_global"

# ─── 6. Local secrets file ───────────────────────────────────
if [ ! -f "$HOME/.zshrc.local" ]; then
  info "Creating ~/.zshrc.local for secrets..."
  cat > "$HOME/.zshrc.local" << 'EOF'
# ─── Machine-specific config & secrets ────────────────────────
# This file is sourced by .zshrc and NOT tracked by git.

# Artifact store
ARTIFACT_STORE_HOST=jfrog.g-labs.io
ARTIFACT_STORE_USER="s4sbb"
export ARTIFACT_STORE_HOST ARTIFACT_STORE_USER
artifact_store_secret() {
  export ARTIFACT_STORE_SECRET="$(security find-generic-password -a $ARTIFACT_STORE_USER -s $ARTIFACT_STORE_HOST -w)"
}

# GitHub — prefer `gh auth login` instead of a static token
# export GITHUB_API_TOKEN="..."
EOF
  ok "Created ~/.zshrc.local — add your secrets there"
else
  ok "~/.zshrc.local already exists"
fi

# ─── 7. Atuin history import ─────────────────────────────────
info "Checking atuin history..."
if command -v atuin &>/dev/null; then
  ATUIN_COUNT=$(atuin history list --cmd-only 2>/dev/null | wc -l | tr -d ' ')
  if [ "$ATUIN_COUNT" -lt 10 ]; then
    info "Importing zsh history into atuin..."
    atuin import zsh 2>/dev/null || true
    ok "History imported"
  else
    ok "Atuin already has $ATUIN_COUNT entries"
  fi
fi

# ─── Done ─────────────────────────────────────────────────────
echo ""
ok "All done! Open a new Ghostty window to enjoy your setup."
echo ""
info "Next steps:"
echo "  • Add secrets to ~/.zshrc.local"
echo "  • Run: atuin login (optional — sync history across machines)"
echo "  • Set Ghostty as default terminal in System Settings"
